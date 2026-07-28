class UnitMeasureModel {
  final int id;
  final String name;
  final String abbreviation;

  UnitMeasureModel({
    required this.id,
    required this.name,
    required this.abbreviation,
  });

  factory UnitMeasureModel.fromJson(Map<String, dynamic> json) {
    return UnitMeasureModel(
      id: json['id'] as int,
      name: json['name'] as String,
      abbreviation: json['abbreviation'] as String,
    );
  }
}