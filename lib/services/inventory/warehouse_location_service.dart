import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../../models/warehouse_location_model.dart';

class WarehouseLocationService {
  static String get _baseUrl =>
      dotenv.env['API_URL'] ?? 'http://localhost:5023/api/';
  Future<List<WarehouseLocation>> getAll() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/warehouse/locations')
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => WarehouseLocation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load locations: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading locations: $e');
    }
  }

  Future<List<WarehouseLocation>> getByWarehouseId(int warehouseId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/warehouse/$warehouseId/locations')
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => WarehouseLocation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load locations: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading locations: $e');
    }
  }

  Future<WarehouseLocation> getById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/warehouse/locations/$id')
      );

      if (response.statusCode == 200) {
        return WarehouseLocation.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Location not found');
      } else {
        throw Exception('Failed to load location: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading location: $e');
    }
  }

  Future<WarehouseLocation> create(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/warehouse/locations'),
        body: json.encode(data),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return WarehouseLocation.fromJson(json.decode(response.body));
      } else {
        final error = json.decode(response.body);
        throw Exception(error['error'] ?? 'Failed to create location');
      }
    } catch (e) {
      throw Exception('Error creating location: $e');
    }
  }

  Future<void> update(int id, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/warehouse/locations/$id'),
        body: json.encode(data),
      );

      if (response.statusCode != 204) {
        final error = json.decode(response.body);
        throw Exception(error['error'] ?? 'Failed to update location');
      }
    } catch (e) {
      throw Exception('Error updating location: $e');
    }
  }

  Future<void> delete(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/warehouse/locations/$id')
      );

      if (response.statusCode != 204) {
        final error = json.decode(response.body);
        throw Exception(error['error'] ?? 'Failed to delete location');
      }
    } catch (e) {
      throw Exception('Error deleting location: $e');
    }
  }
}