class ProductUnitModel {
  final int id;
  final int productId;
  final int unitMeasureId;
  final String unitMeasureName;
  final String unitMeasureAbbreviation;
  final double factorToBase;

  ProductUnitModel({
    required this.id,
    required this.productId,
    required this.unitMeasureId,
    required this.unitMeasureName,
    required this.unitMeasureAbbreviation,
    required this.factorToBase,
  });

  factory ProductUnitModel.fromJson(Map<String, dynamic> json) {
    return ProductUnitModel(
      id: json['id'] as int,
      productId: json['productId'] as int,
      unitMeasureId: json['unitMeasureId'] as int,
      unitMeasureName: json['unitMeasureName'] as String,
      unitMeasureAbbreviation: json['unitMeasureAbbreviation'] as String,
      factorToBase: (json['factorToBase'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'unitMeasureId': unitMeasureId,
      'unitMeasureName': unitMeasureName,
      'unitMeasureAbbreviation': unitMeasureAbbreviation,
      'factorToBase': factorToBase,
    };
  }

  ProductUnitModel copyWith({
    int? id,
    int? productId,
    int? unitMeasureId,
    String? unitMeasureName,
    String? unitMeasureAbbreviation,
    double? factorToBase,
  }) {
    return ProductUnitModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      unitMeasureId: unitMeasureId ?? this.unitMeasureId,
      unitMeasureName: unitMeasureName ?? this.unitMeasureName,
      unitMeasureAbbreviation:
          unitMeasureAbbreviation ?? this.unitMeasureAbbreviation,
      factorToBase: factorToBase ?? this.factorToBase,
    );
  }
}
