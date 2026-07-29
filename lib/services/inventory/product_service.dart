import 'package:cofigril_app/models/inventory/product_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class ProductService {
  ProductService();

  final BaseService _baseService = BaseService();

  Future<List<ProductModel>> getAll() {
    return _baseService.get<List<ProductModel>>(
      endpoint: 'product',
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
    required String color,
    required int baseUnitId,
    required int categoryId,
  }) {
    return _baseService.post<ProductModel>(
      endpoint: 'product',
      data: {
        'code': code,
        'name': name,
        'description': description,
        'color': color,
        'categoryId': categoryId,
        'baseUnitId': baseUnitId,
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
    required int categoryId,
  }) {
    return _baseService.put<bool>(
      endpoint: 'product/$id',
      data: {
        'code': code,
        'name': name,
        'description': description,
        'color': color,
        'categoryId': categoryId,
        'baseUnitId': baseUnitId,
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
}
