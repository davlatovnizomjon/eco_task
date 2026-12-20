import 'package:eco_task/helpers/response_helper.dart';

import '../common/dio_client.dart';
import '../dto/models/company_settings.dart';

/// What the owner manages about the company itself: the switches (auto-accept, currency), the three public texts and
/// announcements to the people.
class CompanyRepository {
  /// Settings of the last successful answer; null until one arrives.
  CompanySettings? _settings;

  /// Settings fetched earlier in this run.
  CompanySettings? get cachedSettings => _settings;

  /// Loads the company's switches.
  Future<CompanySettings> getSettings() async {
    final response = await dioClient.get('legal/settings/');
    return _settings = CompanySettings.fromJson((response.data as Map).cast<String, dynamic>());
  }

  /// Saves the given switches; the others stay.
  Future<CompanySettings> saveSettings({bool? autoAccept, String? currency}) async {
    final response = await dioClient.patch(
      'legal/settings/',
      data: {'auto_accept_orders': ?autoAccept, 'default_currency': ?currency},
    );
    return _settings = CompanySettings.fromJson((response.data as Map).cast<String, dynamic>());
  }

  /// Loads the text of [kind] (`terms`, `privacy` or `about`). Nothing published yet (404) answers an empty text.
  Future<CompanyText> getText(String kind) async {
    try {
      final response = await dioClient.get('legal/$kind/');
      return CompanyText.fromJson((response.data as Map).cast<String, dynamic>());
    } on MessageErrorResponse catch (e) {
      if (e.statusCode != 404) rethrow;
      return const CompanyText();
    }
  }

  /// Publishes the text of [kind]; the About page also takes [imageUrl] and [instagram].
  Future<void> saveText(String kind, {String title = '', required String message, String? instagram}) =>
      dioClient.put('legal/$kind/edit/', data: {'title': title, 'message': message, 'instagram': ?instagram});

  /// Sends an announcement to [audience] (`all`, `workers`, `managers` or `clients`); answers how many people got it.
  Future<int> announce({required String audience, required String title, required String body}) async {
    final response = await dioClient.post(
      'notifications/announce/',
      data: {'audience': audience, 'title': title, 'body': body},
    );
    return ((response.data as Map)['recipients'] as num?)?.toInt() ?? 0;
  }
}
