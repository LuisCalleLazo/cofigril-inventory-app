import 'package:cofigril_app/models/inventory/unit_measure_model.dart';
import 'package:cofigril_app/utils/inventory_category.dart';

class ProductModel {
  final int id;
  final String code;
  final String name;
  final String? description;
  final String? color;
  final String? feature;
  final UnitMeasureModel unitMeasure;
  final ProductCategoryEnum category;
  final double stock;

  /// Stock mínimo para notificar (null = sin alerta).
  final double? stockAlert;

  ProductModel({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.color,
    required this.unitMeasure,
    required this.stock,
    required this.category,
    this.feature,
    this.stockAlert,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      code: json['code'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      color: json['color'] as String?,
      feature: json['feature'] as String?,
      category: ProductCategoryEnum.values[json['category'] as int],
      unitMeasure: UnitMeasureModel.fromJson(
        json['unitMeasure'] as Map<String, dynamic>,
      ),
      stock: (json['stock'] as num).toDouble(),
      stockAlert: (json['stockAlert'] as num?)?.toDouble(),
    );
  }
}
