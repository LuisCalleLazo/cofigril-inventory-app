import 'dart:typed_data';

import 'package:cofigril_app/models/business/customer_account_model.dart';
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
}
