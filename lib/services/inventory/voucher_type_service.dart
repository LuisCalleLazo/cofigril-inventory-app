import 'package:cofigril_app/models/inventory/voucher_type_model.dart';

import '../base_service.dart';

class VoucherTypeService {
  VoucherTypeService();
  final BaseService _baseService = BaseService();

  Future<List<VoucherTypeModel>> getAll() {
    return _baseService.get<List<VoucherTypeModel>>(
      endpoint: 'voucher-type',
      fromJson: (json) {
        return (json as List)
            .map((e) => VoucherTypeModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }
}
