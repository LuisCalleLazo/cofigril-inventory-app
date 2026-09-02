import 'package:cofigril_app/models/dashboard_model.dart';
import 'package:cofigril_app/services/base_service.dart';

class DashboardService {
  DashboardService();
  final BaseService _baseService = BaseService();

  Future<DashboardMetricsModel> getDashboard() {
    return _baseService.get<DashboardMetricsModel>(
      endpoint: 'dashboard',
      fromJson: (json) {
        return DashboardMetricsModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }
}
