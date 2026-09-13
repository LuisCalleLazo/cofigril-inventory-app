import 'package:cofigril_app/models/file_response.dart';
import 'base_service.dart';

class SystemService {
  SystemService();

  final BaseService _baseService = BaseService();

  Future<FileResponse> getBackup() {
    return _baseService.getFile(endpoint: 'system/backup');
  }
}
