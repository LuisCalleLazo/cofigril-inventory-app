class RolUserModel {
  final int id; // id de la relación usuario-rol (se usa para remover)
  final String name;

  RolUserModel({required this.id, required this.name});

  factory RolUserModel.fromJson(Map<String, dynamic> json) {
    return RolUserModel(id: json['id'] as int, name: json['name'] as String);
  }
}
