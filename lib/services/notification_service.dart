import 'package:cofigril_app/models/api_response.dart';
import 'package:cofigril_app/models/user/notification_model.dart';
import 'package:cofigril_app/services/api_client.dart';
import 'package:cofigril_app/services/api_exception.dart';
import 'package:dio/dio.dart';

/// Bandeja de notificaciones. No usa [BaseService] porque es un sondeo
/// silencioso: no muestra toasts de error y no cuenta como actividad.
class NotificationService {
  final Dio _dio = ApiClient.dio;

  /// Valor de `afterId` para pedir solo `lastId` sin traer notificaciones.
  static const int onlyLastId = 2147483647;

  Future<NotificationInboxModel> getInbox({required int afterId}) async {
    try {
      final response = await _dio.get(
        'notifications',
        queryParameters: {'afterId': afterId},
        options: Options(extra: {ApiClient.skipActivityKey: true}),
      );
      final apiResponse = ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      if (!apiResponse.success || apiResponse.data == null) {
        throw ApiException(
          message: apiResponse.message ?? 'Error al obtener notificaciones',
          statusCode: response.statusCode,
        );
      }
      return NotificationInboxModel.fromJson(
        apiResponse.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
