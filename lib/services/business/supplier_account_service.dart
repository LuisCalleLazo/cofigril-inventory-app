import 'package:cofigril_app/models/business/supplier_account_model.dart';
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
}
