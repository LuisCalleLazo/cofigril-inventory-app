class MovementWithDebtModel {
  final int id;
  final String name;
  final double debt;

  MovementWithDebtModel({
    required this.id,
    required this.name,
    required this.debt,
  });

  factory MovementWithDebtModel.fromJson(Map<String, dynamic> json) {
    return MovementWithDebtModel(
      id: json['id'] as int,
      name: json['name'] as String,
      debt: (json['debt'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'debt': debt};
  }
}
