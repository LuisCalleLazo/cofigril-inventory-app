import 'package:cofigril_app/services/base_service.dart';

class UserRolService {
  UserRolService();
  final BaseService _baseService = BaseService();

  Future<bool> assign({required int userId, required int rolId}) {
    return _baseService.post<bool>(
      endpoint: 'user-rol/assign/$userId/$rolId',
      fromJson: (_) => true,
    );
  }

  Future<bool> remove({required int userId, required int rolId}) {
    return _baseService.delete<bool>(
      endpoint: 'user-rol/remove/$userId/$rolId',
      fromJson: (_) => true,
    );
  }
}
