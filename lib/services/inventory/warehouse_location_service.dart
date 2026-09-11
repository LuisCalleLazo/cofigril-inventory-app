import 'package:cofigril_app/models/inventory/warehouse_location_model.dart';
import 'package:cofigril_app/models/inventory/warehouse_locations_list_model.dart';
import 'package:cofigril_app/services/base_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';

class WarehouseLocationService {
  WarehouseLocationService();

  final BaseService _baseService = BaseService();

  /// Obtiene todas las ubicaciones de un almacén específico
  Future<List<WarehouseLocation>> getByWarehouseId(int warehouseId) {
    return _baseService.get<List<WarehouseLocation>>(
      endpoint: 'warehouse/$warehouseId/locations',
      fromJson: (json) {
        return (json as List)
            .map((e) => WarehouseLocation.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  /// Obtiene todas las ubicaciones (todos los almacenes)
  Future<List<WarehouseLocation>> getAll() {
    return _baseService.get<List<WarehouseLocation>>(
      endpoint: 'warehouse/locations',
      fromJson: (json) {
        return (json as List)
            .map((e) => WarehouseLocation.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<WarehouseLocation> create({
    required String code,
    required String name,
    required int warehouseId,
  }) {
    return _baseService.post<WarehouseLocation>(
      endpoint: 'warehouse/locations',
      data: {
        'code': code,
        'name': name,
        'order': 0,
        'warehouseId': warehouseId,
      },
      fromJson: (json) =>
          WarehouseLocation.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<bool> update({
    required int id,
    required String code,
    required String name,
  }) {
    return _baseService.put<bool>(
      endpoint: 'warehouse/locations/$id',
      data: {'code': code, 'name': name, 'order': 0},
      fromJson: (_) => true,
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'warehouse/locations/$id',
      fromJson: (_) => true,
    );
  }

  Future<List<CofiDropdownItem>> getList() {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'warehouse/locations/list',
      fromJson: (json) {
        return CofiDropdownItem.fromJsonList(
          json as List,
          idKey: 'id',
          labelKey: 'name',
        );
      },
    );
  }

  Future<List<WarehouseLocationsListModel>> getListVoucherType(
    int? voucherTypeId,
  ) {
    return _baseService.get<List<WarehouseLocationsListModel>>(
      endpoint: 'warehouse/locations/list/v2/$voucherTypeId',
      fromJson: (json) {
        return (json as List)
            .map(
              (e) => WarehouseLocationsListModel.fromJson(
                e as Map<String, dynamic>,
              ),
            )
            .toList();
      },
    );
  }
}
