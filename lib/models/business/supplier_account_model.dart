import 'package:cofigril_app/models/business/account_status.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';

class SupplierAccountModel {
  final int id;
  final double currentBalance;
  final AccountStatus status;
  final int supplierId;
  final List<TransactionModel> transactions;

  SupplierAccountModel({
    required this.id,
    required this.currentBalance,
    required this.status,
    required this.supplierId,
    required this.transactions,
  });

  factory SupplierAccountModel.fromJson(Map<String, dynamic> json) {
    return SupplierAccountModel(
      id: json['id'] as int,
      currentBalance: (json['currentBalance'] ?? 0).toDouble(),
      status: AccountStatus.fromValue(json['status'] as int),
      supplierId: json['supplierId'] as int,
      transactions: (json['transactions'] as List<dynamic>? ?? [])
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
