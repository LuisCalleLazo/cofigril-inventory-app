import 'package:cofigril_app/models/business/customer_model.dart';
import 'package:cofigril_app/models/dropdown_option_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class CustomerService {
  CustomerService();

  final BaseService _baseService = BaseService();

  Future<List<CustomerModel>> getAll({String? name}) {
    return _baseService.get<List<CustomerModel>>(
      endpoint: 'customer',
      queryParams: name != null && name.isNotEmpty
          ? {'codeOrName': name}
          : null,
      fromJson: (json) {
        return (json as List)
            .map((e) => CustomerModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<List<DropdownOptionModel>> getList() {
    return _baseService.get<List<DropdownOptionModel>>(
      endpoint: 'customer/list',
      fromJson: (json) {
        return (json as List)
            .map((e) => DropdownOptionModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<CustomerModel> create({
    String? customerCode,
    required String name,
    required String taxNumber,
    String? description,
    String? observation,
    required int salesPersonId,
    int? organizationId,
    required Map<String, dynamic> person,
  }) {
    return _baseService.post<CustomerModel>(
      endpoint: 'customer',
      data: {
        if (customerCode != null) 'customerCode': customerCode,
        'name': name,
        'taxNumber': taxNumber,
        if (description != null) 'description': description,
        if (observation != null) 'observation': observation,
        'salesPersonId': salesPersonId,
        'organizationId': organizationId,
        'person': person,
      },
      fromJson: (json) => CustomerModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<bool> update({
    required int id,
    required String customerCode,
    required String name,
    required String taxNumber,
    String? description,
    String? observation,
    required int salesPersonId,
    int? organizationId,
    required Map<String, dynamic> person,
  }) {
    return _baseService.put<bool>(
      endpoint: 'customer/$id',
      data: {
        'customerCode': customerCode,
        'name': name,
        'taxNumber': taxNumber,
        if (description != null) 'description': description,
        if (observation != null) 'observation': observation,
        'salesPersonId': salesPersonId,
        'organizationId': organizationId,
        'person': person,
      },
      fromJson: (_) => true,
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'customer/$id',
      fromJson: (_) => true,
    );
  }
}
