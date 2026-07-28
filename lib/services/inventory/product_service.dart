import 'package:cofigril_app/models/inventory/product_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class ProductService {
  ProductService();

  final BaseService _baseService = BaseService();

  Future<List<ProductModel>> getAll() {
    return _baseService.get<List<ProductModel>>(
      endpoint: 'product/products',
      fromJson: (json) {
        return (json as List)
            .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }
}
