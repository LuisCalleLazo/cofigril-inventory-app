class Warehouse {
  final int id;
  final String name;
  final String description;
  final int subsidiaryId;

  Warehouse({
    required this.id,
    required this.name,
    required this.description,
    required this.subsidiaryId,
  });

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    return Warehouse(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      subsidiaryId: json['subsidiaryId'] ?? 0,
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

  Warehouse copyWith({
    int? id,
    String? name,
    String? description,
    int? subsidiaryId,
  }) {
    return Warehouse(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      subsidiaryId: subsidiaryId ?? this.subsidiaryId,
    );
  }
}