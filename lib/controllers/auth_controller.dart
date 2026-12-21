import '../core/config.dart';
import '../core/session.dart';
import '../providers/favorites_provider.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';

/// The one place that signs the user in and out.
///
/// It talks to the [AuthService] (real or demo), keeps the token on the
/// device, and updates [SessionProvider] so the whole app reacts.
class AuthController {
  AuthController({
    required AuthService service,
    required SessionProvider session,
    required FavoritesProvider favorites,
  })  : _service = service,
        _session = session,
        _favorites = favorites;

  final AuthService _service;
  final SessionProvider _session;
  final FavoritesProvider _favorites;

  Future<void> register({
    required String name,
    required String phoneNumber,
    required String email,
    required String password,
    required String role,
  }) =>
      _service.register(
        name: name,
        phoneNumber: phoneNumber,
        email: email,
        password: password,
        role: role,
      );

  Future<void> verifyEmail({required String email, required String otp}) =>
      _service.verifyEmail(email: email, otp: otp);

  Future<void> resendOtp({required String email}) => _service.resendOtp(email: email);

  /// On success the session is set and [AuthGate] shows the app by itself.
  Future<void> login({required String phoneNumber, required String password}) async {
    final result = await _service.login(phoneNumber: phoneNumber, password: password);
    await TokenStorage.saveToken(result.token);
    await TokenStorage.saveUser(result.user);
    _session.signIn(
      token: result.token,
      user: result.user,
      avatarPath: await TokenStorage.getAvatar(),
    );
  }

  /// [imagePath] is the profile photo chosen on this device (kept locally).
  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
    String? imagePath,
    String? password,
  }) async {
    final user = _session.user;
    if (user == null) throw Exception('No logged-in user');
    final updated = await _service.updateProfile(
      user: user,
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
    await TokenStorage.saveUser(updated);
    await TokenStorage.saveAvatar(imagePath);
    _session.updateUser(updated, avatarPath: imagePath);
  }

  /// Always ends signed out, even if the server could not be reached.
  Future<void> logout() async {
    try {
      await _service.logout();
    } catch (_) {
      // Ignore: the local sign-out below is what matters to the user.
    }
    await _clearLocal();
  }

  /// The server said the token is no longer valid.
  Future<void> expireSession() => _clearLocal();

  /// Signs the user back in after an app restart, if a saved login exists.
  Future<void> restoreSession() async {
    final token = await TokenStorage.getToken();
    final user = await TokenStorage.getUser();
    // A demo login saved earlier is useless once the real API is switched on.
    final isDemoLogin = token != null && token.startsWith('mock-token-');
    if (isDemoLogin && !AppConfig.useMock) {
      await TokenStorage.clear();
    } else if (token != null && token.isNotEmpty && user != null) {
      _session.signIn(token: token, user: user, avatarPath: await TokenStorage.getAvatar());
    } else if (token != null || user != null) {
      await TokenStorage.clear();
    }
  }

  Future<void> _clearLocal() async {
    await TokenStorage.clear();
    _favorites.clear();
    _session.signOut();
  }
}
