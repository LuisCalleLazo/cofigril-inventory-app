// lib/models/inventory/movement_by_id_model.dart
class MovementByIdModel {
  final int id;
  final int number;
  final int warehouseLocationId;
  final String? paymentMethod;
  final String? refMovement;
  final int creditDays;
  final String? folder;
  final int voucherTypeId;
  final String voucherCategory; // VoucherCategoryEnum serializado como string
  final double exchangeRate;
  final String reason;
  final String? reasonUpdate;
  final String documentDate;
  final String voucherType;
  final String employee;
  final int employeeId;
  final int? personId;
  final MovementGenerateProductInfoModel? movementProduct;
  final List<MovementDetailByIdModel> details;

  const MovementByIdModel({
    required this.id,
    required this.number,
    required this.warehouseLocationId,
    this.paymentMethod,
    this.refMovement,
    required this.creditDays,
    this.folder,
    required this.voucherTypeId,
    required this.voucherCategory,
    required this.exchangeRate,
    required this.reason,
    this.reasonUpdate,
    required this.documentDate,
    required this.voucherType,
    required this.employee,
    required this.employeeId,
    this.movementProduct,
    required this.details,
    this.personId,
  });

  factory MovementByIdModel.fromJson(Map<String, dynamic> json) {
    return MovementByIdModel(
      id: json['id'] as int,
      number: json['number'] as int,
      warehouseLocationId: json['warehouseLocationId'] as int,
      paymentMethod: json['paymentMethod'] as String?,
      refMovement: json['refMovement'] as String?,
      creditDays: (json['creditDays'] as num?)?.toInt() ?? 0,
      folder: json['folder'] as String?,
      voucherTypeId: json['voucherTypeId'] as int,
      voucherCategory: json['voucherCategory']?.toString() ?? '',
      exchangeRate: (json['exchangeRate'] as num).toDouble(),
      reason: json['reason'] as String? ?? 'SIN OBSERVACIONES',
      reasonUpdate: json['reasonUpdate'] as String?,
      documentDate: json['documentDate'] as String,
      voucherType: json['voucherType'] as String? ?? '',
      employee: json['employee'] as String? ?? '',
      employeeId: (json['employeeId'] as num?)?.toInt() ?? 0,
      movementProduct: json['movementProduct'] == null
          ? null
          : MovementGenerateProductInfoModel.fromJson(
              json['movementProduct'] as Map<String, dynamic>,
            ),
      details: (json['details'] as List? ?? [])
          .map(
            (e) => MovementDetailByIdModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      personId: json['personId'] as int?,
    );
  }
}

/// Espejo de `MovementDetailDto` (backend).
class MovementDetailByIdModel {
  final int id;
  final int productId;
  final String? description;
  final List<MovementDetailUnitMeasureInfoModel>? unitMeasures;
  final double quantity;
  final double amount;
  final int unitMeasureId;
  final int? productLotId;
  final int? productPackageId;
  final String lotNumber;
  final int? machineId;
  final String? machine;
  final String? quality;
  final String? typeProcess;
  final String packageNumber;
  final double? quantityGross;

  const MovementDetailByIdModel({
    required this.id,
    required this.productId,
    this.description,
    this.unitMeasures,
    required this.quantity,
    required this.amount,
    required this.unitMeasureId,
    this.productLotId,
    this.productPackageId,
    required this.lotNumber,
    this.machineId,
    this.machine,
    this.quality,
    this.typeProcess,
    required this.packageNumber,
    this.quantityGross,
  });

  factory MovementDetailByIdModel.fromJson(Map<String, dynamic> json) {
    return MovementDetailByIdModel(
      id: json['id'] as int,
      productId: json['productId'] as int,
      description: json['description'] as String?,
      unitMeasures: json['unitMeasures'] == null
          ? null
          : (json['unitMeasures'] as List)
                .map(
                  (e) => MovementDetailUnitMeasureInfoModel.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList(),
      quantity: (json['quantity'] as num).toDouble(),
      amount: (json['amount'] as num).toDouble(),
      unitMeasureId: (json['unitMeasureId'] as num?)?.toInt() ?? 0,
      productLotId: (json['productLotId'] as num?)?.toInt(),
      productPackageId: (json['productPackageId'] as num?)?.toInt(),
      lotNumber: json['lotNumber'] as String? ?? '',
      machineId: (json['machineId'] as num?)?.toInt(),
      machine: json['machine'] as String?,
      quality: json['quality'] as String?,
      typeProcess: json['typeProcess'] as String?,
      packageNumber: json['packageNumber'] as String? ?? '',
      quantityGross: (json['quantityGross'] as num?)?.toDouble(),
    );
  }
}

/// Espejo de `MovementDetailUnitMeasureDto` (backend).
class MovementDetailUnitMeasureInfoModel {
  final String name;
  final String abbreviation;
  final double quantity;

  const MovementDetailUnitMeasureInfoModel({
    required this.name,
    required this.abbreviation,
    required this.quantity,
  });

  factory MovementDetailUnitMeasureInfoModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return MovementDetailUnitMeasureInfoModel(
      name: json['name'] as String? ?? '',
      abbreviation: json['abbreviation'] as String? ?? '',
      quantity: (json['quantity'] as num).toDouble(),
    );
  }
}

/// Espejo de `MovementGenerateProductDto` (backend), cuando el movimiento
/// generó un producto terminado (salida de Colores y Auxiliares).
class MovementGenerateProductInfoModel {
  final int productId;
  final String productName;
  final String lotNumber;
  final double quantity;
  final int movementId;

  const MovementGenerateProductInfoModel({
    required this.productId,
    required this.productName,
    required this.lotNumber,
    required this.quantity,
    required this.movementId,
  });

  factory MovementGenerateProductInfoModel.fromJson(Map<String, dynamic> json) {
    return MovementGenerateProductInfoModel(
      productId: json['productId'] as int,
      productName: json['productName'] as String? ?? '',
      lotNumber: json['lotNumber'] as String? ?? '',
      quantity: (json['quantity'] as num).toDouble(),
      movementId: (json['movementId'] as num?)?.toInt() ?? 0,
    );
  }
}
