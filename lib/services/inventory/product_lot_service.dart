import 'package:cofigril_app/models/inventory/product_lot_model.dart';
import 'package:cofigril_app/models/inventory/product_lot_package_model.dart';
import 'package:cofigril_app/services/base_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';

class ProductLotService {
  ProductLotService();

  final BaseService _baseService = BaseService();

  /// Crea un lote de producto. Quantity se envía en 0 por defecto al registrar.
  Future<ProductLotModel> createLot({
    required String lotNumber,
    required int productId,
    required int warehouseLocationId,
    double quantity = 0,
    DateTime? manufacturingDate,
    DateTime? expirationDate,
  }) {
    return _baseService.post<ProductLotModel>(
      endpoint: 'product-lot',
      data: {
        'lotNumber': lotNumber,
        'quantity': quantity,
        'productId': productId,
        'warehouseLocationId': warehouseLocationId,
        if (manufacturingDate != null)
          'manufacturingDate': manufacturingDate.toUtc().toIso8601String(),
        if (expirationDate != null)
          'expirationDate': expirationDate.toUtc().toIso8601String(),
      },
      fromJson: (json) =>
          ProductLotModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Lista de lotes como dropdown, filtrados por producto.
  Future<List<CofiDropdownItem>> getListByProduct(int productId) {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'product-lot/list/$productId',
      fromJson: (json) => CofiDropdownItem.fromJsonList(
        json as List,
        idKey: 'id',
        labelKey: 'name',
      ),
    );
  }

  /// Crea un bulto/partida asociado a un lote.
  Future<ProductPackageModel> createPackage({
    required String packageNumber,
    required int productLotId,
  }) {
    return _baseService.post<ProductPackageModel>(
      endpoint: 'product-lot/package',
      data: {'packageNumber': packageNumber, 'productLotId': productLotId},
      fromJson: (json) =>
          ProductPackageModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Lista de bultos/partidas como dropdown, filtrados por lote.
  Future<List<CofiDropdownItem>> getPackageListByLot(int productLotId) {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'product-lot/package/list/$productLotId',
      fromJson: (json) => CofiDropdownItem.fromJsonList(
        json as List,
        idKey: 'id',
        labelKey: 'name',
      ),
    );
  }

  /// Stock detallado por lote y bultos de un producto.
  Future<List<ProductLotPackageModel>> getProductLotPackages(int productId) {
    return _baseService.get<List<ProductLotPackageModel>>(
      endpoint: 'product-lot/package-lot/$productId',
      fromJson: (json) => (json as List)
          .map(
            (item) =>
                ProductLotPackageModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  /// Devuelve el stock disponible de un bulto/partida específico.
  Future<double> getProductPackageStock(int productPackageId) {
    return _baseService.get<double>(
      endpoint: 'product-lot/package-stock/$productPackageId',
      fromJson: (json) => (json as num).toDouble(),
    );
  }

  /// Actualiza el número de un lote.
  Future<ProductLotModel> updateLot({
    required int id,
    required String lotNumber,
  }) {
    return _baseService.put<ProductLotModel>(
      endpoint: 'product-lot/$id', // TODO: ajustar URL al endpoint real
      data: {'lotNumber': lotNumber},
      fromJson: (json) =>
          ProductLotModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Actualiza el número de un bulto/partida.
  Future<ProductPackageModel> updatePackage({
    required int id,
    required String packageNumber,
  }) {
    return _baseService.put<ProductPackageModel>(
      endpoint: 'product-lot/package/$id', // TODO: ajustar URL al endpoint real
      data: {'packageNumber': packageNumber},
      fromJson: (json) =>
          ProductPackageModel.fromJson(json as Map<String, dynamic>),
    );
  }
  
  Future<double> getProductLotStock(int lotId) {
    return _baseService.get<double>(
      endpoint: 'product-lot/lot-stock/$lotId',
      fromJson: (json) => (json as num).toDouble(),
    );
  }
  
  Future<double> getProductLotCost(int lotId) {
    return _baseService.get<double>(
      endpoint: 'product-lot/lot-cost/$lotId',
      fromJson: (json) => (json as num).toDouble(),
    );
  }
}
