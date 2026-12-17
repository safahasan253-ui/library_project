import 'package:dio/dio.dart';
import '../core/config.dart';

class ApiClient {
  ApiClient({this.token, this.onUnauthorized}) {
    dio = Dio(BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json', 'Accept-Language': 'en'},
    ));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      final t = token?.call();
      if (t != null && t.isNotEmpty) options.headers['Authorization'] = 'Bearer $t';
      handler.next(options);
    }, onError: (e, handler) {
      // Token expired / revoked -> let the session log the user out.
      final hadToken = (token?.call() ?? '').isNotEmpty;
      if (e.response?.statusCode == 401 && hadToken) onUnauthorized?.call();
      handler.next(e);
    }));
  }

  final void Function()? onUnauthorized;

  final String? Function()? token;
  late final Dio dio;
}

String errorMessage(Object? e) {
  if (e is DioException) {
    final d = e.response?.data;
    if (d is Map && d['message'] is String) return d['message'] as String;
    return e.message ?? 'Network error';
  }
  return e.toString();
}
