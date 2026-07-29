import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../../models/warehouse_model.dart';

class WarehouseService {
  static String get _baseUrl =>
      dotenv.env['API_URL'] ?? 'http://localhost:5023/api/';
  Future<List<Warehouse>> getAll() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/warehouse'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Warehouse.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load warehouses: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading warehouses: $e');
    }
  }

  Future<Warehouse> getById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/warehouse/$id')
      );

      if (response.statusCode == 200) {
        return Warehouse.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Warehouse not found');
      } else {
        throw Exception('Failed to load warehouse: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading warehouse: $e');
    }
  }

  Future<Warehouse> create(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/warehouse'),
        body: json.encode(data),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Warehouse.fromJson(json.decode(response.body));
      } else {
        final error = json.decode(response.body);
        throw Exception(error['error'] ?? 'Failed to create warehouse');
      }
    } catch (e) {
      throw Exception('Error creating warehouse: $e');
    }
  }

  Future<void> update(int id, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/warehouse/$id'),
        body: json.encode(data),
      );

      if (response.statusCode != 204) {
        final error = json.decode(response.body);
        throw Exception(error['error'] ?? 'Failed to update warehouse');
      }
    } catch (e) {
      throw Exception('Error updating warehouse: $e');
    }
  }

  Future<void> delete(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/warehouse/$id'),
      );

      if (response.statusCode != 204) {
        final error = json.decode(response.body);
        throw Exception(error['error'] ?? 'Failed to delete warehouse');
      }
    } catch (e) {
      throw Exception('Error deleting warehouse: $e');
    }
  }
}
