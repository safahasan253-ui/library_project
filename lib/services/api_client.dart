import 'package:dio/dio.dart';

import '../core/config.dart';
import 'token_storage.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  /// Called when the server answers 401 to a normal request (expired token).
  /// main.dart hooks this up to sign the user out.
  void Function()? onUnauthorized;

  late final Dio dio = _build();

  Dio _build() {
    final d = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    d.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (AppConfig.baseUrl.trim().isEmpty) {
            return handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.unknown,
                error: 'The API address is not set yet. Fill AppConfig.baseUrl in lib/core/config.dart.',
              ),
            );
          }
          final token = await TokenStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (e, handler) {
          final path = e.requestOptions.path;
          final isAuthCall = path == ApiEndpoints.login || path == ApiEndpoints.register;
          if (e.response?.statusCode == 401 && !isAuthCall) {
            onUnauthorized?.call();
          }
          handler.next(e);
        },
      ),
    );
    return d;
  }
}

/// Turns any error into a short message that is safe to show in the UI.
String errorMessage(Object? e) {
  if (e is DioException) {
    final data = e.response?.data;
    if (data is Map) {
      final m = data['message'];
      if (m != null && '$m'.trim().isNotEmpty) return '$m';
      final errs = data['errors'];
      if (errs is Map && errs.isNotEmpty) {
        final first = errs.values.first;
        if (first is List && first.isNotEmpty) return '${first.first}';
        if (first != null) return '$first';
      }
    }
    if (e.error is String) return e.error as String;
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The server took too long to answer. Please try again.';
      case DioExceptionType.connectionError:
        return 'Cannot reach the server. Check your connection.';
      default:
        return e.message ?? 'Something went wrong';
    }
  }
  if (e is String) return e;
  if (e is Exception) return e.toString().replaceFirst('Exception: ', '');
  return 'Something went wrong';
}
