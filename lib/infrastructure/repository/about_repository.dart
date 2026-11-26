import '../common/api_links.dart';
import '../common/dio_client.dart';
import '../dto/models/about_info.dart';

/// Source of the "About us" page: the text the owner publishes in the admin (public, so any signed-in client can read it).
class AboutRepository {
  /// Page content of the last successful answer; null until one arrives.
  AboutInfo? _cached;

  /// Content fetched earlier in this run, shown at once while a fresh copy loads.
  AboutInfo? get cached => _cached;

  /// Loads the page text.
  Future<AboutInfo> getAbout() async {
    final response = await dioClient.get(ApiLinks.legalAbout);
    return _cached = AboutInfo.fromJson(response.data as Map<String, dynamic>);
  }
}
