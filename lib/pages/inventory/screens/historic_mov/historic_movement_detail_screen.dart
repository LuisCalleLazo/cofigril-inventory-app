import 'package:cofigril_app/models/dropdown_option_model.dart';
import 'package:cofigril_app/models/inventory/mov_mode.dart';
import 'package:cofigril_app/models/inventory/movement_by_id_model.dart';
import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
import 'package:cofigril_app/models/inventory/warehouse_locations_list_model.dart';
import 'package:cofigril_app/pages/inventory/screens/historic_mov/historic_widgets.dart';
import 'package:cofigril_app/services/business/customer_service.dart';
import 'package:cofigril_app/services/business/supplier_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/services/inventory/voucher_type_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/tokens/app_spacing.dart';
import 'package:cofigril_app/utils/currency_formatter.dart';
import 'package:cofigril_app/utils/inventory_category.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Ficha de solo lectura de una versión del movimiento.
class HistoricMovementDetailScreen extends StatefulWidget {
  final HistoricVersion version;
  final int number;
  final String voucherType;

  const HistoricMovementDetailScreen({
    super.key,
    required this.version,
    required this.number,
    required this.voucherType,
  });

  @override
  State<HistoricMovementDetailScreen> createState() =>
      _HistoricMovementDetailScreenState();
}

class _HistoricMovementDetailScreenState
    extends State<HistoricMovementDetailScreen> {
  final _movementService = MovementService();
  final _voucherTypeService = VoucherTypeService();
  final _warehouseService = WarehouseLocationService();
  final _productService = ProductService();
  final _customerService = CustomerService();
  final _supplierService = SupplierService();
  final _unitMeasureService = UnitMeasureService();

  MovementByIdModel? _movement;
  VoucherTypeModel? _voucherTypeModel;
  WarehouseLocationsListModel? _warehouse;
  String? _personName;
  Map<int, String> _productNames = {};
  Map<int, String> _unitNames = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMovement();
  }

  Future<void> _loadMovement() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final movement = await _movementService.getHistoricMovementById(
        widget.version.data.historicId,
        widget.version.data.isActive,
      );
      final voucherTypes = await _voucherTypeService.getAll();
      VoucherTypeModel? voucherType;
      for (final item in voucherTypes) {
        if (item.id == movement.voucherTypeId) {
          voucherType = item;
          break;
        }
      }

      final warehouses = await _warehouseService.getListVoucherType(
        movement.voucherTypeId,
      );
      WarehouseLocationsListModel? warehouse;
      for (final item in warehouses) {
        if (item.id == movement.warehouseLocationId) {
          warehouse = item;
          break;
        }
      }

      final List<CofiDropdownItem> products = warehouse == null
          ? []
          : await _productService.getList(warehouse.category);
      final productNames = {
        for (final product in products) product.id: product.label,
      };

      String? personName;
      if (movement.personId != null) {
        if (voucherType?.voucherCategory == VoucherCategoryEnum.income) {
          final suppliers = await _supplierService.getList();
          personName = _findPersonName(suppliers, movement.personId!);
        } else if (voucherType?.voucherCategory == VoucherCategoryEnum.egress) {
          final customers = await _customerService.getList();
          personName = _findPersonName(customers, movement.personId!);
        }
      }

      final unitNames = await _loadUnitNames();

      if (!mounted) return;
      setState(() {
        _movement = movement;
        _voucherTypeModel = voucherType;
        _warehouse = warehouse;
        _personName = personName;
        _productNames = productNames;
        _unitNames = unitNames;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'Error al cargar el histórico: $error');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Las unidades son un dato accesorio: si fallan, la ficha se muestra igual.
  Future<Map<int, String>> _loadUnitNames() async {
    try {
      final units = await _unitMeasureService.getListAbbreviation();
      return {for (final unit in units) unit.id: unit.label};
    } catch (_) {
      return {};
    }
  }

  String? _findPersonName(List<DropdownOptionModel> people, int id) {
    for (final person in people) {
      if (person.id == id) return person.name;
    }
    return null;
  }

  String _formatDate(String value) {
    if (value.isEmpty) return '—';
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    return DateFormat('dd/MM/yyyy').format(date.toLocal());
  }

  String _formatNumber(double value) => NumberFormat('#,##0.##').format(value);

  String _paymentMethod(String? value) => switch (value) {
    'CONTADO' => 'Al contado',
    'CREDITO' => 'A crédito',
    _ => value?.isNotEmpty == true ? value! : '—',
  };

  String _productName(MovementDetailByIdModel detail) {
    if (detail.productId == 0) {
      return detail.description?.trim().isNotEmpty == true
          ? detail.description!.trim()
          : 'Repuesto';
    }
    return _productNames[detail.productId] ??
        detail.description ??
        'Producto ${detail.productId}';
  }

  String _unitMeasure(MovementDetailByIdModel detail) {
    final measures = detail.unitMeasures;
    if (measures != null && measures.isNotEmpty) {
      return measures
          .map(
            (measure) => measure.abbreviation.isNotEmpty
                ? measure.abbreviation
                : measure.name,
          )
          .where((measure) => measure.isNotEmpty)
          .join(' / ');
    }
    return _unitNames[detail.unitMeasureId] ?? '—';
  }

  double _detailTotal(MovementDetailByIdModel detail) =>
      detail.quantity * detail.amount;

  double get _totalAmount =>
      _movement?.details.fold<double>(0, (total, detail) {
        return total + _detailTotal(detail);
      }) ??
      0;

  double get _totalQuantity =>
      _movement?.details.fold<double>(0, (total, detail) {
        return total + detail.quantity;
      }) ??
      0;

  double get _totalGrossQuantity =>
      _movement?.details.fold<double>(0, (total, detail) {
        return total + (detail.quantityGross ?? 0);
      }) ??
      0;

  MovMode get _movMode {
    final code = _voucherTypeModel?.code;
    final category = _warehouse?.category;
    if (code == null || category == null) return MovMode.unknown;

    if (category == ProductCategoryEnum.waste) {
      return switch (_voucherTypeModel?.voucherCategory) {
        VoucherCategoryEnum.income => MovMode.wasteIn,
        VoucherCategoryEnum.egress => MovMode.wasteOut,
        _ => MovMode.unknown,
      };
    }

    if (code == 'TC' && category == ProductCategoryEnum.rawMaterial) {
      return MovMode.rawMaterialIn;
    }
    if (code == 'TO' && category == ProductCategoryEnum.rawMaterial) {
      return MovMode.rawMaterialOut;
    }
    if (code == 'TA' && category == ProductCategoryEnum.finishedProduct) {
      return MovMode.finishedProductOut;
    }
    if (code == 'TK' && category == ProductCategoryEnum.finishedProduct) {
      return MovMode.finishedProductSale;
    }
    if (code == 'TC' && category == ProductCategoryEnum.dyesAndAuxiliaries) {
      return MovMode.dyesIn;
    }
    if (code == 'TO' && category == ProductCategoryEnum.dyesAndAuxiliaries) {
      return MovMode.dyesOut;
    }
    if (code == 'TC' &&
        category == ProductCategoryEnum.sparePartsAndMaterials) {
      return MovMode.spareIn;
    }
    if (code == 'TO' &&
        category == ProductCategoryEnum.sparePartsAndMaterials) {
      return MovMode.spareOut;
    }
    return MovMode.unknown;
  }

  bool get _isIncome =>
      _voucherTypeModel?.voucherCategory == VoucherCategoryEnum.income;

  bool _showPrice(List<MovementDetailByIdModel> details) =>
      _movMode.hasCost || details.any((detail) => detail.amount != 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Versión ${widget.version.number}'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadMovement,
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? HistoricMessage(
              icon: Icons.error_outline,
              message: _errorMessage!,
              onRetry: _loadMovement,
            )
          : _movement == null
          ? const HistoricMessage(
              icon: Icons.search_off,
              message: 'No se encontró el histórico.',
            )
          : _buildMovement(_movement!),
    );
  }

  Widget _buildMovement(MovementByIdModel movement) {
    const gap = SizedBox(height: AppSpacing.base);
    final generated = movement.movementProduct;
    return HistoricPage(
      onRefresh: _loadMovement,
      children: [
        _buildHeader(movement),
        gap,
        HistoricCard(
          title: 'Datos del movimiento',
          icon: Icons.description_outlined,
          child: HistoricInfoGrid(items: _movementInfo(movement)),
        ),
        if (generated != null) ...[
          gap,
          HistoricCard(
            title: 'Producto generado',
            icon: Icons.precision_manufacturing_outlined,
            child: HistoricInfoGrid(
              items: [
                HistoricInfo(
                  Icons.inventory_2_outlined,
                  'Producto',
                  generated.productName,
                ),
                HistoricInfo(Icons.tag, 'Partida', generated.lotNumber),
                HistoricInfo(
                  Icons.scale_outlined,
                  'Cantidad',
                  _formatNumber(generated.quantity),
                ),
              ],
            ),
          ),
        ],
        gap,
        HistoricCard(
          title: 'Ítems del movimiento',
          icon: Icons.list_alt_outlined,
          trailing: HistoricPill(label: '${movement.details.length}'),
          child: movement.details.isEmpty
              ? const Text('Este movimiento no tiene ítems.')
              : LayoutBuilder(
                  builder: (context, constraints) => constraints.maxWidth < 1000
                      ? _buildItemCards(movement.details)
                      : _buildItemsTable(movement.details),
                ),
        ),
      ],
    );
  }

  // ── Cabecera ──────────────────────────────────────────────────────────────

  Widget _buildHeader(MovementByIdModel movement) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final version = widget.version;
    final eventColor = version.event.color(context);
    final code = _voucherTypeModel?.code;
    final user = version.user.trim();
    final reasonUpdate = movement.reasonUpdate?.trim() ?? '';
    final showPrice = _showPrice(movement.details);

    return HistoricCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${code == null ? '' : '$code · '}'
            '${movement.voucherType.isEmpty ? widget.voucherType : movement.voucherType}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          Text(
            'N° ${movement.number}',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              const HistoricPill(
                icon: Icons.lock_outline,
                label: 'Solo lectura',
              ),
              HistoricPill(
                icon: version.event.icon,
                label:
                    '${version.event.verb} ${formatHistoricDateTime(version.date)}'
                    '${user.isEmpty ? '' : ' · $user'}',
                color: eventColor,
              ),
              if (_voucherTypeModel != null)
                switch (_voucherTypeModel!.voucherCategory) {
                  VoucherCategoryEnum.income => const HistoricPill(
                    icon: Icons.south_west,
                    label: 'Ingreso',
                  ),
                  VoucherCategoryEnum.egress => const HistoricPill(
                    icon: Icons.north_east,
                    label: 'Salida',
                  ),
                  VoucherCategoryEnum.transfer => const HistoricPill(
                    icon: Icons.swap_horiz,
                    label: 'Traspaso',
                  ),
                },
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          HistoricGrid(
            minItemWidth: 130,
            maxColumns: 4,
            children: [
              _Metric(label: 'Ítems', value: '${movement.details.length}'),
              _Metric(
                label: 'Cantidad total',
                value: _formatNumber(_totalQuantity),
              ),
              if (_movMode == MovMode.rawMaterialIn)
                _Metric(
                  label: 'Cantidad bruta',
                  value: _formatNumber(_totalGrossQuantity),
                ),
              if (showPrice)
                _Metric(
                  label: 'Importe total',
                  value: CurrencyFormatter.format(_totalAmount),
                  highlight: true,
                ),
            ],
          ),
          if (reasonUpdate.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.base),
            HistoricNote(
              icon: Icons.format_quote,
              label: 'Motivo de actualización',
              text: reasonUpdate,
              color: HistoricEvent.updated.color(context),
            ),
          ],
        ],
      ),
    );
  }

  List<HistoricInfo> _movementInfo(MovementByIdModel movement) {
    final code = _voucherTypeModel?.code;
    final withDetails = _voucherTypeModel?.withDetails == true;
    final isSaleOrPurchase = const ['TK', 'TC'].contains(code);
    return [
      HistoricInfo(
        Icons.event_outlined,
        'Fecha del documento',
        _formatDate(movement.documentDate),
      ),
      HistoricInfo(
        Icons.warehouse_outlined,
        'Almacén',
        _warehouse?.name ?? 'Almacén ${movement.warehouseLocationId}',
      ),
      if (withDetails) ...[
        HistoricInfo(Icons.badge_outlined, 'Empleado', movement.employee),
        if (_isIncome || code == 'TK')
          HistoricInfo(
            _isIncome ? Icons.local_shipping_outlined : Icons.person_outline,
            _isIncome ? 'Proveedor' : 'Cliente',
            _personName ??
                (movement.personId == null
                    ? ''
                    : 'Persona ${movement.personId}'),
          ),
        HistoricInfo(Icons.receipt_outlined, switch (code) {
          'TC' => 'Nro. Factura',
          'TK' => 'Nro. Pedido',
          _ => 'Nro. Referencia',
        }, movement.refMovement ?? ''),
        if (isSaleOrPurchase)
          HistoricInfo(
            Icons.payments_outlined,
            'Forma de pago',
            _paymentMethod(movement.paymentMethod),
          ),
        if (isSaleOrPurchase && movement.paymentMethod == 'CREDITO')
          HistoricInfo(
            Icons.schedule,
            'Días crédito',
            '${movement.creditDays}',
          ),
      ],
      if (const ['TK', 'TA', 'TO'].contains(code))
        HistoricInfo(Icons.folder_outlined, 'Telonario', movement.folder ?? ''),
      HistoricInfo(
        Icons.currency_exchange,
        'T. Cambio',
        _formatNumber(movement.exchangeRate),
      ),
      HistoricInfo(Icons.notes, 'Descripción', movement.reason),
    ];
  }

  // ── Ítems ─────────────────────────────────────────────────────────────────

  /// Columnas descriptivas según el tipo de movimiento. Las comparten la tabla
  /// (pantallas anchas) y las tarjetas (teléfono).
  List<
    ({String key, String label, String Function(MovementDetailByIdModel) value})
  >
  get _attributes {
    final mode = _movMode;
    final category = _warehouse?.category;
    String orDash(String? value) =>
        value == null || value.trim().isEmpty ? '—' : value;
    return [
      if (mode.hasMachine)
        (key: 'machine', label: 'Máquina', value: (d) => orDash(d.machine)),
      if (category == ProductCategoryEnum.finishedProduct && _isIncome)
        (
          key: 'typeProcess',
          label: 'Tipo proceso',
          value: (d) => orDash(d.typeProcess),
        ),
      if (category == ProductCategoryEnum.waste)
        (key: 'quality', label: 'Calidad', value: (d) => orDash(d.quality)),
      if (mode.hasLot)
        (key: 'lot', label: 'Lote', value: (d) => orDash(d.lotNumber)),
      if (mode.hasPackage)
        (
          key: 'package',
          label: category == ProductCategoryEnum.rawMaterial
              ? 'Fardo'
              : 'Partida',
          value: (d) => orDash(d.packageNumber),
        ),
    ];
  }

  String get _priceLabel => _movMode.hasCost ? _movMode.costLabel : 'Precio';

  Widget _buildItemCards(List<MovementDetailByIdModel> details) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final showPrice = _showPrice(details);
    final showGross = _movMode == MovMode.rawMaterialIn;

    Widget pair(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, detail) in details.indexed) ...[
          if (index > 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.base),
              child: Divider(),
            ),
          Text(
            '${index + 1}. ${_productName(detail)}',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          HistoricGrid(
            minItemWidth: 120,
            maxColumns: 4,
            children: [
              for (final attribute in _attributes)
                pair(attribute.label, attribute.value(detail)),
              pair(
                'Cantidad',
                '${_formatNumber(detail.quantity)} ${_unitMeasure(detail).replaceAll('—', '')}'
                    .trim(),
              ),
              if (showGross)
                pair(
                  'Cant. Bruta',
                  detail.quantityGross == null
                      ? '—'
                      : _formatNumber(detail.quantityGross!),
                ),
              if (showPrice) ...[
                pair(_priceLabel, _formatNumber(detail.amount)),
                pair('Total', CurrencyFormatter.format(_detailTotal(detail))),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildItemsTable(List<MovementDetailByIdModel> details) {
    final showPrice = _showPrice(details);
    final rows = [
      for (var index = 0; index < details.length; index++)
        _HistoricItemRow(index: index, detail: details[index]),
      _HistoricItemRow(index: details.length),
    ];
    TextStyle? totalStyle(_HistoricItemRow row) =>
        row.isTotal ? const TextStyle(fontWeight: FontWeight.w700) : null;

    AsaTableColumn<_HistoricItemRow> column(
      String key,
      String label,
      String Function(MovementDetailByIdModel) value, {
      String total = '',
      bool numeric = false,
      double? width,
    }) => AsaTableColumn(
      width: width,
      key: key,
      label: label,
      align: numeric ? TextAlign.right : TextAlign.left,
      numeric: numeric,
      valueGetter: (row) => row.isTotal ? total : value(row.detail!),
      textStyleBuilder: totalStyle,
    );

    return AsaTable<_HistoricItemRow>(
      data: rows,
      idGetter: (row) => row.index,
      // La página ya tiene scroll: la tabla se muestra completa
      maxHeight: double.infinity,
      columns: [
        column(
          'product',
          'Producto / Repuesto',
          _productName,
          total: 'Totales',
          width: 260,
        ),
        for (final attribute in _attributes)
          column(attribute.key, attribute.label, attribute.value),
        column(
          'quantity',
          'Cantidad',
          (d) => _formatNumber(d.quantity),
          total: _formatNumber(_totalQuantity),
          numeric: true,
        ),
        if (_movMode == MovMode.rawMaterialIn)
          column(
            'quantityGross',
            'Cant. Bruta',
            (d) =>
                d.quantityGross == null ? '—' : _formatNumber(d.quantityGross!),
            total: _formatNumber(_totalGrossQuantity),
            numeric: true,
          ),
        column('unitMeasure', 'U.M.', _unitMeasure),
        if (showPrice) ...[
          column(
            'amount',
            _priceLabel,
            (d) => _formatNumber(d.amount),
            numeric: true,
          ),
          column(
            'total',
            'Total (Bs.)',
            (d) => _formatNumber(_detailTotal(d)),
            total: _formatNumber(_totalAmount),
            numeric: true,
          ),
        ],
      ],
    );
  }
}

/// Fila de la tabla de ítems; sin [detail] es la fila de totales.
class _HistoricItemRow {
  final int index;
  final MovementDetailByIdModel? detail;

  const _HistoricItemRow({required this.index, this.detail});

  bool get isTotal => detail == null;
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _Metric({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final foreground = highlight ? cs.onPrimaryContainer : cs.onSurface;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: highlight ? cs.primaryContainer : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: foreground),
          ),
          // Alto fijo: un importe largo se encoge sin achicar el recuadro
          SizedBox(
            height: 32,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
