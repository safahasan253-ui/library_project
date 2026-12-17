/// Run against the real Laravel API with:
///   flutter run --dart-define=USE_MOCK=false --dart-define=BASE_URL=http://10.0.2.2:8000/api
///
/// The login screen is shown first. To skip it while developing:
///   --dart-define=REQUIRE_LOGIN=false
class AppConfig {
  static const bool useMock = bool.fromEnvironment('USE_MOCK', defaultValue: true);
  static const bool requireLogin = bool.fromEnvironment('REQUIRE_LOGIN', defaultValue: true);
  static const String baseUrl =
      String.fromEnvironment('BASE_URL', defaultValue: 'http://10.0.2.2:8000/api');
}
