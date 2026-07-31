import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'local_storage_service.dart';

class ApiClient {
  ApiClient._();
  static String get _baseUrl {
    if (kIsWeb) {
      return const String.fromEnvironment(
        'API_URL',
        defaultValue: 'https://cofigril.duckdns.org/api/',
      );
    }

    return dotenv.env['API_URL']!;
  }

  static final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: _baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        )
        ..interceptors.add(AuthInterceptor())
        ..interceptors.add(
          LogInterceptor(requestBody: true, responseBody: true),
        );
}

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await LocalStorageService.getAccessToken();

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Aquí luego puedes manejar 401
    // refrescar token
    // cerrar sesión
    handler.next(err);
  }
}
