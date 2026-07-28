// base_service.dart
import 'package:cofigril_app/services/api_client.dart';
import 'package:cofigril_app/services/api_exception.dart';
import 'package:dio/dio.dart';
import '../models/api_response.dart';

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
      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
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
      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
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
      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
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
      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Procesa la respuesta esperando el wrapper ApiResponse
  T _handleResponse<T>(Response response, T Function(dynamic) fromJson) {
    final json = response.data as Map<String, dynamic>;

    // Procesar ApiResponse wrapper
    final apiResponse = ApiResponse.fromJson(json);

    if (!apiResponse.success) {
      throw ApiException(
        message: apiResponse.message ?? 'Error en la solicitud',
        statusCode: response.statusCode,
      );
    }

    if (apiResponse.data == null) {
      throw const ApiException(message: 'No se recibieron datos');
    }

    return fromJson(apiResponse.data);
  }
}
