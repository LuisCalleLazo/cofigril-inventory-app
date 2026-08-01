import 'package:cofigril_app/models/inventory/product_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class ProductService {
  ProductService();

  final BaseService _baseService = BaseService();

  Future<List<ProductModel>> getAll(
    int? warehouseLocationId,
    String? codeOrName,
  ) {
    return _baseService.get<List<ProductModel>>(
      endpoint: 'product',
      queryParams: codeOrName != null && codeOrName.isNotEmpty
          ? {'codeOrName': codeOrName}
          : null,
      fromJson: (json) {
        return (json as List)
            .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<ProductModel> create({
    required String code,
    required String name,
    String? description,
    String? feature,
    required String color,
    required int baseUnitId,
  }) {
    return _baseService.post<ProductModel>(
      endpoint: 'product',
      data: {
        'code': code,
        'name': name,
        'description': description,
        'color': color,
        'baseUnitId': baseUnitId,
        'feature': feature,
      },
      fromJson: (json) {
        return ProductModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  Future<bool> update({
    required int id,
    required String code,
    required String name,
    String? description,
    required String color,
    required int baseUnitId,
    String? feature
  }) {
    return _baseService.put<bool>(
      endpoint: 'product/$id',
      data: {
        'code': code,
        'name': name,
        'description': description,
        'color': color,
        'baseUnitId': baseUnitId,
        'feature': feature
      },
      fromJson: (_) => true,
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'product/$id',
      fromJson: (_) => true,
    );
  }

  Future<List<String>> getFeatures() {
    return _baseService.get<List<String>>(
      endpoint: 'product/features',
      fromJson: (json) {
        return (json as List).map((e) => e.toString()).toList();
      },
    );
  }
}
