import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dto/models/auth_user.dart';

/// Keychain/Keystore-backed store for the signed-in session.
///
/// Secure storage is async-only, but the HTTP client builds its headers
/// synchronously, so the loaded value is mirrored in memory and kept in sync
/// on every write. Only [SessionRepository] talks to this class.
///
/// When the Keychain/Keystore refuses (an unsigned simulator build) the session is kept in plain preferences, in debug
/// builds ONLY, so signing in survives an app restart while developing; release builds never fall back.
class SecureStore {
  /// Platform secure storage; the only place the raw plugin is touched.
  final FlutterSecureStorage _storage;

  /// In-memory mirror of the persisted session, readable synchronously.
  AuthUser? _user;

  /// Wraps an already-created [FlutterSecureStorage].
  SecureStore(this._storage);

  /// Key the whole session object is stored under, as JSON.
  static const _userKey = 'eco_tasks_session';

  /// Reports a secure-storage failure in debug builds (it used to be swallowed silently).
  static void _report(String action, PlatformException e) {
    if (kDebugMode) debugPrint('SecureStore: $action failed (${e.code}): ${e.message}');
  }

  /// Debug-only plain-preferences copy of the session, used when the secure storage is unavailable.
  Future<void> _debugWrite(String? value) async {
    if (!kDebugMode) return;
    final prefs = await SharedPreferences.getInstance();
    if (value == null) {
      await prefs.remove(_userKey);
    } else {
      await prefs.setString(_userKey, value);
    }
  }

  /// Debug-only read of the plain-preferences copy.
  Future<String?> _debugRead() async => kDebugMode ? (await SharedPreferences.getInstance()).getString(_userKey) : null;

  /// Opens the store and loads the persisted session into memory.
  /// Must be awaited in `main()` before the first request is issued.
  static Future<SecureStore> create() async {
    final store = SecureStore(const FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true)));
    await store._restore();
    return store;
  }

  /// The persisted session, or null while nobody is signed in.
  AuthUser? get user => _user;

  /// Bearer token for the `Authorization` header; empty when signed out.
  String get token => _user?.accessToken ?? '';

  /// Persists [user] and updates the in-memory mirror.
  Future<void> saveUser(AuthUser user) async {
    _user = user;
    final raw = jsonEncode(user.toJson());
    try {
      await _storage.write(key: _userKey, value: raw);
    } on PlatformException catch (e) {
      // Keychain/Keystore unavailable (e.g. an unsigned simulator build): debug builds keep a preferences copy.
      _report('write', e);
      await _debugWrite(raw);
    }
  }

  /// Drops the session from memory and from the device.
  Future<void> clear() async {
    _user = null;
    try {
      await _storage.delete(key: _userKey);
    } on PlatformException catch (e) {
      _report('delete', e);
    }
    await _debugWrite(null);
  }

  /// Reads the persisted session into [_user]; a corrupt entry is discarded
  /// rather than crashing the app at startup.
  Future<void> _restore() async {
    String? raw;
    try {
      raw = await _storage.read(key: _userKey);
    } on PlatformException catch (e) {
      // Secure storage is unavailable (missing keychain entitlement): debug builds read their preferences copy.
      _report('read', e);
    }
    if (raw == null || raw.isEmpty) raw = await _debugRead();
    if (raw == null || raw.isEmpty) return;
    try {
      _user = AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      if (kDebugMode) debugPrint('SecureStore: stored session discarded ($e)');
      await clear();
    }
  }
}
