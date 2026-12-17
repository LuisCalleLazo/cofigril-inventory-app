import 'package:cofigril_app/models/enums/payment_method_enum.dart';

/// Documento de pago con el detalle de cuánto se pagó a cada movimiento.
class PaymentDocumentDetailModel {
  final int id;
  final int number;
  final int customerAccountId;
  final DateTime documentDate;
  final PaymentMethodEnum paymentMethod;
  final String? paymentRef;
  final int typeTransaction;
  final int employeeId;
  final double total;
  final String? observation;
  final String currency;
  final double exchangeRate;
  final List<PaymentDocumentItemModel> items;

  PaymentDocumentDetailModel({
    required this.id,
    required this.number,
    required this.customerAccountId,
    required this.documentDate,
    required this.paymentMethod,
    this.paymentRef,
    required this.typeTransaction,
    required this.employeeId,
    required this.total,
    this.observation,
    required this.currency,
    required this.exchangeRate,
    required this.items,
  });

  factory PaymentDocumentDetailModel.fromJson(Map<String, dynamic> json) {
    return PaymentDocumentDetailModel(
      id: json['id'] as int,
      number: json['number'] as int,
      customerAccountId: json['customerAccountId'] as int? ?? 0,
      documentDate: DateTime.parse(json['documentDate'] as String).toLocal(),
      paymentMethod: PaymentMethodEnum.fromValue(json['paymentMethod'] as int),
      paymentRef: json['paymentRef'] as String?,
      typeTransaction: json['typeTransaction'] as int,
      employeeId: json['employeeId'] as int,
      total: (json['total'] as num? ?? 0).toDouble(),
      observation: json['observation'] as String?,
      currency: json['currency'] as String? ?? 'BOB',
      exchangeRate: (json['exchangeRate'] as num? ?? 0).toDouble(),
      items: ((json['items'] as List?) ?? [])
          .map(
            (e) => PaymentDocumentItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

/// Monto del documento aplicado a un movimiento.
class PaymentDocumentItemModel {
  final int id;
  final int movementId;
  final String movement;
  final double amount;

  PaymentDocumentItemModel({
    required this.id,
    required this.movementId,
    required this.movement,
    required this.amount,
  });

  factory PaymentDocumentItemModel.fromJson(Map<String, dynamic> json) {
    return PaymentDocumentItemModel(
      id: json['id'] as int,
      movementId: json['movementId'] as int,
      movement: json['movement'] as String? ?? '',
      amount: (json['amount'] as num? ?? 0).toDouble(),
    );
  }
}
