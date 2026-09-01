import 'package:cofigril_app/models/business/account_status.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';

class CustomerAccountModel {
  final int id;
  final double currentBalance;
  final double creditLimit;
  final DateTime lastMovementDate;
  final AccountStatus status;
  final String customerName;
  final List<TransactionModel> transactions;

  CustomerAccountModel({
    required this.id,
    required this.currentBalance,
    required this.creditLimit,
    required this.lastMovementDate,
    required this.status,
    required this.customerName,
    required this.transactions,
  });

  factory CustomerAccountModel.fromJson(Map<String, dynamic> json) {
    return CustomerAccountModel(
      id: json['id'] as int,
      currentBalance: (json['currentBalance'] ?? 0).toDouble(),
      creditLimit: (json['creditLimit'] ?? 0).toDouble(),
      lastMovementDate: DateTime.parse(json['lastMovementDate'] as String),
      status: AccountStatus.fromValue(json['status'] as int),
      customerName: json['customerName'] ?? '',
      transactions: (json['transactions'] as List<dynamic>? ?? [])
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
