import 'package:cofigril_app/models/inventory/subsidiary_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class SubsidiaryService {
  SubsidiaryService();

  final BaseService _baseService = BaseService();

  Future<List<SubsidiaryModel>> getAll() {
    return _baseService.get<List<SubsidiaryModel>>(
      endpoint: 'subsidiary',
      fromJson: (json) {
        return (json as List)
            .map((e) => SubsidiaryModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<SubsidiaryModel> create({
    double? latitude,
    double? longitude,
    required String country,
    required String city,
    required String address,
  }) {
    return _baseService.post<SubsidiaryModel>(
      endpoint: 'subsidiary',
      data: {
        'latitude': latitude,
        'longitude': longitude,
        'country': country,
        'city': city,
        'address': address,
      },
      fromJson: (json) {
        return SubsidiaryModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  Future<bool> update({
    required int id,
    double? latitude,
    double? longitude,
    required String country,
    required String city,
    required String address,
  }) {
    return _baseService.put<bool>(
      endpoint: 'subsidiary/$id',
      data: {
        'latitude': latitude,
        'longitude': longitude,
        'country': country,
        'city': city,
        'address': address,
      },
      fromJson: (_) => true,
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'subsidiary/$id',
      fromJson: (_) => true,
    );
  }
}
