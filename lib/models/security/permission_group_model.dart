class PermissionItemModel {
  final String key;
  final String value;
  final bool hasPermission;

  PermissionItemModel({
    required this.key,
    required this.value,
    required this.hasPermission,
  });

  factory PermissionItemModel.fromJson(Map<String, dynamic> json) {
    return PermissionItemModel(
      key: json['key'] as String,
      value: json['value'] as String,
      hasPermission: json['hasPermission'] as bool? ?? false,
    );
  }

  PermissionItemModel copyWith({bool? hasPermission}) {
    return PermissionItemModel(
      key: key,
      value: value,
      hasPermission: hasPermission ?? this.hasPermission,
    );
  }
}

class PermissionGroupModel {
  final String module;
  final List<PermissionItemModel> permissions;

  PermissionGroupModel({required this.module, required this.permissions});

  factory PermissionGroupModel.fromJson(Map<String, dynamic> json) {
    return PermissionGroupModel(
      module: json['module'] as String,
      permissions: (json['permissions'] as List)
          .map((e) => PermissionItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
