import 'package:cofigril_app/models/business/account_status.dart';

class SupplierAccountModel {
  final int id;
  final double currentBalance;
  final AccountStatus status;
  final int supplierId;

  SupplierAccountModel({
    required this.id,
    required this.currentBalance,
    required this.status,
    required this.supplierId,
  });

  factory SupplierAccountModel.fromJson(Map<String, dynamic> json) {
    return SupplierAccountModel(
      id: json['id'] as int,
      currentBalance: (json['currentBalance'] ?? 0).toDouble(),
      status: AccountStatus.fromValue(json['status'] as int),
      supplierId: json['supplierId'] as int,
    );
  }
}
