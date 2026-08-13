import '../base_service.dart';

class MovementService {
  MovementService();
  final BaseService _baseService = BaseService();

  Future<int> getNextNumber(int voucherTypeId) {
    return _baseService.get<int>(
      endpoint: 'movement/next-number/$voucherTypeId',
      fromJson: (json) => json as int,
    );
  }
  
  Future<double> getExchangeRate() {
    return _baseService.get<double>(
      endpoint: 'movement/exchange-rate',
      fromJson: (json) => (json as num).toDouble(),
    );
  }
}
