import 'package:cofigril_app/utils/inventory_category.dart';

class WarehouseLocationsListModel {
  final int id;
  final String name;
  final ProductCategoryEnum category;

  WarehouseLocationsListModel({
    required this.id,
    required this.name,
    required this.category,
  });

  factory WarehouseLocationsListModel.fromJson(Map<String, dynamic> json) {
    return WarehouseLocationsListModel(
      id: json['id'],
      name: json['name'],
      category: ProductCategoryEnum.values[json['category'] as int],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'category': category.name};
  }
}
