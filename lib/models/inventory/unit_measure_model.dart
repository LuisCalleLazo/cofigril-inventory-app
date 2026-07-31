class UnitMeasureModel {
  final int id;
  final String name;
  final String abbreviation;
  final int products;

  UnitMeasureModel({
    required this.id,
    required this.name,
    required this.abbreviation,
    required this.products,
  });

  factory UnitMeasureModel.fromJson(Map<String, dynamic> json) {
    return UnitMeasureModel(
      id: json['id'] as int,
      name: json['name'] as String,
      abbreviation: json['abbreviation'] as String,
      products: json['products'] as int,
    );
  }
}
