// Modelo simplificado que coincide con WarehouseLocationDto del backend
// Los campos con [JsonIgnore] no llegan al cliente
class WarehouseLocation {
  final int id;
  final String code;
  final String name;
  final int warehouseId;

  WarehouseLocation({
    required this.id,
    required this.code,
    required this.name,
    required this.warehouseId,
  });

  factory WarehouseLocation.fromJson(Map<String, dynamic> json) {
    return WarehouseLocation(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      warehouseId: json['warehouseId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'warehouseId': warehouseId,
    };
  }

  WarehouseLocation copyWith({
    int? id,
    String? code,
    String? name,
    int? warehouseId,
  }) {
    return WarehouseLocation(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      warehouseId: warehouseId ?? this.warehouseId,
    );
  }
}