import 'package:cofigril_app/models/business/supplier_model.dart';
import 'package:cofigril_app/models/dropdown_option_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class SupplierService {
  SupplierService();
  final BaseService _baseService = BaseService();

  Future<List<SupplierModel>> getAll({String? codeOrName}) {
    return _baseService.get<List<SupplierModel>>(
      endpoint: 'supplier',
      queryParams: codeOrName != null && codeOrName.isNotEmpty
          ? {'codeOrName': codeOrName}
          : null,
      fromJson: (json) {
        return (json as List)
            .map((e) => SupplierModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<SupplierModel> create({
    String? supplierCode,
    required String name,
    required String abbreviation,
    String? observation,
    required double rating,
    required Map<String, dynamic> person,
  }) {
    return _baseService.post<SupplierModel>(
      endpoint: 'supplier',
      data: {
        'abbreviation': abbreviation,
        if (supplierCode != null) 'supplierCode': supplierCode,
        'name': name,
        if (observation != null) 'observation': observation,
        'rating': rating,
        'person': person,
      },
      fromJson: (json) => SupplierModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<bool> update({
    required int id,
    required String supplierCode,
    required String name,
    required String abbreviation,
    String? observation,
    required double rating,
    required Map<String, dynamic> person,
  }) {
    return _baseService.put<bool>(
      endpoint: 'supplier/$id',
      data: {
        'abbreviation': abbreviation,
        'supplierCode': supplierCode,
        'name': name,
        if (observation != null) 'observation': observation,
        'rating': rating,
        'person': person,
      },
      fromJson: (_) => true,
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'supplier/$id',
      fromJson: (_) => true,
    );
  }

  Future<List<DropdownOptionModel>> getList() {
    return _baseService.get<List<DropdownOptionModel>>(
      endpoint: 'supplier/list',
      fromJson: (json) {
        return (json as List)
            .map((e) => DropdownOptionModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }
}
