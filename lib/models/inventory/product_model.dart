import 'package:cofigril_app/models/inventory/unit_measure_model.dart';

class ProductModel {
  final int id;
  final String code;
  final String name;
  final String description;
  final String color;
  final String? feature;
  final UnitMeasureModel unitMeasure;
  final double stock;

  ProductModel({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.color,
    required this.unitMeasure,
    required this.stock,
    this.feature,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      code: json['code'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      feature: json['feature'] as String?,
      color: json['color'] as String,
      unitMeasure: UnitMeasureModel.fromJson(
        json['unitMeasure'] as Map<String, dynamic>,
      ),
      stock: (json['stock'] as num).toDouble(),
    );
  }
}
