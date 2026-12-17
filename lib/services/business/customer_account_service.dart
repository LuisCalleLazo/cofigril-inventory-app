import 'dart:typed_data';

import 'package:cofigril_app/models/business/customer_account_model.dart';
import 'package:cofigril_app/models/business/payment_document_detail_model.dart';
import 'package:cofigril_app/models/business/payment_document_list_model.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class CustomerAccountService {
  CustomerAccountService();

  final BaseService _baseService = BaseService();

  Future<CustomerAccountModel> getAll(int customerId) {
    return _baseService.get<CustomerAccountModel>(
      endpoint: 'customer-account/$customerId',
      fromJson: (json) {
        return CustomerAccountModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  Future<List<TransactionModel>> getTransactions(
    int customerAccountId, {
    String? search,
    int? type,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _baseService.get<List<TransactionModel>>(
      endpoint: 'customer-account/transactions/$customerAccountId',
      queryParams: {
        if (search != null && search.isNotEmpty) 'search': search,

        'type': ?type,

        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),

        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      },
      fromJson: (json) {
        return (json as List)
            .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<Uint8List> getAccountStatePdf({
    List<int>? customersId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _baseService.getPdf(
      endpoint: 'customer-account/state/pdf',
      queryParams: {
        if (customersId != null && customersId.isNotEmpty)
          'customersId': customersId,
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      },
    );
  }

  /// Reporte de pagos por movimiento de un cliente: total, pagado y saldo de cada uno.
  Future<Uint8List> getTransactionsReportPdf(
    int customerId, {
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _baseService.getPdf(
      endpoint: 'customer-account/transactions/pdf/$customerId',
      queryParams: {
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      },
    );
  }

  Map<String, dynamic> _documentPaymentBody({
    required int customerAccountId,
    required int paymentMethod,
    String? paymentRef,
    required String currency,
    required double exchangeRate,
    required int typeTransaction,
    required int employeeId,
    required DateTime documentDate,
    String? description,
    required List<Map<String, dynamic>> transactions,
  }) => {
    'customerAccountId': customerAccountId,
    'paymentMethod': paymentMethod,
    'paymentRef': paymentRef,
    'currency': currency,
    'exchangeRate': exchangeRate,
    'typeTransaction': typeTransaction,
    'employeeId': employeeId,
    'documentDate': documentDate.toUtc().toIso8601String(),
    'description': description,
    'transactions': transactions,
  };

  Future<bool> registerDocumentPayment({
    required int customerAccountId,
    required int paymentMethod,
    String? paymentRef,
    required String currency,
    required double exchangeRate,
    required int typeTransaction,
    required int employeeId,
    required DateTime documentDate,
    String? description,
    required List<Map<String, dynamic>> transactions,
  }) {
    return _baseService.post<bool>(
      endpoint: 'customer-account/payment-document',
      data: _documentPaymentBody(
        customerAccountId: customerAccountId,
        paymentMethod: paymentMethod,
        paymentRef: paymentRef,
        currency: currency,
        exchangeRate: exchangeRate,
        typeTransaction: typeTransaction,
        employeeId: employeeId,
        documentDate: documentDate,
        description: description,
        transactions: transactions,
      ),
      fromJson: (json) {
        return json as bool;
      },
    );
  }

  /// Edita un documento de pago: cabecera y monto pagado a cada movimiento.
  /// El backend recalcula la transacción y el saldo de la cuenta.
  Future<bool> updateDocumentPayment(
    int id, {
    required int customerAccountId,
    required int paymentMethod,
    String? paymentRef,
    required String currency,
    required double exchangeRate,
    required int typeTransaction,
    required int employeeId,
    required DateTime documentDate,
    String? description,
    required List<Map<String, dynamic>> transactions,
  }) {
    return _baseService.put<bool>(
      endpoint: 'customer-account/payment-document/$id',
      data: _documentPaymentBody(
        customerAccountId: customerAccountId,
        paymentMethod: paymentMethod,
        paymentRef: paymentRef,
        currency: currency,
        exchangeRate: exchangeRate,
        typeTransaction: typeTransaction,
        employeeId: employeeId,
        documentDate: documentDate,
        description: description,
        transactions: transactions,
      ),
      fromJson: (json) => json as bool,
    );
  }

  Future<PaymentDocumentDetailModel> getPaymentDocumentDetail(int id) {
    return _baseService.get<PaymentDocumentDetailModel>(
      endpoint: 'customer-account/payment-document/detail/$id',
      fromJson: (json) =>
          PaymentDocumentDetailModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<List<PaymentDocumentModel>> getPaymentDocuments(
    int customerAccountId, {
    String? search,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _baseService.get<List<PaymentDocumentModel>>(
      endpoint: 'customer-account/payment-document/$customerAccountId',
      queryParams: {
        if (search != null && search.isNotEmpty) 'search': search,

        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),

        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      },
      fromJson: (json) {
        return (json as List)
            .map(
              (e) => PaymentDocumentModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      },
    );
  }

  Future<Uint8List> getAccountBalancePdf() {
    return _baseService.getPdf(endpoint: 'customer-account/balance/pdf');
  }

  Future<Uint8List> getPaymentDocumentPdf(int id) {
    return _baseService.getPdf(
      endpoint: 'customer-account/payment-document/pdf/$id',
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'customer-account/payment-document/$id',
      fromJson: (_) => true,
    );
  }
}
