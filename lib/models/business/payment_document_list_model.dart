import 'package:cofigril_app/models/enums/payment_method_enum.dart';

class PaymentDocumentModel {
  final int id;
  final int number;
  final DateTime documentDate;
  final PaymentMethodEnum paymentMethod;
  final double total;
  final String? observation;
  final String currency;
  final double exchangeRate;

  PaymentDocumentModel({
    required this.id,
    required this.number,
    required this.documentDate,
    required this.paymentMethod,
    required this.total,
    this.observation,
    required this.currency,
    required this.exchangeRate,
  });

  factory PaymentDocumentModel.fromJson(Map<String, dynamic> json) {
    return PaymentDocumentModel(
      id: json['id'] as int,
      number: json['number'] as int,
      documentDate: DateTime.parse(json['documentDate'] as String),
      paymentMethod: PaymentMethodEnum.fromValue(json['paymentMethod'] as int),
      total: (json['total'] ?? 0).toDouble(),
      observation: json['observation'] as String?,
      currency: json['currency'] as String? ?? 'BOL',
      exchangeRate: (json['exchangeRate'] ?? 0).toDouble(),
    );
  }
}
