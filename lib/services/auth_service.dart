import 'package:dio/dio.dart';

import '../core/config.dart';
import '../models/user.dart';
import 'api_client.dart';

class AuthResult {
  const AuthResult({required this.user, required this.token});
  final User user;
  final String token;
}

/// What the app needs from the auth backend. Two implementations:
/// [ApiAuthService] (Laravel) and MockAuthService (demo, no server).
abstract class AuthService {
  Future<void> register({
    required String name,
    required String phoneNumber,
    required String email,
    required String password,
    required String role,
  });

  Future<void> verifyEmail({required String email, required String otp});

  Future<void> resendOtp({required String email});

  Future<AuthResult> login({required String phoneNumber, required String password});

  /// Returns the updated user.
  Future<User> updateProfile({
    required User user,
    required String name,
    required String email,
    required String phone,
    String? password,
  });

  Future<void> logout();
}

class ApiAuthService implements AuthService {
  ApiAuthService(this._api);
  final ApiClient _api;

  Dio get _dio => _api.dio;

  @override
  Future<void> register({
    required String name,
    required String phoneNumber,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.register,
        data: {
          'name': name.trim(),
          'phone': phoneNumber.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
          'password_confirmation': password,
          'role': role,
        },
      );
    } on DioException catch (e) {
      throw Exception(errorMessage(e));
    }
  }

  @override
  Future<void> verifyEmail({required String email, required String otp}) async {
    try {
      await _dio.post(
        ApiEndpoints.verifyEmail,
        data: {'email': email.trim().toLowerCase(), 'code': otp.trim()},
      );
    } on DioException catch (e) {
      throw Exception(errorMessage(e));
    }
  }

  @override
  Future<void> resendOtp({required String email}) async {
    if (ApiEndpoints.resendOtp.isEmpty) {
      throw Exception('Resending the code is not available yet.');
    }
    try {
      await _dio.post(ApiEndpoints.resendOtp, data: {'email': email.trim().toLowerCase()});
    } on DioException catch (e) {
      throw Exception(errorMessage(e));
    }
  }

  @override
  Future<AuthResult> login({required String phoneNumber, required String password}) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {'phone': phoneNumber.trim(), 'password': password},
      );
      final data = response.data['data'];
      return AuthResult(
        user: User.fromJson(Map<String, dynamic>.from(data['user'] as Map)),
        token: data['token'] as String,
      );
    } on DioException catch (e) {
      throw Exception(errorMessage(e));
    }
  }

  @override
  Future<User> updateProfile({
    required User user,
    required String name,
    required String email,
    required String phone,
    String? password,
  }) async {
    if (ApiEndpoints.updateProfile.isEmpty) {
      // No backend route yet: name / email / phone are kept on the device only,
      // but a password change cannot be faked, so say so.
      if (password != null && password.isNotEmpty) {
        throw Exception('Changing the password is not available yet.');
      }
    } else {
      try {
        await _dio.put(ApiEndpoints.updateProfile, data: {
          'name': name.trim(),
          'email': email.trim().toLowerCase(),
          'phone': phone.trim(),
          if (password != null && password.isNotEmpty) 'password': password,
        });
      } on DioException catch (e) {
        throw Exception(errorMessage(e));
      }
    }
    return user.copyWith(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phoneNumber: phone.trim(),
    );
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } on DioException catch (e) {
      throw Exception(errorMessage(e));
    }
  }
}
