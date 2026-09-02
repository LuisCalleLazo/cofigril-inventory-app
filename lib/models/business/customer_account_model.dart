import 'package:cofigril_app/models/business/account_status.dart';

class CustomerAccountModel {
  final int id;
  final double currentBalance;
  final double creditLimit;
  final DateTime lastMovementDate;
  final AccountStatus status;
  final String customerName;

  CustomerAccountModel({
    required this.id,
    required this.currentBalance,
    required this.creditLimit,
    required this.lastMovementDate,
    required this.status,
    required this.customerName,
  });

  factory CustomerAccountModel.fromJson(Map<String, dynamic> json) {
    return CustomerAccountModel(
      id: json['id'] as int,
      currentBalance: (json['currentBalance'] ?? 0).toDouble(),
      creditLimit: (json['creditLimit'] ?? 0).toDouble(),
      lastMovementDate: DateTime.parse(json['lastMovementDate'] as String),
      status: AccountStatus.fromValue(json['status'] as int),
      customerName: json['customerName'] ?? '',
    );
  }
}
