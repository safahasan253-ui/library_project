import '../models/user.dart';
import '../services/auth_service.dart';

class AuthController {
  AuthController({AuthService? authService})
      : _authService = authService ?? AuthService.instance;

  final AuthService _authService;

  User? get currentUser => _authService.currentUser;

  Future<User> register({
    required String name,
    required String phoneNumber,
    required String password,
    required String role,
  }) {
    return _authService.register(
      name: name,
      phoneNumber: phoneNumber,
      password: password,
      role: role,
    );
  }

  Future<User> login({
    required String phoneNumber,
    required String password,
  }) {
    return _authService.login(
      phoneNumber: phoneNumber,
      password: password,
    );
  }

  Future<void> updateProfile({required String name}) {
    return _authService.updateProfile(name: name);
  }

  Future<void> logout() {
    return _authService.logout();
  }
}
