import 'package:cofigril_app/models/inventory/category_model.dart';
import 'package:cofigril_app/models/inventory/unit_measure_model.dart';

class ProductModel {
  final int id;
  final String code;
  final String name;
  final String description;
  final String color;
  final CategoryListModel category;
  final UnitMeasureModel unitMeasure;

  ProductModel({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.color,
    required this.category,
    required this.unitMeasure,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      code: json['code'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      color: json['color'] as String,
      category: CategoryListModel.fromJson(
        json['category'] as Map<String, dynamic>,
      ),
      unitMeasure: UnitMeasureModel.fromJson(
        json['unitMeasure'] as Map<String, dynamic>,
      ),
    );
  }
}
