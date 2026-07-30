class CategoryModel {
  final int id;
  final String name;
  final int products;
  final String warehouses;
  final int? parentCategoryId;
  final List<CategoryModel> children;

  CategoryModel({
    required this.id,
    required this.name,
    required this.products,
    required this.warehouses,
    this.parentCategoryId,
    this.children = const [],
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int,
      name: json['name'] as String,
      products: json['products'] as int,
      warehouses: json['warehouses'] as String? ?? '',
      parentCategoryId: json['parentCategoryId'],
      children: json['children'] != null
          ? (json['children'] as List)
                .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
                .toList()
          : [],
    );
  }
}

class CategoryListModel {
  final int id;
  final String name;

  CategoryListModel({required this.id, required this.name});

  factory CategoryListModel.fromJson(Map<String, dynamic> json) {
    return CategoryListModel(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}
