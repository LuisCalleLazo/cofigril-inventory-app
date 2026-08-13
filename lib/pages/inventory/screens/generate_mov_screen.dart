import 'package:cofigril_app/models/dropdown_option_model.dart';
import 'package:cofigril_app/models/inventory/product_lot_model.dart';
import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
import 'package:cofigril_app/pages/inventory/dialog/create_product_lot_dialog.dart';
import 'package:cofigril_app/pages/inventory/dialog/create_product_package_dialog.dart';
import 'package:cofigril_app/services/business/customer_service.dart';
import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/services/business/supplier_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/services/inventory/product_lot_service.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/services/inventory/voucher_type_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Modelo interno de cada ítem del movimiento
// ─────────────────────────────────────────────────────────────────────────────
class _MovItem {
  // Valores seleccionados
  int? productId;
  int? lotId;
  String? lotNumber; // para pasar al dialog de paquete
  int? packageId;
  int? unitMeasureId;

  // Listas cargadas dinámicamente por ítem
  List<CofiDropdownItem> lots = [];
  List<CofiDropdownItem> packages = [];

  // Controllers de texto
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController costController = TextEditingController();

  bool lotsLoading = false;
  bool packagesLoading = false;

  _MovItem();

  double get quantity =>
      double.tryParse(quantityController.text.replaceAll(',', '.')) ?? 0;

  double get cost =>
      double.tryParse(costController.text.replaceAll(',', '.')) ?? 0;

  double get total => quantity * cost;

  void dispose() {
    quantityController.dispose();
    costController.dispose();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pantalla principal
// ─────────────────────────────────────────────────────────────────────────────
class GenerateMovScreen extends StatefulWidget {
  const GenerateMovScreen({super.key});

  @override
  State<GenerateMovScreen> createState() => _GenerateMovScreenState();
}

class _GenerateMovScreenState extends State<GenerateMovScreen> {
  // Servicios
  final MovementService _movService = MovementService();
  final VoucherTypeService _voucherTypeService = VoucherTypeService();
  final WarehouseLocationService _warehouseService = WarehouseLocationService();
  final SupplierService _supplierService = SupplierService();
  final CustomerService _customerService = CustomerService();
  final EmployeeService _employeeService = EmployeeService();
  final ProductService _productService = ProductService();
  final UnitMeasureService _unitMeasureService = UnitMeasureService();
  final ProductLotService _lotService = ProductLotService();

  // Controllers cabecera
  final _numberController = TextEditingController();
  final _exchangeRateController = TextEditingController();
  final _invoiceNumberController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _creditDaysController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Estado cabecera
  DateTime _date = DateTime.now();
  int? _voucherTypeId;
  int? _warehouseId;
  // ignore: unused_field — se usará en el submit
  int? _supplierId;
  // ignore: unused_field
  int? _customerId;
  // ignore: unused_field
  int? _employeeId;
  int? _paymentTypeId; // 1=contado 2=crédito
  VoucherTypeModel? _selectedVoucherType;
  bool _includePrices = false; // control global para incluir precios/costos en ingresos

  // Listas para dropdowns cabecera
  bool _isInitLoading = true;
  List<CofiDropdownItem> _voucherTypesList = [];
  List<VoucherTypeModel> _voucherTypes = [];
  List<CofiDropdownItem> _warehouses = [];
  List<CofiDropdownItem> _suppliers = [];
  List<CofiDropdownItem> _customers = [];
  List<CofiDropdownItem> _employees = [];
  List<CofiDropdownItem> _products = [];
  List<CofiDropdownItem> _unitMeasures = [];

  // Ítems del movimiento
  final List<_MovItem> _items = [];

  static final List<CofiDropdownItem> _paymentOptions = [
    const CofiDropdownItem(id: 1, label: 'Al contado'),
    const CofiDropdownItem(id: 2, label: 'A crédito'),
  ];

  // ── Helpers de estado del tipo de comprobante ──────────────────────────────
  bool get _isIncome =>
      _selectedVoucherType?.voucherCategory == VoucherCategoryEnum.income;
  bool get _isEgress =>
      _selectedVoucherType?.voucherCategory == VoucherCategoryEnum.egress;
  bool get _isTransfer =>
      _selectedVoucherType?.voucherCategory == VoucherCategoryEnum.transfer;
  bool get _withDetails => _selectedVoucherType?.withDetails ?? false;
  bool get _showCostColumn => !_isTransfer;
  bool get _showCostField => _isEgress || (_isIncome && _includePrices);

  @override
  void initState() {
    super.initState();
    _getInitData();
    _items.add(_MovItem());
  }

  @override
  void dispose() {
    _numberController.dispose();
    _exchangeRateController.dispose();
    _invoiceNumberController.dispose();
    _descriptionController.dispose();
    _creditDaysController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  // ── Carga inicial ─────────────────────────────────────────────────────────
  Future<void> _getInitData() async {
    try {
      final results = await Future.wait([
        _movService.getExchangeRate(),
        _voucherTypeService.getAll(),
        _warehouseService.getList(),
        _supplierService.getList(),
        _customerService.getList(),
        _employeeService.getList(null),
        _productService.getList(),
        _unitMeasureService.getListAbbreviation(),
      ]);

      if (!mounted) return;
      setState(() {
        _exchangeRateController.text = (results[0] as double).toString();
        _voucherTypes = results[1] as List<VoucherTypeModel>;
        _voucherTypesList = _voucherTypes
            .map((v) => CofiDropdownItem(
                  id: v.id,
                  label: '${v.code} - ${v.name}',
                ))
            .toList();
        _warehouses = results[2] as List<CofiDropdownItem>;
        
        final supplierList = results[3] as List<DropdownOptionModel>;
        _suppliers = supplierList
            .map((s) => CofiDropdownItem(id: s.id, label: s.name))
            .toList();

        final customerList = results[4] as List<DropdownOptionModel>;
        _customers = customerList
            .map((c) => CofiDropdownItem(id: c.id, label: c.name))
            .toList();

        _employees = results[5] as List<CofiDropdownItem>;
        _products = results[6] as List<CofiDropdownItem>;
        _unitMeasures = results[7] as List<CofiDropdownItem>;
        _isInitLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isInitLoading = false);
      debugPrint('Error cargando datos: $e');
    }
  }

  Future<void> _getNextNumber() async {
    if (_voucherTypeId == null) {
      _numberController.clear();
      return;
    }
    try {
      final next = await _movService.getNextNumber(_voucherTypeId!);
      if (mounted) setState(() => _numberController.text = next.toString());
    } catch (_) {}
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _date && mounted) {
      setState(() => _date = picked);
    }
  }

  // ── Carga dinámica de lotes ────────────────────────────────────────────────
  Future<void> _loadLots(int itemIndex) async {
    final item = _items[itemIndex];
    if (item.productId == null) return;

    setState(() => item.lotsLoading = true);
    try {
      final lots = await _lotService.getListByProduct(item.productId!);
      if (mounted) {
        setState(() {
          item.lots = lots;
          item.lotsLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => item.lotsLoading = false);
    }
  }

  Future<void> _loadPackages(int itemIndex) async {
    final item = _items[itemIndex];
    if (item.lotId == null) return;

    setState(() => item.packagesLoading = true);
    try {
      final packages = await _lotService.getPackageListByLot(item.lotId!);
      if (mounted) {
        setState(() {
          item.packages = packages;
          item.packagesLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => item.packagesLoading = false);
    }
  }

  // ── Dialog: crear lote ────────────────────────────────────────────────────
  Future<void> _openCreateLotDialog(int itemIndex) async {
    final item = _items[itemIndex];
    if (item.productId == null || item.unitMeasureId == null ||
        _warehouseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selecciona producto, unidad de medida y almacén primero.',
          ),
        ),
      );
      return;
    }

    final result = await showDialog<ProductLotModel>(
      context: context,
      builder: (_) => CreateProductLotDialog(
        productId: item.productId!,
        unitMeasureId: item.unitMeasureId!,
        warehouseLocationId: _warehouseId!,
      ),
    );

    if (result != null && mounted) {
      // Agregar el nuevo lote al dropdown y seleccionarlo
      final newItem = CofiDropdownItem(
        id: result.id,
        label: result.lotNumber,
      );
      setState(() {
        item.lots = [newItem, ...item.lots];
        item.lotId = result.id;
        item.lotNumber = result.lotNumber;
        item.packageId = null;
        item.packages = [];
      });
      await _loadPackages(itemIndex);
    }
  }

  // ── Dialog: crear paquete ────────────────────────────────────────────────
  Future<void> _openCreatePackageDialog(int itemIndex) async {
    final item = _items[itemIndex];
    if (item.lotId == null || item.lotNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un lote primero.')),
      );
      return;
    }

    final result = await showDialog<ProductPackageModel>(
      context: context,
      builder: (_) => CreateProductPackageDialog(
        productLotId: item.lotId!,
        lotNumber: item.lotNumber!,
      ),
    );

    if (result != null && mounted) {
      final newItem = CofiDropdownItem(
        id: result.id,
        label: result.packageNumber,
      );
      setState(() {
        item.packages = [newItem, ...item.packages];
        item.packageId = result.id;
      });
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generar movimiento'),
        actions: [
          FilledButton.icon(
            onPressed: () {/* TODO: submit */},
            icon: const Icon(Icons.save_outlined, size: 18),
            label: const Text('Registrar'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Cabecera obligatoria ────────────────────────────────────
            _SectionCard(
              title: 'Cabecera del movimiento',
              icon: Icons.receipt_long_outlined,
              child: Column(
                children: [
                  _buildHeaderRow1(),
                  if (_withDetails) ...[
                    const SizedBox(height: 14),
                    _buildHeaderDetailsRow(),
                  ],
                  const SizedBox(height: 14),
                  CofiTextInput(
                    controller: _descriptionController,
                    labelText: 'Descripción',
                    hintText: 'Observaciones o descripción del movimiento...',
                    prefixIcon: Icons.notes_outlined,
                    maxLines: 2,
                    minLines: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Ítems ─────────────────────────────────────────────────
            _SectionCard(
              title: 'Ítems del movimiento',
              icon: Icons.list_alt_outlined,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isIncome) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: _includePrices,
                          onChanged: (v) =>
                              setState(() => _includePrices = v ?? false),
                        ),
                        Text(
                          'Incluir precios',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                  ],
                  TextButton.icon(
                    onPressed: () => setState(() => _items.add(_MovItem())),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Agregar ítem'),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Encabezado de columnas
                  _buildItemsHeader(colorScheme, theme),
                  const Divider(height: 1),
                  // Filas de ítems
                  ...List.generate(_items.length, (i) {
                    return Column(
                      children: [
                        _buildItemRow(i, colorScheme, theme),
                        if (i < _items.length - 1)
                          Divider(
                            height: 1,
                            color: colorScheme.outlineVariant,
                          ),
                      ],
                    );
                  }),
                  // Total general
                  if (_showCostColumn && _showCostField) _buildTotalFooter(colorScheme, theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Fila 1 de cabecera: Número | Tipo | Almacén | T.Cambio | Fecha
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildHeaderRow1() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Número
        SizedBox(
          width: 110,
          child: CofiTextInput(
            controller: _numberController,
            labelText: 'Número',
            keyboardType: TextInputType.number,
            readOnly: true,
          ),
        ),
        const SizedBox(width: 12),
        // Tipo de movimiento
        Expanded(
          flex: 2,
          child: CofiDropdownInput(
            isLoading: _isInitLoading,
            items: _voucherTypesList,
            label: 'Tipo de movimiento *',
            onChanged: (v) {
              setState(() {
                _voucherTypeId = v;
                _selectedVoucherType = v != null
                    ? _voucherTypes.firstWhere((t) => t.id == v)
                    : null;
              });
              _getNextNumber();
            },
          ),
        ),
        const SizedBox(width: 12),
        // Almacén
        Expanded(
          flex: 2,
          child: CofiDropdownInput(
            isLoading: _isInitLoading,
            items: _warehouses,
            label: 'Almacén *',
            onChanged: (v) => setState(() => _warehouseId = v),
          ),
        ),
        const SizedBox(width: 12),
        // Tipo de cambio
        SizedBox(
          width: 130,
          child: CofiTextInput(
            controller: _exchangeRateController,
            labelText: 'T. Cambio',
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Fecha
        SizedBox(
          width: 150,
          child: InkWell(
            onTap: _selectDate,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Fecha',
                prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest
                    .withValues(alpha: 0.4),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              child: Text(
                '${_date.day.toString().padLeft(2, '0')}/'
                '${_date.month.toString().padLeft(2, '0')}/'
                '${_date.year}',
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Fila 2 de cabecera: campos condicionales según tipo
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildHeaderDetailsRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Proveedor (ingreso) o Cliente (egreso)
        if (_isIncome) ...[
          Expanded(
            flex: 2,
            child: CofiDropdownInput(
              isLoading: _isInitLoading,
              items: _suppliers,
              label: 'Proveedor',
              prefixIcon: Icons.store_outlined,
              onChanged: (v) => setState(() => _supplierId = v),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CofiTextInput(
              controller: _invoiceNumberController,
              labelText: 'Nro. Factura',
              prefixIcon: Icons.receipt_outlined,
            ),
          ),
        ] else if (_isEgress) ...[
          Expanded(
            flex: 2,
            child: CofiDropdownInput(
              isLoading: _isInitLoading,
              items: _customers,
              label: 'Cliente',
              prefixIcon: Icons.person_outline,
              onChanged: (v) => setState(() => _customerId = v),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CofiTextInput(
              controller: _invoiceNumberController,
              labelText: 'Nro. Documento',
              prefixIcon: Icons.receipt_outlined,
            ),
          ),
        ],
        if (_isIncome || _isEgress) ...[
          const SizedBox(width: 12),
          // Contado / Crédito
          Expanded(
            child: CofiDropdownInput(
              items: _paymentOptions,
              label: 'Forma de pago',
              prefixIcon: Icons.payments_outlined,
              onChanged: (v) => setState(() => _paymentTypeId = v),
            ),
          ),
          const SizedBox(width: 12),
          // Días de crédito (visible si crédito seleccionado)
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _paymentTypeId == 2
                ? Row(
                    children: [
                      SizedBox(
                        width: 130,
                        child: CofiTextInput(
                          controller: _creditDaysController,
                          labelText: 'Días crédito',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          prefixIcon: Icons.calendar_month_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
          // Vendedor
          Expanded(
            child: CofiDropdownInput(
              isLoading: _isInitLoading,
              items: _employees,
              label: 'Vendedor',
              prefixIcon: Icons.badge_outlined,
              onChanged: (v) => setState(() => _employeeId = v),
            ),
          ),
        ],
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Encabezado de columnas de ítems
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildItemsHeader(ColorScheme cs, ThemeData theme) {
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: cs.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    return Container(
      color: cs.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text('Producto', style: labelStyle)),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: Text('Lote', style: labelStyle)),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: Text('Bulto / Partida', style: labelStyle)),
          const SizedBox(width: 8),
          Expanded(flex: 1, child: Text('U.M.', style: labelStyle)),
          const SizedBox(width: 8),
          Expanded(flex: 1, child: Text('Cantidad', style: labelStyle)),
          if (_showCostColumn && _showCostField) ...[
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: Text(
                _isIncome ? 'Costo' : 'Precio',
                style: labelStyle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(flex: 1, child: Text('Total', style: labelStyle)),
          ],
          const SizedBox(width: 40), // espacio botón eliminar
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Fila de un ítem
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildItemRow(int idx, ColorScheme cs, ThemeData theme) {
    final item = _items[idx];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Producto ──────────────────────────────────────────────────
          Expanded(
            flex: 3,
            child: CofiDropdownInput(
              isLoading: _isInitLoading,
              items: _products,
              label: 'Producto',
              onChanged: (v) {
                setState(() {
                  item.productId = v;
                  item.lotId = null;
                  item.lotNumber = null;
                  item.lots = [];
                  item.packageId = null;
                  item.packages = [];
                });
                if (v != null) _loadLots(idx);
              },
            ),
          ),
          const SizedBox(width: 8),

          // ── Lote + botón crear ─────────────────────────────────────
          Expanded(
            flex: 2,
            child: _DropdownWithAction(
              tooltip: 'Crear lote',
              onAction: () => _openCreateLotDialog(idx),
              enabled: item.productId != null,
              child: CofiDropdownInput(
                isLoading: item.lotsLoading,
                items: item.lots,
                label: 'Lote',
                enabled: item.productId != null,
                initialValue: item.lotId,
                onChanged: (v) {
                  final selected = item.lots.firstWhere(
                    (l) => l.id == v,
                    orElse: () => CofiDropdownItem(id: v ?? 0, label: ''),
                  );
                  setState(() {
                    item.lotId = v;
                    item.lotNumber = selected.label;
                    item.packageId = null;
                    item.packages = [];
                  });
                  if (v != null) _loadPackages(idx);
                },
              ),
            ),
          ),
          const SizedBox(width: 8),

          // ── Bulto/Partida + botón crear ────────────────────────────
          Expanded(
            flex: 2,
            child: _DropdownWithAction(
              tooltip: 'Crear bulto',
              onAction: () => _openCreatePackageDialog(idx),
              enabled: item.lotId != null,
              child: CofiDropdownInput(
                isLoading: item.packagesLoading,
                items: item.packages,
                label: 'Bulto / Partida',
                enabled: item.lotId != null,
                initialValue: item.packageId,
                onChanged: (v) => setState(() => item.packageId = v),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // ── Unidad de medida ──────────────────────────────────────
          Expanded(
            flex: 1,
            child: CofiDropdownInput(
              isLoading: _isInitLoading,
              items: _unitMeasures,
              label: 'U.M.',
              onChanged: (v) => setState(() => item.unitMeasureId = v),
            ),
          ),
          const SizedBox(width: 8),

          // ── Cantidad (solo enteros cuando hay UM seleccionada) ─────
          Expanded(
            flex: 1,
            child: CofiTextInput(
              controller: item.quantityController,
              labelText: 'Cantidad',
              keyboardType: TextInputType.number,
              enabled: item.unitMeasureId != null,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              validator: (v) => item.unitMeasureId != null
                  ? CofiValidators.required(v)
                  : null,
            ),
          ),

          // ── Costo / Precio (solo ingreso o egreso) ─────────────────
          if (_showCostColumn && _showCostField) ...[
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: CofiTextInput(
                controller: item.costController,
                labelText: _isIncome ? 'Costo' : 'Precio',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'[0-9.,]'),
                  ),
                ],
                onChanged: (_) => setState(() {}),
                validator: (v) => CofiValidators.compose(v, [
                  CofiValidators.required,
                  CofiValidators.numeric,
                ]),
              ),
            ),
            const SizedBox(width: 8),

            // ── Total calculado ────────────────────────────────────
            Expanded(
              flex: 1,
              child: item.total > 0
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: cs.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        item.total.toStringAsFixed(2),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: cs.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : Text(
                      '—',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
            ),
          ],

          // ── Botón eliminar fila ────────────────────────────────────
          SizedBox(
            width: 40,
            child: IconButton(
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.remove_circle_outline,
                  size: 20, color: cs.error),
              tooltip: 'Eliminar ítem',
              onPressed: _items.length > 1
                  ? () => setState(() {
                        _items[idx].dispose();
                        _items.removeAt(idx);
                      })
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Pie con total general
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTotalFooter(ColorScheme cs, ThemeData theme) {
    final grandTotal = _items.fold<double>(
      0,
      (sum, item) => sum + item.total,
    );
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'Total general:',
            style: theme.textTheme.titleSmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            grandTotal.toStringAsFixed(2),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget auxiliar: Dropdown + botón "+" al lado
// ─────────────────────────────────────────────────────────────────────────────
class _DropdownWithAction extends StatelessWidget {
  final Widget child;
  final String tooltip;
  final VoidCallback onAction;
  final bool enabled;

  const _DropdownWithAction({
    required this.child,
    required this.tooltip,
    required this.onAction,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(child: child),
        const SizedBox(width: 4),
        SizedBox(
          width: 32,
          height: 32,
          child: Tooltip(
            message: tooltip,
            child: IconButton.filledTonal(
              style: IconButton.styleFrom(
                minimumSize: const Size(32, 32),
                padding: EdgeInsets.zero,
                backgroundColor: enabled
                    ? cs.secondaryContainer
                    : cs.surfaceContainerHighest,
              ),
              icon: Icon(Icons.add, size: 16,
                  color: enabled ? cs.onSecondaryContainer : cs.outlineVariant),
              onPressed: enabled ? onAction : null,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget auxiliar: tarjeta con título de sección
// ─────────────────────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header de sección
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(
                bottom: BorderSide(color: cs.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: cs.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
                if (trailing != null) ...[
                  const Spacer(),
                  trailing!,
                ],
              ],
            ),
          ),
          // Contenido
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }
}
