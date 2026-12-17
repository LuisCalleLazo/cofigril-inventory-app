import 'dart:typed_data';

import 'package:cofigril_app/models/user/user_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class UserService {
  UserService();
  final BaseService _baseService = BaseService();

  Future<List<UserModel>> getAll() {
    return _baseService.get<List<UserModel>>(
      endpoint: 'user',
      fromJson: (json) {
        return (json as List)
            .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<UserModel> createSingle({
    required String name,
    required String ip,
    required String password,
    int? personId,
    required List<int> roles,
  }) {
    return _baseService.post<UserModel>(
      endpoint: 'user/single',
      data: {
        'name': name,
        'ip': ip,
        'password': password,
        'personId': personId,
        'roles': roles,
      },
      fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<bool> updatePassword({required int id, required String password}) {
    return _baseService.put<bool>(
      endpoint: 'user/password/$id',
      data: {'password': password},
      fromJson: (_) => true,
    );
  }

  Future<bool> updateUser({
    required int id,
    int? personId,
    required String name,
  }) {
    return _baseService.put<bool>(
      endpoint: 'user/$id',
      data: {'name': name, "personId": personId},
      fromJson: (_) => true,
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'user/$id',
      fromJson: (_) => true,
    );
  }

  /// Reporte PDF de accesos (inicios de sesión) del usuario.
  Future<Uint8List> getAccessLogPdf(
    int userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _baseService.getPdf(
      endpoint: 'user/access-log/pdf/$userId',
      queryParams: {
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      },
    );
  }
}
