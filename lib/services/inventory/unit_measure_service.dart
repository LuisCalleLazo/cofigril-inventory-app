import 'package:cofigril_app/services/base_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';

class UnitMeasureService {
  UnitMeasureService();

  final BaseService _baseService = BaseService();

  Future<List<CofiDropdownItem>> getList() {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'product/unit-measure/list',
      fromJson: (json) {
        return CofiDropdownItem.fromJsonList(
          json as List,
          idKey: 'id',
          labelKey: 'name',
        );
      },
    );
  }
}
