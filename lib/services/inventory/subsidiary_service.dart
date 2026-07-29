// lib/services/subsidiary_service.dart
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../../models/subsidiary.dart';

class SubsidiaryService {
  static String get _baseUrl =>
      dotenv.env['API_URL'] ?? 'http://localhost:5023/api/';

  static Future<List<Subsidiary>> getAll() async {
    try {
      final url = Uri.parse('$_baseUrl/subsidiary');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Subsidiary.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar subsidiarias: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  static Future<Subsidiary> getById(int id) async {
    try {
      final url = Uri.parse('$_baseUrl/subsidiary/$id');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return Subsidiary.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Subsidiaria no encontrada');
      } else {
        throw Exception('Error al cargar subsidiaria: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  static Future<Subsidiary> create(Subsidiary subsidiary) async {
    try {
      final url = Uri.parse('$_baseUrl/subsidiary');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(subsidiary.toJson()),
      );

      if (response.statusCode == 200) {
        return Subsidiary.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Error al crear subsidiaria: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  static Future<void> update(int id, Subsidiary subsidiary) async {
    try {
      final url = Uri.parse('$_baseUrl/subsidiary/$id');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(subsidiary.toJson()),
      );

      if (response.statusCode != 204) {
        throw Exception(
          'Error al actualizar subsidiaria: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  static Future<void> delete(int id) async {
    try {
      final url = Uri.parse('$_baseUrl/subsidiary/$id');
      final response = await http.delete(url);

      if (response.statusCode != 204) {
        throw Exception(
          'Error al eliminar subsidiaria: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}
