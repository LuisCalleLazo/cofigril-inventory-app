// base_service.dart
import 'package:cofigril_app/models/file_response.dart';
import 'package:cofigril_app/services/api_client.dart';
import 'package:cofigril_app/services/api_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';
import '../models/api_response.dart';
import 'dart:typed_data';

class BaseService {
  final Dio _dio = ApiClient.dio;

  /// GET request
  Future<T> get<T>({
    required String endpoint,
    required T Function(dynamic) fromJson,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _dio.get(endpoint, queryParameters: queryParams);
      return _handleResponse(response, fromJson, false);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<FileResponse> getFile({
    required String endpoint,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParams,
        options: Options(responseType: ResponseType.bytes),
      );

      final contentDisposition = response.headers.value('content-disposition');

      final fileName = _extractFileName(contentDisposition);

      return FileResponse(
        bytes: Uint8List.fromList(response.data as List<int>),
        fileName: fileName,
      );
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<Uint8List> getPdf({
    required String endpoint,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParams,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data as List<int>);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<Uint8List> postPdf({required String endpoint, dynamic data}) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data as List<int>);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  /// POST request
  Future<T> post<T>({
    required String endpoint,
    required T Function(dynamic) fromJson,
    dynamic data,
  }) async {
    try {
      final response = await _dio.post(endpoint, data: data);
      return _handleResponse(response, fromJson, true);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  /// PUT request
  Future<T> put<T>({
    required String endpoint,
    required T Function(dynamic) fromJson,
    dynamic data,
  }) async {
    try {
      final response = await _dio.put(endpoint, data: data);
      return _handleResponse(response, fromJson, true);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  /// DELETE request
  Future<T> delete<T>({
    required String endpoint,
    required T Function(dynamic) fromJson,
    dynamic data,
  }) async {
    try {
      final response = await _dio.delete(endpoint, data: data);
      return _handleResponse(response, fromJson, true);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  /// Convierte el error de Dio y avisa con un toast cuando falta permiso (403).
  ApiException _fromDio(DioException e) {
    final exception = ApiException.fromDio(e);
    if (exception.statusCode == 403) {
      toastification.show(
        title: const Text('Acceso denegado'),
        description: Text(exception.message),
        type: ToastificationType.warning,
        autoCloseDuration: const Duration(seconds: 5),
      );
    }
    return exception;
  }

  /// Procesa la respuesta esperando el wrapper ApiResponse
  T _handleResponse<T>(
    Response response,
    T Function(dynamic) fromJson,
    bool isAction,
  ) {
    final json = response.data as Map<String, dynamic>;

    // Procesar ApiResponse wrapper
    final apiResponse = ApiResponse.fromJson(json);

    if (!apiResponse.success) {
      toastification.show(
        title: const Text('Ocurrio un error'),
        description: Text(apiResponse.message ?? ""),
        type: ToastificationType.error,
        autoCloseDuration: const Duration(seconds: 5),
      );
      throw ApiException(
        message: apiResponse.message ?? 'Error en la solicitud',
        statusCode: response.statusCode,
      );
    }

    if (isAction) {
      toastification.show(
        title: const Text('Guardado correctamente'),
        description: Text(apiResponse.message ?? ""),
        type: ToastificationType.success,
        autoCloseDuration: const Duration(seconds: 5),
      );
    }

    if (apiResponse.data == null) {
      throw const ApiException(message: 'No se recibieron datos');
    }

    return fromJson(apiResponse.data);
  }

  String _extractFileName(String? contentDisposition) {
    if (contentDisposition == null) {
      return 'backup';
    }

    final match = RegExp(
      r'filename\*?=(?:UTF-8'
      ')?["]?([^";]+)["]?',
      caseSensitive: false,
    ).firstMatch(contentDisposition);

    return match?.group(1) ?? 'backup';
  }
}
