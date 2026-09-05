class LotPackageModel {
  final int? lotCorrelative;
  final int lotId;
  final String lotNumber;
  final int? packageCorrelative;
  final int packageId;
  final String packageNumber;
  final double stock;

  LotPackageModel({
    required this.lotId,
    required this.lotNumber,
    required this.packageId,
    required this.packageNumber,
    required this.stock,
    this.lotCorrelative,
    this.packageCorrelative,
  });

  factory LotPackageModel.fromJson(Map<String, dynamic> json) {
    return LotPackageModel(
      lotId: json['lotId'] as int,
      lotNumber: json['lotNumber'] as String,
      packageId: json['packageId'] as int,
      packageNumber: json['packageNumber'] as String,
      stock: (json['stock'] as num).toDouble(),
      lotCorrelative:
          (json['lotCorrelative'] ?? json['correlative'] ?? json['lotCorrelativeId'])
              as int?,
      packageCorrelative:
          (json['packageCorrelative'] ?? json['correlative'] ?? json['packageCorrelativeId'])
              as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lotId': lotId,
      'lotNumber': lotNumber,
      'packageId': packageId,
      'packageNumber': packageNumber,
      'stock': stock,
      'lotCorrelative': lotCorrelative,
      'packageCorrelative': packageCorrelative,
    };
  }
}
