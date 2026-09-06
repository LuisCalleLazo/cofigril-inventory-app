class MachineModel {
  final int id;
  final String code;
  final String name;
  final String description;
  final String? brand;
  final String? model;
  final String? serialNumber;
  final DateTime? acquisitionDate;
  final DateTime? decommissionDate;

  MachineModel({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    this.brand,
    this.model,
    this.serialNumber,
    this.acquisitionDate,
    this.decommissionDate,
  });

  factory MachineModel.fromJson(Map<String, dynamic> json) {
    return MachineModel(
      id: json['id'] as int,
      code: json['code'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      serialNumber: json['serialNumber'] as String?,
      acquisitionDate: json['acquisitionDate'] != null
          ? DateTime.parse(json['acquisitionDate'] as String)
          : null,
      decommissionDate: json['decommissionDate'] != null
          ? DateTime.parse(json['decommissionDate'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'description': description,
      'brand': brand,
      'model': model,
      'serialNumber': serialNumber,
      'acquisitionDate': acquisitionDate?.toIso8601String(),
      'decommissionDate': decommissionDate?.toIso8601String(),
    };
  }
}
