class LotPackageModel {
  final int lotId;
  final String lotNumber;
  final int packageId;
  final String packageNumber;
  final double stock;

  LotPackageModel({
    required this.lotId,
    required this.lotNumber,
    required this.packageId,
    required this.packageNumber,
    required this.stock,
  });

  factory LotPackageModel.fromJson(Map<String, dynamic> json) {
    return LotPackageModel(
      lotId: json['lotId'] as int,
      lotNumber: json['lotNumber'] as String,
      packageId: json['packageId'] as int,
      packageNumber: json['packageNumber'] as String,
      stock: (json['stock'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lotId': lotId,
      'lotNumber': lotNumber,
      'packageId': packageId,
      'packageNumber': packageNumber,
      'stock': stock,
    };
  }
}
