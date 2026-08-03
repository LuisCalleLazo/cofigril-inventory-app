import 'package:cofigril_app/models/security/permission_group_model.dart';
import 'package:cofigril_app/models/security/rol_model.dart';
import 'package:cofigril_app/services/base_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';

class RolPermissionService {
  RolPermissionService();
  final BaseService _baseService = BaseService();

  Future<List<PermissionGroupModel>> getPermissions() {
    return _baseService.get<List<PermissionGroupModel>>(
      endpoint: 'rol-permission/permissions',
      fromJson: (json) {
        return (json as List)
            .map(
              (e) => PermissionGroupModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      },
    );
  }

  Future<List<RolModel>> getRoles() {
    return _baseService.get<List<RolModel>>(
      endpoint: 'rol-permission',
      fromJson: (json) {
        return (json as List)
            .map((e) => RolModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<RolModel> createRol({
    required String name,
    String? description,
    required List<String> permissions,
  }) {
    return _baseService.post<RolModel>(
      endpoint: 'rol-permission',
      data: {
        'name': name,
        'description': description,
        'permissions': permissions,
      },
      fromJson: (json) => RolModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<bool> updateRol({
    required int id,
    required String name,
    String? description,
  }) {
    return _baseService.put<bool>(
      endpoint: 'rol-permission/$id',
      data: {'name': name, 'description': description},
      fromJson: (_) => true,
    );
  }

  Future<bool> addPermission({required int rolId, required String permission}) {
    return _baseService.post<bool>(
      endpoint: 'rol-permission/add',
      data: {'rolId': rolId, 'permission': permission},
      fromJson: (_) => true,
    );
  }

  // OJO: DELETE con body — confirma que BaseService.delete soporte `data`.
  Future<bool> removePermission({
    required int rolId,
    required String permission,
  }) {
    return _baseService.delete<bool>(
      endpoint: 'rol-permission/remove',
      data: {'rolId': rolId, 'permission': permission},
      fromJson: (_) => true,
    );
  }

  Future<void> deleteRol(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'rol-permission/$id',
      fromJson: (_) => true,
    );
  }
  
  Future<List<CofiDropdownItem>> getList() {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'rol-permission/rol-list',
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
