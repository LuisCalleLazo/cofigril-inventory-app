import 'package:cofigril_app/models/dropdown_option_model.dart';
import 'package:cofigril_app/models/inventory/mov_mode.dart';
import 'package:cofigril_app/models/inventory/movement_by_id_model.dart';
import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
import 'package:cofigril_app/models/inventory/warehouse_locations_list_model.dart';
import 'package:cofigril_app/pages/inventory/screens/generate_mov/generate_mov_widgets.dart';
import 'package:cofigril_app/services/business/customer_service.dart';
import 'package:cofigril_app/services/business/supplier_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/voucher_type_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/utils/inventory_category.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HistoricMovementDetailScreen extends StatefulWidget {
  final String historicId;
  final bool isActive;
  final int number;
  final String voucherType;

  const HistoricMovementDetailScreen({
    super.key,
    required this.historicId,
    required this.isActive,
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

  MovementByIdModel? _movement;
  VoucherTypeModel? _voucherTypeModel;
  WarehouseLocationsListModel? _warehouse;
  String? _personName;
  Map<int, String> _productNames = {};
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
        widget.historicId,
        widget.isActive,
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

      if (!mounted) return;
      setState(() {
        _movement = movement;
        _voucherTypeModel = voucherType;
        _warehouse = warehouse;
        _personName = personName;
        _productNames = productNames;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'Error al cargar el histórico: $error');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
    return detail.unitMeasureId > 0 ? 'Unidad ${detail.unitMeasureId}' : '—';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Histórico del movimiento Nro ${widget.number} - ${widget.voucherType}',
        ),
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
          ? _buildError()
          : _movement == null
          ? const Center(child: Text('No se encontró el histórico.'))
          : _buildMovement(_movement!),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loadMovement,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovement(MovementByIdModel movement) {
    final code = _voucherTypeModel?.code;
    final personLabel =
        _voucherTypeModel?.voucherCategory == VoucherCategoryEnum.income
        ? 'Proveedor'
        : 'Cliente';
    final personValue =
        _personName ??
        (movement.personId == null ? '—' : 'Persona ${movement.personId}');
    final fieldWidth = (MediaQuery.sizeOf(context).width - 80)
        .clamp(180.0, 360.0)
        .toDouble();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          title: 'Cabecera del movimiento',
          icon: Icons.receipt_long_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _readOnlyField('Número', '${movement.number}', fieldWidth),
                  _readOnlyField(
                    'Tipo de movimiento',
                    '${code == null ? '' : '$code - '}${movement.voucherType.isEmpty ? widget.voucherType : movement.voucherType}',
                    fieldWidth,
                  ),
                  _readOnlyField(
                    'Almacén',
                    _warehouse?.name ??
                        'Almacén ${movement.warehouseLocationId}',
                    fieldWidth,
                  ),
                  if (const ['TK', 'TA', 'TO'].contains(code))
                    _readOnlyField(
                      'Telonario',
                      movement.folder?.isNotEmpty == true
                          ? movement.folder!
                          : '—',
                      fieldWidth,
                    ),
                  _readOnlyField(
                    'T. Cambio',
                    _formatNumber(movement.exchangeRate),
                    fieldWidth,
                  ),
                  _readOnlyField(
                    'Fecha',
                    _formatDate(movement.documentDate),
                    fieldWidth,
                  ),
                ],
              ),
              if (_voucherTypeModel?.withDetails == true) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _readOnlyField('Empleado', movement.employee, fieldWidth),
                    if (_voucherTypeModel?.voucherCategory ==
                            VoucherCategoryEnum.income ||
                        code == 'TK')
                      _readOnlyField(personLabel, personValue, fieldWidth),
                    _readOnlyField(
                      switch (code) {
                        'TC' => 'Nro. Factura',
                        'TK' => 'Nro. Pedido',
                        _ => 'Nro. Referencia',
                      },
                      movement.refMovement ?? '—',
                      fieldWidth,
                    ),
                    if (const ['TK', 'TC'].contains(code))
                      _readOnlyField(
                        'Forma de pago',
                        _paymentMethod(movement.paymentMethod),
                        fieldWidth,
                      ),
                    if (const ['TK', 'TC'].contains(code) &&
                        movement.paymentMethod == 'CREDITO')
                      _readOnlyField(
                        'Días crédito',
                        '${movement.creditDays}',
                        fieldWidth,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              _readOnlyField('Descripción', movement.reason, fieldWidth),
              if (movement.reasonUpdate?.isNotEmpty == true) ...[
                const SizedBox(height: 12),
                _readOnlyField(
                  'Motivo de actualización',
                  movement.reasonUpdate!,
                  fieldWidth,
                ),
              ],
              if (movement.movementProduct != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _readOnlyField(
                      'Producto generado',
                      movement.movementProduct!.productName,
                      fieldWidth,
                    ),
                    _readOnlyField(
                      'Partida generada',
                      movement.movementProduct!.lotNumber,
                      fieldWidth,
                    ),
                    _readOnlyField(
                      'Cantidad generada',
                      _formatNumber(movement.movementProduct!.quantity),
                      fieldWidth,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Ítems del movimiento',
          icon: Icons.list_alt_outlined,
          child: movement.details.isEmpty
              ? const Text('Este movimiento no tiene ítems.')
              : _buildItemsTable(movement.details),
        ),
      ],
    );
  }

  Widget _buildItemsTable(List<MovementDetailByIdModel> details) {
    final mode = _movMode;
    final showTypeProcess =
        _warehouse?.category == ProductCategoryEnum.finishedProduct &&
        _voucherTypeModel?.voucherCategory == VoucherCategoryEnum.income;
    final showQuality = _warehouse?.category == ProductCategoryEnum.waste;
    final packageLabel = mode == MovMode.rawMaterialIn
        ? 'Fardo'
        : mode.packageLabelIsPartida
        ? 'Partida'
        : 'Bulto / Partida';
    final showPrice =
        mode.hasCost || details.any((detail) => detail.amount != 0);
    final priceLabel = mode.hasCost ? mode.costLabel : 'Precio';
    final rows = [
      for (var index = 0; index < details.length; index++)
        _HistoricItemRow(index: index, detail: details[index]),
      _HistoricItemRow(index: details.length, isTotal: true),
    ];
    TextStyle? totalStyle(_HistoricItemRow row) =>
        row.isTotal ? const TextStyle(fontWeight: FontWeight.w700) : null;

    return AsaTable<_HistoricItemRow>(
      data: rows,
      idGetter: (row) => row.index,
      maxHeight: MediaQuery.sizeOf(context).height * 0.45,
      emptyWidget: const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Este movimiento no tiene ítems.'),
      ),
      columns: [
        AsaTableColumn(
          key: 'product',
          label: 'Producto / Repuesto',
          valueGetter: (row) =>
              row.isTotal ? 'Totales:' : _productName(row.detail!),
          textStyleBuilder: totalStyle,
        ),
        if (mode.hasMachine)
          AsaTableColumn(
            key: 'machine',
            label: 'Máquina',
            valueGetter: (row) => row.isTotal ? '' : row.detail!.machine ?? '—',
            textStyleBuilder: totalStyle,
          ),
        if (showTypeProcess)
          AsaTableColumn(
            key: 'typeProcess',
            label: 'Tipo proceso',
            valueGetter: (row) =>
                row.isTotal ? '' : row.detail!.typeProcess ?? '—',
            textStyleBuilder: totalStyle,
          ),
        if (showQuality)
          AsaTableColumn(
            key: 'quality',
            label: 'Calidad',
            valueGetter: (row) => row.isTotal ? '' : row.detail!.quality ?? '—',
            textStyleBuilder: totalStyle,
          ),
        if (mode.hasLot)
          AsaTableColumn(
            key: 'lot',
            label: 'Lote',
            valueGetter: (row) => row.isTotal
                ? ''
                : row.detail!.lotNumber.isEmpty
                ? '—'
                : row.detail!.lotNumber,
            textStyleBuilder: totalStyle,
          ),
        if (mode.hasPackage)
          AsaTableColumn(
            key: 'package',
            label: packageLabel,
            valueGetter: (row) => row.isTotal
                ? ''
                : row.detail!.packageNumber.isEmpty
                ? '—'
                : row.detail!.packageNumber,
            textStyleBuilder: totalStyle,
          ),
        AsaTableColumn(
          key: 'quantity',
          label: 'Cantidad',
          align: TextAlign.right,
          numeric: true,
          valueGetter: (row) => row.isTotal
              ? _formatNumber(_totalQuantity)
              : _formatNumber(row.detail!.quantity),
          textStyleBuilder: totalStyle,
        ),
        if (mode == MovMode.rawMaterialIn)
          AsaTableColumn(
            key: 'quantityGross',
            label: 'Cant. Bruta',
            align: TextAlign.right,
            numeric: true,
            valueGetter: (row) => row.isTotal
                ? _formatNumber(_totalGrossQuantity)
                : row.detail!.quantityGross == null
                ? '—'
                : _formatNumber(row.detail!.quantityGross!),
            textStyleBuilder: totalStyle,
          ),
        AsaTableColumn(
          key: 'unitMeasure',
          label: 'U.M.',
          valueGetter: (row) => row.isTotal ? '' : _unitMeasure(row.detail!),
          textStyleBuilder: totalStyle,
        ),
        if (showPrice)
          AsaTableColumn(
            key: 'amount',
            label: priceLabel,
            align: TextAlign.right,
            numeric: true,
            valueGetter: (row) =>
                row.isTotal ? '' : _formatNumber(row.detail!.amount),
            textStyleBuilder: totalStyle,
          ),
        if (showPrice)
          AsaTableColumn(
            key: 'total',
            label: 'Total',
            align: TextAlign.right,
            numeric: true,
            valueGetter: (row) => row.isTotal
                ? _formatNumber(_totalAmount)
                : _formatNumber(_detailTotal(row.detail!)),
            textStyleBuilder: totalStyle,
          ),
      ],
    );
  }

  Widget _readOnlyField(String label, String value, double width) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: width,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        child: SelectableText(value.isEmpty ? '—' : value),
      ),
    );
  }
}

class _HistoricItemRow {
  final int index;
  final MovementDetailByIdModel? detail;
  final bool isTotal;

  const _HistoricItemRow({
    required this.index,
    this.detail,
    this.isTotal = false,
  });
}
