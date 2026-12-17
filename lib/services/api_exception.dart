import 'dart:convert';

import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException({required this.message, this.statusCode});

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'No fue posible conectar con el servidor.',
        );

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final data = e.response?.data;

        String message = 'Ha ocurrido un error.';

        // Las descargas (PDF, backup) piden bytes: el error JSON llega como bytes
        dynamic body = data;
        if (data is List<int>) {
          try {
            body = jsonDecode(utf8.decode(data));
          } catch (_) {
            body = null;
          }
        }

        if (body is Map<String, dynamic>) {
          message =
              body['message']?.toString() ??
              body['title']?.toString() ??
              message;
        }

        return ApiException(message: message, statusCode: statusCode);

      case DioExceptionType.cancel:
        return const ApiException(message: 'La solicitud fue cancelada.');

      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Certificado de seguridad inválido.',
        );

      case DioExceptionType.unknown:
        return ApiException(message: e.message ?? 'Error inesperado.');
      case DioExceptionType.transformTimeout:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isValidationError => statusCode == 400 || statusCode == 422;
  bool get isServerError => (statusCode ?? 0) >= 500;

  @override
  String toString() => message;
}
