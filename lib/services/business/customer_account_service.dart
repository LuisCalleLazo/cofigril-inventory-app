import 'package:cofigril_app/models/business/customer_account_model.dart';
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
}
