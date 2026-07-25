enum WarehouseLocationType {
  physical,
  virtual,
  zone,
  shelf,
  bin,
}

extension WarehouseLocationTypeExtension on WarehouseLocationType {
  String get value {
    switch (this) {
      case WarehouseLocationType.physical:
        return 'Física';
      case WarehouseLocationType.virtual:
        return 'Virtual';
      case WarehouseLocationType.zone:
        return 'Zona';
      case WarehouseLocationType.shelf:
        return 'Estante';
      case WarehouseLocationType.bin:
        return 'Compartimento';
    }
  }

  static WarehouseLocationType fromInt(int value) {
    switch (value) {
      case 0:
        return WarehouseLocationType.physical;
      case 1:
        return WarehouseLocationType.virtual;
      case 2:
        return WarehouseLocationType.zone;
      case 3:
        return WarehouseLocationType.shelf;
      case 4:
        return WarehouseLocationType.bin;
      default:
        return WarehouseLocationType.physical;
    }
  }

  static WarehouseLocationType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'virtual':
        return WarehouseLocationType.virtual;
      case 'zone':
        return WarehouseLocationType.zone;
      case 'shelf':
        return WarehouseLocationType.shelf;
      case 'bin':
        return WarehouseLocationType.bin;
      default:
        return WarehouseLocationType.physical;
    }
  }
}

class WarehouseLocation {
  final int id;
  final String code;
  final String name;
  final int order;
  final bool isStorageLocation;
  final WarehouseLocationType warehouseLocationType;
  final int warehouseId;
  final int? categoryId;
  final int? parentLocationId;

  WarehouseLocation({
    required this.id,
    required this.code,
    required this.name,
    required this.order,
    required this.isStorageLocation,
    required this.warehouseLocationType,
    required this.warehouseId,
    this.categoryId,
    this.parentLocationId,
  });

  factory WarehouseLocation.fromJson(Map<String, dynamic> json) {
    print('🔧 Parseando WarehouseLocation desde JSON: $json');
    
    WarehouseLocationType type;
    final typeValue = json['warehouseLocationType'];
    
    if (typeValue is int) {
      type = WarehouseLocationTypeExtension.fromInt(typeValue);
      print('📌 Tipo parseado desde int: $typeValue -> ${type.value}');
    } else if (typeValue is String) {
      type = WarehouseLocationTypeExtension.fromString(typeValue);
      print('📌 Tipo parseado desde string: $typeValue -> ${type.value}');
    } else {
      type = WarehouseLocationType.physical;
      print('⚠️ Tipo desconocido, usando default: physical');
    }

    final location = WarehouseLocation(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      order: json['order'] ?? 0,
      isStorageLocation: json['isStorageLocation'] ?? false,
      warehouseLocationType: type,
      warehouseId: json['warehouseId'] ?? 0,
      categoryId: json['categoryId'],
      parentLocationId: json['parentLocationId'],
    );
    
    print('✅ WarehouseLocation parseado: ${location.name}');
    return location;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'order': order,
      'isStorageLocation': isStorageLocation,
      'warehouseLocationType': warehouseLocationType.index,
      'warehouseId': warehouseId,
      'categoryId': categoryId,
      'parentLocationId': parentLocationId,
    };
  }

  WarehouseLocation copyWith({
    int? id,
    String? code,
    String? name,
    int? order,
    bool? isStorageLocation,
    WarehouseLocationType? warehouseLocationType,
    int? warehouseId,
    int? categoryId,
    int? parentLocationId,
  }) {
    return WarehouseLocation(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      order: order ?? this.order,
      isStorageLocation: isStorageLocation ?? this.isStorageLocation,
      warehouseLocationType: warehouseLocationType ?? this.warehouseLocationType,
      warehouseId: warehouseId ?? this.warehouseId,
      categoryId: categoryId ?? this.categoryId,
      parentLocationId: parentLocationId ?? this.parentLocationId,
    );
  }
}