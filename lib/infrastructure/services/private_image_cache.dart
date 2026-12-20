import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:eco_task/infrastructure/common/dio_client.dart';

/// Disk cache of the API's private pictures, used by `cached_network_image`. The download goes through [dioClient], so
/// it carries the session's token, renews an expired one and works with the mock backend; the cache only stores bytes.
/// Emptied on sign-out, so the next person on the phone finds nothing of the previous one.
abstract final class PrivateImageCache {
  /// The cache behind every private picture.
  static final manager = CacheManager(
    Config(
      'privateImages',
      stalePeriod: const Duration(days: 30),
      maxNrOfCacheObjects: 300,
      fileService: _ApiFileService(),
    ),
  );

  /// Removes every stored picture; a failure is ignored (sign-out must never depend on the disk).
  static Future<void> clear() async {
    try {
      await manager.emptyCache();
    } catch (_) {
      // Nothing to do: the entries expire on their own.
    }
  }
}

/// Fetches a file for the cache with the app's HTTP client; the "url" is a path of the API.
class _ApiFileService extends FileService {
  @override
  Future<FileServiceResponse> get(String url, {Map<String, String>? headers}) async =>
      _BytesResponse(await dioClient.bytes(url));
}

/// A downloaded file handed to the cache manager. A file never changes under its id, so it stays valid long.
class _BytesResponse implements FileServiceResponse {
  /// Content of the file.
  final List<int> bytes;

  /// Wraps [bytes].
  _BytesResponse(this.bytes);

  @override
  Stream<List<int>> get content => Stream.value(bytes);

  @override
  int get contentLength => bytes.length;

  @override
  int get statusCode => 200;

  @override
  DateTime get validTill => DateTime.now().add(const Duration(days: 30));

  @override
  String? get eTag => null;

  @override
  String get fileExtension => '';
}
