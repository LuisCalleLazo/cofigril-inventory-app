import 'package:cofigril_app/models/user/person_model.dart';

import 'rol_user_model.dart';

class UserModel {
  final int id;
  final String name;
  final String ip;

  /// Tiene un JWT activo y sin expirar (sesión abierta)
  final bool online;

  /// Último inicio de sesión o refresco de token (null si nunca entró)
  final DateTime? lastConnection;

  /// Hasta cuándo es válido el JWT actual (null si no hay sesión activa)
  final DateTime? sessionExpiresAt;
  final PersonModel? person;
  final List<RolUserModel> roles;

  UserModel({
    required this.id,
    required this.name,
    required this.ip,
    required this.online,
    this.lastConnection,
    this.sessionExpiresAt,
    this.person,
    required this.roles,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      ip: json['ip'] as String,
      online: json['online'] as bool? ?? false,
      // La API envía la hora local del servidor; se muestra tal cual
      lastConnection: json['lastConnection'] != null
          ? DateTime.parse(json['lastConnection'] as String)
          : null,
      sessionExpiresAt: json['sessionExpiresAt'] != null
          ? DateTime.parse(json['sessionExpiresAt'] as String)
          : null,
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
