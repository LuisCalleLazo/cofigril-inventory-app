import 'package:cofigril_app/models/business/supplier_account_model.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class SupplierAccountService {
  SupplierAccountService();

  final BaseService _baseService = BaseService();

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
        'search': search,
        'type': type,
        'startDate': startDate,
        'endDate': endDate,
      },
      fromJson: (json) {
        return (json as List)
            .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }
}
