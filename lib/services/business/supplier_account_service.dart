import 'dart:typed_data';

import 'package:cofigril_app/models/business/supplier_account_model.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/models/inventory/movement_with_debt.dart';
import 'package:cofigril_app/models/paged_result.dart';
import 'package:cofigril_app/services/base_service.dart';
import 'package:cofigril_app/services/business/payment_document_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';

class SupplierAccountService extends PaymentDocumentService {
  SupplierAccountService()
    : super(basePath: 'supplier-account', accountIdKey: 'supplierAccountId');

  final BaseService _baseService = BaseService();

  @override
  Future<List<MovementWithDebtModel>> getMovementsWithDebt(int holderId) =>
      MovementService().getSupplierMovementsWithDebt(holderId);

  Future<SupplierAccountModel> getAll(int supplierId) {
    return _baseService.get<SupplierAccountModel>(
      endpoint: 'supplier-account/$supplierId',
      fromJson: (json) {
        return SupplierAccountModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  /// Transacciones de la más antigua a la más reciente. Sin [page], la API
  /// devuelve la última página.
  Future<PagedResult<TransactionModel>> getTransactions(
    int supplierAccountId, {
    String? search,
    int? type,
    DateTime? startDate,
    DateTime? endDate,
    int? page,
    int pageSize = 10,
  }) {
    return _baseService.get<PagedResult<TransactionModel>>(
      endpoint: 'supplier-account/transactions/$supplierAccountId',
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

  /// Excel con el debe y haber. Sin [suppliersId], el de todas las cuentas.
  Future<Uint8List> getTransactionsExcel(
    List<int>? suppliersId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final file = await _baseService.getFile(
      endpoint: 'supplier-account/transactions/excel',
      queryParams: {
        if (suppliersId != null && suppliersId.isNotEmpty)
          'suppliersId': suppliersId,
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      },
    );
    return file.bytes;
  }
}
