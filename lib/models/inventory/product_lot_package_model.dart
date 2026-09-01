class ProductLotPackageModel {
  final int id;
  final String lotNumber;
  final double quantity;
  final double stockQuantity;
  final String unitMeasure;
  final List<ProductPackageLotModel> packages;

  ProductLotPackageModel({
    required this.id,
    required this.lotNumber,
    required this.quantity,
    required this.stockQuantity,
    required this.unitMeasure,
    required this.packages,
  });

  factory ProductLotPackageModel.fromJson(Map<String, dynamic> json) {
    return ProductLotPackageModel(
      id: json['id'] as int,
      lotNumber: json['lotNumber'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      stockQuantity: (json['stockQuantity'] as num).toDouble(),
      unitMeasure: json['unitMeasure'] as String,
      packages: (json['packages'] as List<dynamic>)
          .map(
            (package) => ProductPackageLotModel.fromJson(
              package as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}

class ProductPackageLotModel {
  final int id;
  final String packageNumber;
  final double quantity;
  final double stockQuantity;

  ProductPackageLotModel({
    required this.id,
    required this.packageNumber,
    required this.quantity,
    required this.stockQuantity,
  });

  factory ProductPackageLotModel.fromJson(Map<String, dynamic> json) {
    return ProductPackageLotModel(
      id: json['id'] as int,
      packageNumber: json['packageNumber'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      stockQuantity: (json['stockQuantity'] as num).toDouble(),
    );
  }
}
