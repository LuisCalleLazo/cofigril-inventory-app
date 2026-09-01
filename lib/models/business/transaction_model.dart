import 'package:cofigril_app/models/business/transaction.dart';

class TransactionModel {
  final int id;
  final DateTime transactionDate;
  final TransactionEnum transactionType;
  final String? description;

  final double debitAmount;
  final double assetAmount;
  final double balanceAfter;

  final int? documentId;
  final int? movementId;

  TransactionModel({
    required this.id,
    required this.transactionDate,
    required this.transactionType,
    this.description,
    required this.debitAmount,
    required this.assetAmount,
    required this.balanceAfter,
    this.documentId,
    this.movementId,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as int,
      transactionDate: DateTime.parse(json['transactionDate'] as String),
      transactionType: TransactionEnum.fromValue(
        json['transactionType'] as int,
      ),
      description: json['description'] as String?,
      debitAmount: (json['debitAmount'] ?? 0).toDouble(),
      assetAmount: (json['assetAmount'] ?? 0).toDouble(),
      balanceAfter: (json['balanceAfter'] ?? 0).toDouble(),
      documentId: json['documentId'] as int?,
      movementId: json['movementId'] as int?,
    );
  }
}
