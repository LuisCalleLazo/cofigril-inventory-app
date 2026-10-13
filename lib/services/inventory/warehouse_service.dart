import 'package:cofigril_app/models/inventory/warehouse_model.dart';
import 'package:cofigril_app/services/base_service.dart';

import '../../widgets/input/cofi_dropdown_base.dart';

class WarehouseService {
  WarehouseService();

  final BaseService _baseService = BaseService();

  Future<List<WarehouseModel>> getAll() {
    return _baseService.get<List<WarehouseModel>>(
      endpoint: 'warehouse',
      fromJson: (json) {
        return (json as List)
            .map((e) => WarehouseModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<WarehouseModel> getById(int id) {
    return _baseService.get<WarehouseModel>(
      endpoint: 'warehouse/$id',
      fromJson: (json) => WarehouseModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<WarehouseModel> create({
    required String name,
    required String description,
    required int subsidiaryId,
  }) {
    return _baseService.post<WarehouseModel>(
      endpoint: 'warehouse',
      data: {
        'name': name,
        'description': description,
        'subsidiaryId': subsidiaryId,
      },
      fromJson: (json) => WarehouseModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<bool> update({
    required int id,
    required String name,
    required String description,
    required int subsidiaryId,
  }) {
    return _baseService.put<bool>(
      endpoint: 'warehouse/$id',
      data: {
        'name': name,
        'description': description,
        'subsidiaryId': subsidiaryId,
      },
      fromJson: (_) => true,
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'warehouse/$id',
      fromJson: (_) => true,
    );
  }

  Future<List<CofiDropdownItem>> getList() {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'warehouse/list',
      fromJson: (json) => CofiDropdownItem.fromJsonList(
        json as List,
        idKey: 'id',
        labelKey: 'name',
      ),
    );
  }
}
