import 'package:cofigril_app/models/inventory/machine_model.dart';
import 'package:cofigril_app/services/base_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';

class MachineService {
  MachineService();

  final BaseService _baseService = BaseService();

  // Obtener todas las máquinas con búsqueda opcional
  Future<List<MachineModel>> getAll({String? search}) {
    return _baseService.get<List<MachineModel>>(
      endpoint: 'machine',
      queryParams: {'search': search},
      fromJson: (json) {
        return (json as List)
            .map((e) => MachineModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<List<CofiDropdownItem>> getList() {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'machine/list',
      fromJson: (json) => CofiDropdownItem.fromJsonList(
        json as List,
        idKey: 'id',
        labelKey: 'name',
      ),
    );
  }

  // Obtener una máquina por ID
  Future<MachineModel> getById(int id) {
    return _baseService.get<MachineModel>(
      endpoint: 'machine/$id',
      fromJson: (json) {
        return MachineModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  // Obtener todos los modelos disponibles
  Future<List<String>> getModels() {
    return _baseService.get<List<String>>(
      endpoint: 'machine/models',
      fromJson: (json) {
        return (json as List).map((e) => e.toString()).toList();
      },
    );
  }

  // Obtener todas las marcas disponibles
  Future<List<String>> getBrands() {
    return _baseService.get<List<String>>(
      endpoint: 'machine/brands',
      fromJson: (json) {
        return (json as List).map((e) => e.toString()).toList();
      },
    );
  }

  // Crear una nueva máquina
  Future<MachineModel> create({
    required String code,
    required String name,
    required String description,
    String? brand,
    String? model,
    String? serialNumber,
    DateTime? acquisitionDate,
    DateTime? decommissionDate,
  }) {
    return _baseService.post<MachineModel>(
      endpoint: 'machine',
      data: {
        'code': code,
        'name': name,
        'description': description,
        'brand': brand,
        'model': model,
        'serialNumber': serialNumber,
        'acquisitionDate': acquisitionDate?.toUtc().toIso8601String(),
        'decommissionDate': decommissionDate?.toUtc().toIso8601String(),
      },
      fromJson: (json) {
        return MachineModel.fromJson(json);
      },
    );
  }

  // Actualizar una máquina existente
  Future<bool> update({
    required int id,
    required String code,
    required String name,
    required String description,
    String? brand,
    String? model,
    String? serialNumber,
    DateTime? acquisitionDate,
    DateTime? decommissionDate,
  }) {
    return _baseService.put<bool>(
      endpoint: 'machine/$id',
      data: {
        'code': code,
        'name': name,
        'description': description,
        'brand': brand,
        'model': model,
        'serialNumber': serialNumber,
        'acquisitionDate': acquisitionDate?.toUtc().toIso8601String(),
        'decommissionDate': decommissionDate?.toUtc().toIso8601String(),
      },
      fromJson: (_) => true,
    );
  }

  // Eliminar una máquina
  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'machine/$id',
      fromJson: (_) => true,
    );
  }
}
