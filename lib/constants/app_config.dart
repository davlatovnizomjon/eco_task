/// Build-time switches that decide which backend the app talks to.
///
/// Both values can be overridden per build:
/// `flutter run --dart-define=USE_MOCK_DATA=true --dart-define=API_HOST=http://10.0.2.2:8000`
class AppConfig {
  /// Private constructor — the class is a namespace of constants.
  const AppConfig._();

  /// While true every request is answered by `MockDioClient` from the
  /// in-memory store behind `mock_json_data/`, so every flow is demoable with
  /// no server. While false the app talks to the Django backend; the few
  /// features it does not have yet (expenses, requests, dashboard, reports)
  /// are still answered by the mock store. Nothing else changes when it
  /// flips: repositories, blocs and screens are identical either way.
  static const useMockData = bool.fromEnvironment('USE_MOCK_DATA');

  /// Telegram bot clients are sent to (the mobile app no longer serves the client role).
  static const telegramBot = String.fromEnvironment('TELEGRAM_BOT', defaultValue: '@ecodoctor_support');

  /// Origin of the backend, without a path (`http://localhost:8000` for a local `runserver`).
  static const apiHost = String.fromEnvironment('API_HOST', defaultValue: 'http://localhost:8000');

  /// Dispatcher phone the mock backend answers `support/` with; the live app reads it from the API.
  static const supportPhone = String.fromEnvironment('SUPPORT_PHONE', defaultValue: '+998 70 038 32 33');

  /// Debug aid for trying the error screens: every request except sign-in fails with the named error —
  /// `net`, `timeout`, `500`, `403`, `401`, `404`, `429` or `unknown` (e.g. `--dart-define=FORCE_ERROR=net`).
  /// Empty (the default) and in release builds nothing is forced.
  static const forceError = String.fromEnvironment('FORCE_ERROR');

  /// Brand name shown next to the app mark.
  static const brandName = 'Eco Task';
}
