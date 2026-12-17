import 'dart:typed_data';

import 'package:cofigril_app/models/dashboard_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class DashboardService {
  DashboardService();
  final BaseService _baseService = BaseService();

  Future<DashboardMetricsModel> getDashboard({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _baseService.get<DashboardMetricsModel>(
      endpoint: 'dashboard',
      queryParams: {
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      },
      fromJson: (json) {
        return DashboardMetricsModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  Future<Uint8List> getPdf({
    required DateTime startDate,
    required DateTime endDate,
    required bool showPurchases,
  }) {
    return _baseService.getPdf(
      endpoint: 'dashboard/pdf',
      queryParams: {
        'startDate': startDate.toUtc().toIso8601String(),
        'endDate': endDate.toUtc().toIso8601String(),
        'showPurchases': showPurchases,
      },
    );
  }
}
