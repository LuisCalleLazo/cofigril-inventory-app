import 'package:cofigril_app/models/inventory/warehouse_location_model.dart';

class WarehouseModel {
  final int id;
  final String name;
  final String description;
  final int subsidiaryId;
  final String? subsidiaryName;
  final List<WarehouseLocation>? warehouseLocations;

  WarehouseModel({
    required this.id,
    required this.name,
    required this.description,
    required this.subsidiaryId,
    this.subsidiaryName,
    this.warehouseLocations,
  });

  factory WarehouseModel.fromJson(Map<String, dynamic> json) {
    return WarehouseModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      subsidiaryId: json['subsidiaryId'] ?? 0,
      subsidiaryName: json['subsidiaryName'] as String?,
      warehouseLocations: (json['warehouseLocations'] as List<dynamic>?)
          ?.map((e) => WarehouseLocation.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'subsidiaryId': subsidiaryId,
    };
  }

  WarehouseModel copyWith({
    int? id,
    String? name,
    String? description,
    int? subsidiaryId,
    String? subsidiaryName,
    List<WarehouseLocation>? warehouseLocations,
  }) {
    return WarehouseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      subsidiaryId: subsidiaryId ?? this.subsidiaryId,
      subsidiaryName: subsidiaryName ?? this.subsidiaryName,
      warehouseLocations: warehouseLocations ?? this.warehouseLocations,
    );
  }
}