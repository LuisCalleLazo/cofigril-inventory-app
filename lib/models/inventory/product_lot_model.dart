class ProductLotModel {
  final int id;
  final String lotNumber;
  final DateTime? manufacturingDate;
  final DateTime? expirationDate;
  final double quantity;

  ProductLotModel({
    required this.id,
    required this.lotNumber,
    this.manufacturingDate,
    this.expirationDate,
    required this.quantity,
  });

  factory ProductLotModel.fromJson(Map<String, dynamic> json) {
    return ProductLotModel(
      id: json['id'] as int,
      lotNumber: json['lotNumber'] as String,
      manufacturingDate: json['manufacturingDate'] != null
          ? DateTime.tryParse(json['manufacturingDate'] as String)
          : null,
      expirationDate: json['expirationDate'] != null
          ? DateTime.tryParse(json['expirationDate'] as String)
          : null,
      quantity: (json['quantity'] as num).toDouble(),
    );
  }
}

class ProductPackageModel {
  final int id;
  final String packageNumber;

  ProductPackageModel({required this.id, required this.packageNumber});

  factory ProductPackageModel.fromJson(Map<String, dynamic> json) {
    return ProductPackageModel(
      id: json['id'] as int,
      packageNumber: json['packageNumber'] as String,
    );
  }
}
