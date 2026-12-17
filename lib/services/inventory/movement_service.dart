import 'package:cofigril_app/models/inventory/historic_movement_model.dart';
import 'package:cofigril_app/models/inventory/movement_by_id_model.dart';
import 'package:cofigril_app/models/inventory/movement_model.dart';
import 'package:cofigril_app/models/inventory/movement_with_debt.dart';
import 'package:cofigril_app/models/paged_result.dart';
import 'package:cofigril_app/utils/inventory_category.dart';
// lib/services/note_service.dart
import 'dart:typed_data';
import '../base_service.dart';

// ─── Mapa de forma de pago ──────────────────────────────────────────────────
// El backend espera la cadena 'CONTADO' o 'CREDITO'; en el frontend
// se maneja como 1 = Al contado, 2 = A crédito.
const _paymentMethodMap = {1: 'CONTADO', 2: 'CREDITO'};

class MovementService {
  MovementService();
  final BaseService _baseService = BaseService();

  Future<int> getNextNumber(int voucherTypeId, int warehouseId) {
    return _baseService.get<int>(
      endpoint: 'movement/next-number/$voucherTypeId/$warehouseId',
      fromJson: (json) => json as int,
    );
  }

  Future<double> getExchangeRate() {
    return _baseService.get<double>(
      endpoint: 'movement/exchange-rate',
      fromJson: (json) => (json as num).toDouble(),
    );
  }

  Future<PagedResult<MovementModel>> getMovements({
    String? search,
    DateTime? from,
    DateTime? to,
    int? employeeId,
    int? warehouseId,
    int? voucherTypeId,
    ProductCategoryEnum? category,
    bool? isActive,
    int page = 1,
    int pageSize = 10,
    String? orderBy,
    String? orderDirection,
  }) {
    final params = <String, String>{};
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (from != null) params['from'] = from.toUtc().toIso8601String();
    if (to != null) params['to'] = to.toUtc().toIso8601String();
    if (employeeId != null) params['employeeId'] = employeeId.toString();
    if (warehouseId != null) params['warehouseId'] = warehouseId.toString();
    if (voucherTypeId != null) {
      params['voucherTypeId'] = voucherTypeId.toString();
    }
    if (category != null) params['category'] = category.name;
    if (isActive != null) {
      params['isActive'] = isActive.toString();
    }
    params['page'] = page.toString();
    params['pageSize'] = pageSize.toString();
    if (orderBy != null && orderBy.isNotEmpty) params['orderBy'] = orderBy;
    if (orderDirection != null && orderDirection.isNotEmpty) {
      params['orderDirection'] = orderDirection;
    }

    final query = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
    final endpoint = query.isEmpty ? 'movement' : 'movement?$query';

    return _baseService.get<PagedResult<MovementModel>>(
      endpoint: endpoint,
      fromJson: (json) {
        return PagedResult<MovementModel>.fromJson(
          json as Map<String, dynamic>,
          MovementModel.fromJson,
        );
      },
    );
  }

  /// Crea un movimiento (ingreso, egreso o traspaso).
  ///
  /// - [paymentTypeId]: 1 = Contado, 2 = Crédito. Puede ser nulo en traspasos.
  /// - [personId]: id del proveedor (ingresos) o cliente (egresos).
  ///   Puede ser nulo en traspasos.
  /// - [details]: lista de ítems mapeados al DTO del backend.
  Future<int> createMovement({
    required int warehouseLocationId,
    required DateTime documentDate,
    int? number,
    String? folder,
    int? employeeId,
    int? voucherTypeId,
    required double exchangeRate,
    required String? reason,
    String? refMov,
    int? paymentTypeId,
    int? creditDays,
    int? personId,
    required List<Map<String, dynamic>> details,
    Map<String, dynamic>? generateProduct,
  }) {
    return _baseService.post<int>(
      endpoint: 'movement',
      data: {
        'warehouseLocationId': warehouseLocationId,
        'documentDate': documentDate.toUtc().toIso8601String(),
        'number': number,
        'voucherTypeId': voucherTypeId,
        'exchangeRate': exchangeRate,
        'reason': reason,
        'employeeId': employeeId,
        'refMovement': refMov,
        'paymentMethod': paymentTypeId != null
            ? _paymentMethodMap[paymentTypeId]
            : null,
        'creditDays': creditDays ?? 0,
        'personId': personId,
        'details': details,
        'folder': folder,
        'generateProduct': generateProduct,
      },
      fromJson: (json) => 1,
    );
  }

  /// Vista previa de PDF antes de crear o actualizar un movimiento.
  ///
  /// Envía el DTO como body JSON (POST) al endpoint `movement/preview/pdf`.
  /// El backend debe aceptar `[FromBody]` en ese endpoint.
  Future<Uint8List> getPreviewPdf(Map<String, dynamic> data) {
    return _baseService.postPdf(endpoint: 'movement/preview/pdf', data: data);
  }

  /// Obtener PDF del movimiento guardado.
  Future<Uint8List> getPdf(int id, {List<int>? unitMeasures}) {
    return _baseService.getPdf(
      endpoint: 'movement/pdf/$id',
      queryParams: unitMeasures == null ? null : {'unitMeasures': unitMeasures},
    );
  }

  Future<void> delete(int id) async {
    await _baseService.delete<bool>(
      endpoint: 'movement/$id',
      fromJson: (_) => true,
    );
  }

  /// Ventas a crédito con deuda pendiente de un cliente.
  Future<List<MovementWithDebtModel>> getMovementsWithDebt(int customerId) =>
      _getWithDebt('movement/with-debt/list/$customerId');

  /// Compras a crédito con deuda pendiente con un proveedor.
  Future<List<MovementWithDebtModel>> getSupplierMovementsWithDebt(
    int supplierId,
  ) => _getWithDebt('movement/with-debt/supplier/list/$supplierId');

  Future<List<MovementWithDebtModel>> _getWithDebt(String endpoint) {
    return _baseService.get<List<MovementWithDebtModel>>(
      endpoint: endpoint,
      fromJson: (json) {
        return (json as List)
            .map(
              (e) => MovementWithDebtModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      },
    );
  }

  Future<MovementByIdModel> getMovementById(int id, {List<int>? unitMeasures}) {
    return _baseService.get<MovementByIdModel>(
      endpoint: 'movement/$id',
      queryParams: unitMeasures == null ? null : {'unitMeasures': unitMeasures},
      fromJson: (json) =>
          MovementByIdModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Actualiza un movimiento existente (`UpdateMovementDto`).
  ///
  /// A diferencia de [createMovement], aquí `number`, `voucherTypeId` y
  /// `warehouseLocationId` NO se envían: el backend ya los conoce por [id]
  /// y no son editables desde la pantalla de actualización.
  ///
  /// [reasonUpdate] es obligatorio: motivo de la actualización.
  Future<void> updateMovement({
    required int id,
    required DateTime documentDate,
    int? paymentTypeId,
    String? refMov,
    int? creditDays,
    required String? reason,
    required String reasonUpdate,
    required double exchangeRate,
    String? folder,
    int? employeeId,
    int? personId,
    required List<Map<String, dynamic>> details,
    Map<String, dynamic>? generateProduct,
  }) async {
    await _baseService.put<bool>(
      endpoint: 'movement/$id',
      data: {
        'documentDate': documentDate.toUtc().toIso8601String(),
        'paymentMethod': paymentTypeId != null
            ? _paymentMethodMap[paymentTypeId]
            : null,
        'refMovement': refMov,
        'creditDays': creditDays ?? 0,
        'reason': reason,
        'reasonUpdate': reasonUpdate,
        'exchangeRate': exchangeRate,
        'folder': folder,
        'employeeId': employeeId,
        'personId': personId,
        'generateProduct': generateProduct,
        'details': details,
      },
      fromJson: (json) => json as bool,
    );
  }

  Future<Uint8List> getDetailMovPdf(
    int voucherTypeId, {
    DateTime? startDate,
    DateTime? endDate,
    String? paymentMethod,
    List<int>? customersId,
    List<int>? warehousesId,
  }) {
    return _baseService.getPdf(
      endpoint: 'movement/details/pdf/$voucherTypeId',
      queryParams: {
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
        if (customersId != null && customersId.isNotEmpty)
          'customerIds': customersId,
        if (warehousesId != null && warehousesId.isNotEmpty)
          'warehousesId': warehousesId,
        if (paymentMethod != null) 'paymentMethod': paymentMethod,
      },
    );
  }

  Future<Uint8List> getDetailMovFinishedProductPdf({
    DateTime? startDate,
    DateTime? endDate,
    List<int>? warehouseIds,
    List<int>? customersId,
    List<int>? productIds,
  }) {
    return _baseService.getPdf(
      endpoint: 'movement/details/finished-product/pdf',
      queryParams: {
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
        if (customersId != null && customersId.isNotEmpty)
          'customerIds': customersId,
        if (productIds != null && productIds.isNotEmpty)
          'productIds': productIds,
        if (warehouseIds != null && warehouseIds.isNotEmpty)
          'warehouseIds': warehouseIds,
      },
    );
  }

  Future<List<HistoricMovementModel>> getHistoricMovements(int movementId) {
    return _baseService.get<List<HistoricMovementModel>>(
      endpoint: 'movement/historic/list/$movementId',
      fromJson: (json) {
        return (json as List)
            .map(
              (e) => HistoricMovementModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      },
    );
  }

  Future<MovementByIdModel> getHistoricMovementById(
    String historicId,
    bool isActive,
  ) {
    return _baseService.get<MovementByIdModel>(
      endpoint: 'movement/historic/$historicId/$isActive',
      fromJson: (json) =>
          MovementByIdModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Uint8List> getMovHistoricPdf({
    int? voucherTypeId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _baseService.getPdf(
      endpoint: 'movement/historic/pdf',
      queryParams: {
        'voucherTypeId': ?voucherTypeId,
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      },
    );
  }
}
