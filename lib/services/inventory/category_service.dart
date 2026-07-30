import 'package:cofigril_app/models/inventory/category_model.dart';
import 'package:cofigril_app/services/base_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';

class CategoryService {
  CategoryService();

  final BaseService _baseService = BaseService();

  Future<List<CategoryModel>> getAll() {
    return _baseService.get<List<CategoryModel>>(
      endpoint: 'product/categories',
      fromJson: (json) {
        return (json as List)
            .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }
  Future<CategoryModel> getById(int id) {
    return _baseService.get<CategoryModel>(
      endpoint: 'product/categories/$id',
      fromJson: (json) {
        return CategoryModel.fromJson(json);
      },
    );
  }

  Future<List<CofiDropdownItem>> getList(bool? hasChildren, int? categoryId) {
    return _baseService.get<List<CofiDropdownItem>>(
      endpoint: 'product/category/list',
      queryParams: {'hasChildren': ?hasChildren, 'categoryId': ?categoryId},
      fromJson: (json) {
        return CofiDropdownItem.fromJsonList(
          json as List,
          idKey: 'id',
          labelKey: 'name',
        );
      },
    );
  }

  /// Crea una categoría
  Future<CategoryModel> create({required String name, int? parentCategoryId}) {
    return _baseService.post<CategoryModel>(
      endpoint: 'product/category',
      data: {'name': name, 'parentCategoryId': parentCategoryId},
      fromJson: (json) {
        return CategoryModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  /// Actualiza una categoría
  Future<CategoryModel> update({
    required int id,
    required String name,
    int? parentCategoryId,
  }) {
    return _baseService.put<CategoryModel>(
      endpoint: 'product/category/$id',
      data: {'name': name, 'parentCategoryId': parentCategoryId},
      fromJson: (json) {
        return CategoryModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  /// Elimina una categoría
  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'product/category/$id',
      fromJson: (_) => true,
    );
  }
}
