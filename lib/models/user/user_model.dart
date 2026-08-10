import 'package:cofigril_app/models/user/person_model.dart';

import 'rol_user_model.dart';

class UserModel {
  final int id;
  final String name;
  final String ip;
  final bool online;
  final DateTime lastConnection;
  final PersonModel? person;
  final List<RolUserModel> roles;

  UserModel({
    required this.id,
    required this.name,
    required this.ip,
    required this.online,
    required this.lastConnection,
    this.person,
    required this.roles,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      ip: json['ip'] as String,
      online: json['online'] as bool? ?? false,
      lastConnection: DateTime.parse(json['lastConnection'] as String),
      person: json['person'] != null
          ? PersonModel.fromJson(json['person'] as Map<String, dynamic>)
          : null,
      roles: json['roles'] != null
          ? (json['roles'] as List)
                .map((e) => RolUserModel.fromJson(e as Map<String, dynamic>))
                .toList()
          : [],
    );
  }
}
