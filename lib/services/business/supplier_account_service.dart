import 'package:cofigril_app/models/business/supplier_account_model.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/models/inventory/movement_with_debt.dart';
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

  Future<List<TransactionModel>> getTransactions(
    int supplierAccountId, {
    String? search,
    int? type,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _baseService.get<List<TransactionModel>>(
      endpoint: 'supplier-account/transactions/$supplierAccountId',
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
}
