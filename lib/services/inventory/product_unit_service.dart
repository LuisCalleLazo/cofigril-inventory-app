import 'package:cofigril_app/models/inventory/product_unit_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class ProductUnitService {
  ProductUnitService();
  final BaseService _baseService = BaseService();

  Future<List<ProductUnitModel>> getByProduct(int productId) {
    return _baseService.get<List<ProductUnitModel>>(
      endpoint: 'product-unit/product/$productId',
      fromJson: (json) {
        return (json as List)
            .map((e) => ProductUnitModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<ProductUnitModel> getById(int id) {
    return _baseService.get<ProductUnitModel>(
      endpoint: 'product-unit/$id',
      fromJson: (json) {
        return ProductUnitModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  Future<ProductUnitModel> create({
    required int productId,
    required int unitMeasureId,
    required double factorToBase,
  }) {
    return _baseService.post<ProductUnitModel>(
      endpoint: 'product-unit',
      data: {
        'productId': productId,
        'unitMeasureId': unitMeasureId,
        'factorToBase': factorToBase,
      },
      fromJson: (json) {
        return ProductUnitModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  Future<bool> createGeneral({
    int? category,
    required int fromUnitMeasureId,
    required int toUnitMeasureId,
    required double factorToBase,
  }) {
    return _baseService.post<bool>(
      endpoint: 'product-unit/global',
      data: {
        'fromUnitMeasureId': fromUnitMeasureId,
        'toUnitMeasureId': toUnitMeasureId,
        'factorToBase': factorToBase,
        'category': category,
      },
      fromJson: (_) => true,
    );
  }

  Future<bool> update({
    required int id,
    required int unitMeasureId,
    required double factorToBase,
  }) {
    return _baseService.put<bool>(
      endpoint: 'product-unit/$id',
      data: {'unitMeasureId': unitMeasureId, 'factorToBase': factorToBase},
      fromJson: (_) => true,
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'product-unit/$id',
      fromJson: (_) => true,
    );
  }

  Future<double> getConversionFactor({
    required int productId,
    required int fromUnitMeasureId,
    required int toUnitMeasureId,
  }) {
    return _baseService.get<double>(
      endpoint: 'product-unit/conversion-factor',
      queryParams: {
        'productId': productId,
        'fromUnitMeasureId': fromUnitMeasureId,
        'toUnitMeasureId': toUnitMeasureId,
      },
      fromJson: (json) => (json as num).toDouble(),
    );
  }
}
