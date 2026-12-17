// lib/services/note_service.dart
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'api_config.dart';

class NoteService {
  static Dio get _dio => Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      responseType: ResponseType.bytes,
    ),
  );

  /// Obtener nota de venta
  static Future<Uint8List> getNotaVenta() async {
    try {
      final response = await _dio.get('/notes/venta');
      return response.data as Uint8List;
    } catch (e) {
      throw Exception('Error al obtener nota de venta: $e');
    }
  }

  /// Obtener nota de compra
  static Future<Uint8List> getNotaCompra() async {
    try {
      final response = await _dio.get('/notes/compra');
      return response.data as Uint8List;
    } catch (e) {
      throw Exception('Error al obtener nota de compra: $e');
    }
  }

  /// Obtener nota de ingreso
  static Future<Uint8List> getNotaIngreso() async {
    try {
      final response = await _dio.get('/notes/ingreso');
      return response.data as Uint8List;
    } catch (e) {
      throw Exception('Error al obtener nota de ingreso: $e');
    }
  }

  /// Obtener nota de salida
  static Future<Uint8List> getNotaSalida() async {
    try {
      final response = await _dio.get('/notes/salida');
      return response.data as Uint8List;
    } catch (e) {
      throw Exception('Error al obtener nota de salida: $e');
    }
  }

  /// Obtener nota de traspaso
  static Future<Uint8List> getNotaTraspaso() async {
    try {
      final response = await _dio.get('/notes/traspaso');
      return response.data as Uint8List;
    } catch (e) {
      throw Exception('Error al obtener nota de traspaso: $e');
    }
  }
}
