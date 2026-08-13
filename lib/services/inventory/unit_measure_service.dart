import 'package:cofigril_app/models/inventory/unit_measure_model.dart';
import 'package:cofigril_app/services/base_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';

class UnitMeasureService {
  UnitMeasureService();

  final BaseService _baseService = BaseService();

  Future<List<UnitMeasureModel>> getAll() {
    return _baseService.get<List<UnitMeasureModel>>(
      endpoint: 'product/unit-measures',
      fromJson: (json) {
        return (json as List)
            .map((e) => UnitMeasureModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<UnitMeasureModel> create({
    required String name,
    required String abbreviation,
  }) {
    return _baseService.post<UnitMeasureModel>(
      endpoint: 'product/unit-measure',
      data: {'name': name, 'abbreviation': abbreviation},
      fromJson: (json) {
        return UnitMeasureModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  Future<bool> update({
    required int id,
    required String name,
    required String abbreviation,
  }) {
    return _baseService.put<bool>(
      endpoint: 'product/unit-measure/$id',
      data: {'name': name, 'abbreviation': abbreviation},
      fromJson: (_) => true,
    );
  }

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

  /// Retorna solo la abreviatura como etiqueta. Útil en la tabla de ítems.
  Future<List<CofiDropdownItem>> getListAbbreviation() {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'product/unit-measure/list-abbreviation',
      fromJson: (json) {
        return CofiDropdownItem.fromJsonList(
          json as List,
          idKey: 'id',
          labelKey: 'name',
        );
      },
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'product/unit-measure/$id',
      fromJson: (_) => true,
    );
  }
}
