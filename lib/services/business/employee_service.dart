import 'package:cofigril_app/models/business/employee_model.dart';
import 'package:cofigril_app/services/base_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';

class EmployeeService {
  EmployeeService();

  final BaseService _baseService = BaseService();

  Future<List<EmployeeModel>> getAll(String? name) {
    return _baseService.get<List<EmployeeModel>>(
      endpoint: 'employee',
      queryParams: {'name': name},
      fromJson: (json) {
        return (json as List)
            .map((e) => EmployeeModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<List<CofiDropdownItem>> getList(bool? isUser) {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'employee/list',
      queryParams: {'isUser': isUser},
      fromJson: (json) {
        return CofiDropdownItem.fromJsonList(
          json as List,
          idKey: 'id',
          labelKey: 'name',
        );
      },
    );
  }

  Future<List<CofiDropdownItem>> getByPersonList() {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'employee/by-person/list',
      fromJson: (json) {
        return CofiDropdownItem.fromJsonList(
          json as List,
          idKey: 'id',
          labelKey: 'name',
        );
      },
    );
  }

  Future<List<String>> getPositions() {
    return _baseService.get<List<String>>(
      endpoint: 'employee/positions',
      fromJson: (json) => (json as List).map((e) => e.toString()).toList(),
    );
  }

  Future<List<String>> getDepartments() {
    return _baseService.get<List<String>>(
      endpoint: 'employee/departments',
      fromJson: (json) => (json as List).map((e) => e.toString()).toList(),
    );
  }

  Future<EmployeeModel> create({
    required String position,
    required String hireDate,
    required String departament,
    required Map<String, dynamic> person,
  }) {
    return _baseService.post<EmployeeModel>(
      endpoint: 'employee',
      data: {
        'position': position,
        'hireDate': hireDate,
        'departament': departament,
        'person': person,
      },
      fromJson: (json) => EmployeeModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<bool> update({
    required int id,
    required String position,
    required DateTime hireDate,
    required String departament,
    required Map<String, dynamic> person,
  }) {
    return _baseService.put<bool>(
      endpoint: 'employee/$id',
      data: {
        'position': position,
        'hireDate': hireDate.toIso8601String(),
        'departament': departament,
        'person': person,
      },
      fromJson: (_) => true,
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'employee/$id',
      fromJson: (_) => true,
    );
  }
}
