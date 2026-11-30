import 'dart:typed_data';

import 'package:cofigril_app/models/inventory/lot_package_model.dart';
import 'package:cofigril_app/models/inventory/product_model.dart';
import 'package:cofigril_app/models/paged_result.dart';
import 'package:cofigril_app/services/base_service.dart';
import 'package:cofigril_app/utils/inventory_category.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';

class ProductService {
  ProductService();

  final BaseService _baseService = BaseService();

  Future<List<CofiDropdownItem>> getList(ProductCategoryEnum? category) {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'product/list',
      queryParams: {'category': category?.name},
      fromJson: (json) => CofiDropdownItem.fromJsonList(
        json as List,
        idKey: 'id',
        labelKey: 'name',
      ),
    );
  }

  Future<PagedResult<ProductModel>> getAll(
    int? category,
    String? codeOrName,
    String? feature,
    String? typeProcess, {
    int page = 1,
    int pageSize = 10,
    String? orderBy,
    String? orderDirection,
  }) {
    final queryParams = <String, dynamic>{
      if (codeOrName != null && codeOrName.isNotEmpty) 'codeOrName': codeOrName,
      if (feature != null && feature.isNotEmpty) 'feature': feature,
      if (typeProcess != null && typeProcess.isNotEmpty)
        'typeProcess': typeProcess,
      'page': page,
      'pageSize': pageSize,
      if (orderBy != null && orderBy.isNotEmpty) 'orderBy': orderBy,
      if (orderDirection != null && orderDirection.isNotEmpty)
        'orderDirection': orderDirection,
    };
    if (category != null) queryParams['category'] = category;

    return _baseService.get<PagedResult<ProductModel>>(
      endpoint: 'product',
      queryParams: queryParams,
      fromJson: (json) {
        return PagedResult<ProductModel>.fromJson(
          json as Map<String, dynamic>,
          ProductModel.fromJson,
        );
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
    required int category,
    String? typeProcess,
    List<int>? warehouses,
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
        'warehouses': warehouses,
        'category': category,
        'typeProcess': typeProcess,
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
    String? feature,
    List<int>? warehouses,
    String? typeProcess,
  }) {
    return _baseService.put<bool>(
      endpoint: 'product/$id',
      data: {
        'code': code,
        'name': name,
        'description': description,
        'color': color,
        'baseUnitId': baseUnitId,
        'feature': feature,
        'warehouses': warehouses,
        'typeProcess': typeProcess,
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

  Future<List<String>> getFeatures() async {
    return await _baseService.get<List<String>>(
      endpoint: 'product/features',
      fromJson: (json) {
        return (json as List).map((e) => e.toString()).toList();
      },
    );
  }

  Future<List<String>> getDescriptions() async {
    return await _baseService.get<List<String>>(
      endpoint: 'product/descriptions',
      fromJson: (json) {
        return (json as List).map((e) => e.toString()).toList();
      },
    );
  }

  Future<String> getUnitMeasureByProduct(int productId) async {
    return await _baseService.get<String>(
      endpoint: 'product/unit-measure/$productId',
      fromJson: (json) => json as String,
    );
  }

  Future<Uint8List> getProductKardexPdf({
    List<int>? productsId,
    DateTime? startDate,
    DateTime? endDate,
    List<int>? warehousesId,
  }) {
    return _baseService.getPdf(
      endpoint: 'product/kardex/pdf',
      queryParams: {
        if (productsId != null && productsId.isNotEmpty)
          'productsId': productsId,
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
        if (warehousesId != null && warehousesId.isNotEmpty)
          'warehousesId': warehousesId,
      },
    );
  }

  Future<Uint8List> getListProductsPdf({
    String? feature,
    String? search,
    String? description,
    ProductCategoryEnum? category,
  }) {
    return _baseService.getPdf(
      endpoint: 'product/list/pdf',
      queryParams: {
        if (feature != null && feature.isNotEmpty) 'feature': feature,
        if (search != null && search.isNotEmpty) 'search': search,
        if (description != null && description.isNotEmpty)
          'description': description,
        if (category != null) 'category': category.name,
      },
    );
  }

  Future<List<LotPackageModel>> getLotPackages(
    int productId,
    int? warehouseId, {
    String? search,
  }) async {
    return await _baseService.get<List<LotPackageModel>>(
      endpoint: 'product/package-lot/$productId',
      queryParams: {'search': search, 'warehouseId': warehouseId},
      fromJson: (json) {
        return (json as List)
            .map((e) => LotPackageModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<double> getStock(int productId) {
    return _baseService.get<double>(
      endpoint: 'product/stock/$productId',
      fromJson: (json) => (json as num).toDouble(),
    );
  }

  Future<List<String>> getSpareParts() async {
    return await _baseService.get<List<String>>(
      endpoint: 'product/spare-parts',
      fromJson: (json) {
        return (json as List).map((e) => e.toString()).toList();
      },
    );
  }

  Future<Uint8List> getBalanceProducts({
    DateTime? startDate,
    DateTime? endDate,
    List<int>? warehousesId,
  }) {
    return _baseService.getPdf(
      endpoint: 'product/balance/pdf',
      queryParams: {
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
        if (warehousesId != null && warehousesId.isNotEmpty)
          'warehousesId': warehousesId,
      },
    );
  }
}
