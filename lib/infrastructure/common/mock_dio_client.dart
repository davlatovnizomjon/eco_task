import 'package:dio/dio.dart';

import 'package:eco_task/constants/app_config.dart';
import 'package:eco_task/infrastructure/dto/models/app_user.dart';

import 'api_links.dart';
import 'dio_client.dart';
import 'mock_json_data/mock_chat.dart';
import 'mock_json_data/mock_files.dart';
import 'mock_json_data/mock_store.dart';

/// Offline stand-in for [DioClient]. It answers from the in-memory
/// `MockStore` instead of the network.
///
/// Because it only overrides [request], every repository, bloc and screen
/// above it is byte-for-byte the code that will run against the real API —
/// switching back is the one-line change in `AppConfig.useMockData`.
class MockDioClient extends DioClient {
  /// Wraps the same session the real client uses. [actAs], when given, names
  /// the mock account every request is served for (used by `BackendDioClient`,
  /// whose live token means nothing to the mock store).
  MockDioClient(super.session, {this.actAs});

  /// Resolves the mock account to act as; null means "look the token up".
  final AppUser? Function()? actAs;

  /// Round-trip latency the mock simulates, so shimmer loading is visible.
  static const _latency = Duration(milliseconds: 600);

  /// The in-memory backend every request is routed to.
  MockStore get _store => MockStore.instance;

  @override
  Future<Response<dynamic>> request(
    String path, {
    String method = 'GET',
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    await Future<void>.delayed(_latency);
    await throwForcedFailure(path);
    // Bodies arrive as plain maps; anything else (a null body) is empty.
    final body = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    try {
      return Response<dynamic>(
        data: data is FormData ? await _upload(data) : _route(method, path, body, queryParameters ?? const {}),
        statusCode: 200,
        requestOptions: RequestOptions(path: path),
      );
    } on MockFailure catch (failure) {
      await _failure(path, failure.status, failure.detail);
    }
  }

  /// Dispatches `method path` to the store, as the live router would.
  /// Throws [MockFailure] for scripted 4xx answers.
  Object? _route(String method, String path, Map<String, dynamic> body, Map<String, dynamic> query) {
    if (path == ApiLinks.authLogin) return _store.login('${body['login']}', '${body['password']}');
    if (path == ApiLinks.authLogout) return null;
    // The mock backend publishes a version lower than any build, so it never prompts for an update.
    if (path == ApiLinks.appVersion) {
      return {
        'platform': query['platform'],
        'latest_version': '0.0.0',
        'force_update': false,
        'is_maintenance': false,
        'store_url': '',
        'title': '',
        'subtitle': '',
      };
    }
    // The mock backend answers with the dispatcher contacts configured for the build.
    if (path == ApiLinks.supportContact) {
      return {
        'description': 'Har kuni 08:00 – 20:00',
        'phone': AppConfig.supportPhone,
        'telegram': AppConfig.telegramBot,
      };
    }
    // The owner's company screens keep their values in memory in the demo.
    if (path.startsWith('legal/') && path != ApiLinks.legalAbout) {
      return _company(path, method, body);
    }
    if (path == 'notifications/announce/') return {'recipients': 3};
    if (path == ApiLinks.legalAbout) {
      return {
        'title': 'Eco Task haqida',
        'message':
            'Eco Task — ko‘kalamzorlashtirish va ko‘chat ekish bilan shug‘ullanadigan jamoa.\n\n'
            'Biz bog‘ va gulzorlarni parvarishlaymiz, ko‘chat yetkazib beramiz va ekamiz.\n\n'
            'Buyurtmangiz bo‘yicha savollar bo‘lsa, dispetcherga murojaat qiling.',
      };
    }
    final me = actAs?.call() ?? _store.userForToken(session.token);
    if (me == null) throw const MockFailure(401, 'Seans tugagan. Qayta kiring.');
    final seg = path.split('/');
    final post = method == 'POST';
    switch (seg.first) {
      case 'tasks':
        return _tasks(me, method, seg, body, query);
      case 'users':
        return _users(me, method, seg, body, query);
      case 'notifications':
        if (seg.length > 1 && seg[1] == 'unread-count') return {'unread': _store.notifications(me, const {})['unread']};
        if (!post) return _store.notifications(me, query);
        _store.markRead(me, body);
        return const <String, dynamic>{};
      case 'dashboard':
        return _store.dashboard(me);
      case 'reports':
        if (seg.length > 1 && seg[1] == 'stats') return _store.stats(me, query);
        if (seg.length > 1 && seg[1] == 'export') return const <String, dynamic>{};
        if (seg.length > 1 && seg[1] == 'overview') return _store.overview(me, query);
        return _store.reports(me, query);
      case 'account':
        if (seg.length > 1) return _store.changePassword(me, body);
        return method == 'GET' ? me.toJson() : _store.updateAccount(me, body);
      case 'conversations':
        return MockChat.instance.route(me, method, seg, body, query);
      case 'calls':
        return MockChat.instance.callAction(me, seg, body);
    }
    throw MockFailure(404, 'Mock uchun bu endpoint yozilmagan: $path');
  }

  /// `POST files/` — keeps the uploaded bytes in the mock file store.
  Future<Object?> _upload(FormData form) async {
    final entry = form.files.firstWhere((e) => e.key == 'file');
    final bytes = <int>[for (final chunk in await entry.value.finalize().toList()) ...chunk];
    final duration = form.fields.where((f) => f.key == 'duration_ms').firstOrNull?.value;
    return MockFiles.instance
        .add(
          bytes,
          name: entry.value.filename ?? 'file',
          contentType: entry.value.contentType?.mimeType ?? 'application/octet-stream',
          durationMs: duration == null ? null : int.tryParse(duration),
        )
        .toJson();
  }

  @override
  Future<List<int>> bytes(String path) async {
    if (path.startsWith('reports/')) throw const MockFailure(400, 'Fayl yuklab olish demo rejimida mavjud emas.');
    final id = int.tryParse(path.split('/').where((s) => s.isNotEmpty).last);
    final data = id == null ? null : MockFiles.instance.bytes(id);
    if (data == null) throw const MockFailure(404, 'Fayl topilmadi.');
    return data;
  }

  /// Demo values of the owner's switches and the three public texts.
  static final Map<String, dynamic> _companyState = {
    'auto_accept_orders': false,
    'default_currency': 'USD',
    'terms': {'title': '', 'message': '1. Umumiy qoidalar\nIlovadan foydalanish orqali shartlarga rozilik bildirasiz.'},
    'privacy': {'title': '', 'message': '1. Qanday ma’lumot yig‘amiz\nIsm, telefon va manzil — faqat xizmat uchun.'},
    'about': {'title': 'Eco Task haqida', 'message': 'Ko‘kalamzorlashtirish bilan shug‘ullanamiz.', 'instagram': ''},
  };

  /// `legal/settings/` and `legal/<kind>/` (+ `edit/`) of the demo owner.
  Object? _company(String path, String method, Map<String, dynamic> body) {
    final seg = path.split('/').where((s) => s.isNotEmpty).toList();
    if (seg[1] == 'settings') {
      if (method == 'PATCH') _companyState.addAll(body);
      return {
        'auto_accept_orders': _companyState['auto_accept_orders'],
        'default_currency': _companyState['default_currency'],
      };
    }
    final text = (_companyState[seg[1]] as Map<String, dynamic>?) ?? <String, dynamic>{};
    if (method == 'PUT') text.addAll(body);
    return text;
  }

  /// Routes the `tasks/...` family.
  Object? _tasks(AppUser me, String method, List<String> seg, Map<String, dynamic> body, Map<String, dynamic> query) {
    if (seg.length == 1) return method == 'POST' ? _store.createTask(me, body) : _store.tasksPage(me, query);
    final id = seg[1];
    if (seg.length == 2 && method == 'DELETE') return _store.deleteTask(id);
    if (seg.length == 2) return method == 'PUT' ? _store.editTask(id, body) : _store.task(id);
    if (seg.length == 4 && seg[2] == 'comments') return _store.deleteComment(id, int.parse(seg[3]));
    return switch (seg[2]) {
      'cancel' => _store.cancelTask(me, id, body),
      'fail' => _store.failTask(me, id, body),
      'comments' => _store.addComment(me, id, body),
      'submit' => _store.submit(me, id, body),
      'approve' => _store.approve(me, id),
      'confirm' => _store.confirm(me, id),
      'take' => _store.take(me, id),
      _ => throw MockFailure(404, 'Mock uchun bu endpoint yozilmagan: ${seg.join('/')}'),
    };
  }

  /// Routes the `users/...` family.
  Object? _users(AppUser me, String method, List<String> seg, Map<String, dynamic> body, Map<String, dynamic> query) {
    if (seg.length == 1) return method == 'POST' ? _store.addUser(body) : _store.usersPage(me, query);
    if (seg.length == 2 && method == 'DELETE') return _store.deleteUser(seg[1]);
    if (seg.length == 2 && method == 'PATCH') return _store.updateUser(seg[1], body);
    return _store.user(seg[1]);
  }

  /// Builds the same RFC 7807 body the live backend sends and runs it
  /// through [mapError], so the mock throws real typed failures and never
  /// returns to its caller.
  Future<Never> _failure(String path, int status, String detail) async {
    final options = RequestOptions(path: path);
    throw await mapError(
      DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: status,
          data: {'title': 'Xatolik', 'status': status, 'detail': detail, 'traceId': 'mock-trace'},
        ),
      ),
    );
  }
}
