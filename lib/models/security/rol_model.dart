import 'permission_group_model.dart';

class RolModel {
  final int id;
  final String name;
  final String? description;
  final List<PermissionGroupModel> permissions;

  RolModel({
    required this.id,
    required this.name,
    this.description,
    required this.permissions,
  });

  factory RolModel.fromJson(Map<String, dynamic> json) {
    return RolModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      permissions: json['permissions'] != null
          ? (json['permissions'] as List)
                .map(
                  (e) =>
                      PermissionGroupModel.fromJson(e as Map<String, dynamic>),
                )
                .toList()
          : [],
    );
  }

  RolModel copyWith({List<PermissionGroupModel>? permissions}) {
    return RolModel(
      id: id,
      name: name,
      description: description,
      permissions: permissions ?? this.permissions,
    );
  }
}
