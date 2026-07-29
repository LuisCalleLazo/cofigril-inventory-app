class Warehouse {
  final int id;
  final String name;
  final String description;
  final int SubsidiaryModelId;

  Warehouse({
    required this.id,
    required this.name,
    required this.description,
    required this.SubsidiaryModelId,
  });

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    return Warehouse(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      SubsidiaryModelId: json['SubsidiaryModelId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'SubsidiaryModelId': SubsidiaryModelId,
    };
  }

  Warehouse copyWith({
    int? id,
    String? name,
    String? description,
    int? SubsidiaryModelId,
  }) {
    return Warehouse(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      SubsidiaryModelId: SubsidiaryModelId ?? this.SubsidiaryModelId,
    );
  }
}