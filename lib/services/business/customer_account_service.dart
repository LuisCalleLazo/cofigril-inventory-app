import 'dart:typed_data';

import 'package:cofigril_app/models/business/customer_account_model.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/models/inventory/movement_with_debt.dart';
import 'package:cofigril_app/models/paged_result.dart';
import 'package:cofigril_app/services/base_service.dart';
import 'package:cofigril_app/services/business/payment_document_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';

class CustomerAccountService extends PaymentDocumentService {
  CustomerAccountService()
    : super(basePath: 'customer-account', accountIdKey: 'customerAccountId');

  final BaseService _baseService = BaseService();

  @override
  Future<List<MovementWithDebtModel>> getMovementsWithDebt(int holderId) =>
      MovementService().getMovementsWithDebt(holderId);

  Future<CustomerAccountModel> getAll(int customerId) {
    return _baseService.get<CustomerAccountModel>(
      endpoint: 'customer-account/$customerId',
      fromJson: (json) {
        return CustomerAccountModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  /// Transacciones de la más antigua a la más reciente. Sin [page], la API
  /// devuelve la última página.
  Future<PagedResult<TransactionModel>> getTransactions(
    int customerAccountId, {
    String? search,
    int? type,
    DateTime? startDate,
    DateTime? endDate,
    int? page,
    int pageSize = 10,
  }) {
    return _baseService.get<PagedResult<TransactionModel>>(
      endpoint: 'customer-account/transactions/$customerAccountId',
      queryParams: {
        if (search != null && search.isNotEmpty) 'search': search,

        'type': ?type,

        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),

        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
        'page': ?page,
        'pageSize': pageSize,
      },
      fromJson: (json) => PagedResult.fromJson(
        json as Map<String, dynamic>,
        TransactionModel.fromJson,
      ),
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

  Future<Uint8List> getAccountBalancePdf() {
    return _baseService.getPdf(endpoint: 'customer-account/balance/pdf');
  }

  /// Excel con el debe y haber. Sin [customersId], el de todas las cuentas.
  Future<Uint8List> getTransactionsExcel(
    List<int>? customersId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final file = await _baseService.getFile(
      endpoint: 'customer-account/transactions/excel',
      queryParams: {
        if (customersId != null && customersId.isNotEmpty)
          'customersId': customersId,
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      },
    );
    return file.bytes;
  }
}
