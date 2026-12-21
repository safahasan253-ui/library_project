/// App-wide settings.
///
/// HOW TO CONNECT THE REAL BACKEND
///   1. Put your Laravel API address in [AppConfig.baseUrl] below
///      (or pass --dart-define=BASE_URL=...).
///   2. Set [AppConfig.useMock] to false (or pass --dart-define=USE_MOCK=false).
///
/// While [useMock] is true the app runs on built-in demo data and a fake
/// login, so you can run everything without a server.
///   Demo logins (password 123456):  borrower 0911111111   owner 0922222222
///   Demo email code: 123456
class AppConfig {
  static const bool useMock = bool.fromEnvironment('USE_MOCK', defaultValue: false);

  /// Show the login screen first. Turn off while developing:
  ///   --dart-define=REQUIRE_LOGIN=false
  static const bool requireLogin = bool.fromEnvironment('REQUIRE_LOGIN', defaultValue: true);

  /// TODO: fill in, e.g. 'http://<your-host>:8000/api'. Blank on purpose.
  static const String baseUrl = String.fromEnvironment('BASE_URL', defaultValue: 'http://10.65.10.130:8000/api');
}

/// Every API path in one place (relative to [AppConfig.baseUrl]).
/// Paths left as '' are not available on the backend yet; the app skips them.
class ApiEndpoints {
  // Auth
  static const String register = '/register';
  static const String verifyEmail = '/verify-email';
  static const String resendOtp = ''; // TODO: fill in when the backend has it
  static const String login = '/login';
  static const String logout = '/logout';
  static const String updateProfile = ''; // TODO: fill in when the backend has it

  // Catalog
  static const String categories = '/categories';
  static const String books = '/books';
  static String book(int id) => '/books/$id';
  static const String favorites = '/favorites';
  static String favorite(int bookId) => '/favorites/$bookId';

  // Orders
  static const String myOrders = '/my-orders';
}
