

import 'package:dio/dio.dart';

import '../models/user.dart';
import 'api_client.dart';
import 'token_storage.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final Dio _dio = ApiClient.instance.dio;

  User? _currentUser;

  User? get currentUser => _currentUser;

  // 1. Register
  Future<void> register({
    required String name,
    required String phoneNumber,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      await _dio.post(
        '/register',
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
      throw Exception(_getErrorMessage(e));
    }
  }

  // 2. Verify Email
  Future<void> verifyEmail({
    required String email,
    required String otp,
  }) async {
    try {
      await _dio.post(
        '/verify-email',
        data: {
          'email': email.trim().toLowerCase(),
          'code': otp.trim(),
        },
      );
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // 3. Resend OTP
  // لا يوجد مسار لإعادة الإرسال ضمن مسارات Backend التي اطلعنا عليها.
  Future<void> resendOtp({required String email}) async {
    throw Exception(
      'Resend OTP endpoint is not available in the backend yet.',
    );
  }

  // 4. Login
  Future<User> login({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {
          'phone': phoneNumber.trim(),
          'password': password,
        },
      );

      final data = response.data['data'];

      final token = data['token'] as String;
      final userData = data['user'] as Map<String, dynamic>;

      await TokenStorage.saveToken(token);

      _currentUser = User.fromJson(userData);

      return _currentUser!;
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // 5. Update Profile
  // حالياً تعديل محلي فقط، لأن مسار تحديث الملف الشخصي غير متوفر لدينا.
  Future<void> updateProfile({required String name}) async {
    final user = _currentUser;

    if (user == null) {
      throw Exception('No logged-in user');
    }

    _currentUser = user.copyWith(name: name.trim());
  }

  // 6. Logout
  Future<void> logout() async {
    try {
      await _dio.post('/logout');

      await TokenStorage.deleteToken();

      _currentUser = null;
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  String _getErrorMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      if (data['message'] != null) {
        return data['message'].toString();
      }

      if (data['errors'] is Map) {
        final errors = data['errors'] as Map;
        final firstError = errors.values.first;

        if (firstError is List && firstError.isNotEmpty) {
          return firstError.first.toString();
        }
      }
    }

    return e.message ?? 'Something went wrong';
  }
}
