import 'package:cofigril_app/models/dropdown_option_model.dart';
import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
import 'package:cofigril_app/pages/inventory/screens/generate_mov_header.dart';
import 'package:cofigril_app/pages/inventory/screens/generate_mov_items_table.dart';
import 'package:cofigril_app/pages/inventory/screens/generate_mov_widgets.dart';
import 'package:cofigril_app/models/mov_item_model.dart';
import 'package:cofigril_app/services/business/customer_service.dart';
import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/services/business/supplier_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/services/inventory/product_lot_service.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/services/inventory/voucher_type_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:flutter/material.dart';

class GenerateMovScreen extends StatefulWidget {
  const GenerateMovScreen({super.key});

  @override
  State<GenerateMovScreen> createState() => _GenerateMovScreenState();
}

class _GenerateMovScreenState extends State<GenerateMovScreen> {
  // ── Servicios ──────────────────────────────────────────────────────────
  final _movService = MovementService();
  final _voucherTypeService = VoucherTypeService();
  final _warehouseService = WarehouseLocationService();
  final _supplierService = SupplierService();
  final _customerService = CustomerService();
  final _employeeService = EmployeeService();
  final _productService = ProductService();
  final _unitMeasureService = UnitMeasureService();
  final _lotService = ProductLotService();

  // ── Controllers cabecera ──────────────────────────────────────────────
  final _numberController = TextEditingController();
  final _exchangeRateController = TextEditingController();
  final _invoiceNumberController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _creditDaysController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // ── Estado cabecera ────────────────────────────────────────────────────
  DateTime _date = DateTime.now();
  int? _voucherTypeId;
  int? _warehouseId;
  // ignore: unused_field — se usará en el submit
  int? _supplierId;
  // ignore: unused_field
  int? _customerId;
  // ignore: unused_field
  int? _employeeId;
  int? _paymentTypeId;
  VoucherTypeModel? _selectedVoucherType;
  bool _includePrices = false;

  // ── Listas para dropdowns ──────────────────────────────────────────────
  bool _isInitLoading = true;
  List<CofiDropdownItem> _voucherTypesList = [];
  List<VoucherTypeModel> _voucherTypes = [];
  List<CofiDropdownItem> _warehouses = [];
  List<CofiDropdownItem> _suppliers = [];
  List<CofiDropdownItem> _customers = [];
  List<CofiDropdownItem> _employees = [];
  List<CofiDropdownItem> _products = [];
  List<CofiDropdownItem> _unitMeasures = [];

  // ── Ítems ──────────────────────────────────────────────────────────────
  final List<MovItem> _items = [];

  static final _paymentOptions = [
    const CofiDropdownItem(id: 1, label: 'Al contado'),
    const CofiDropdownItem(id: 2, label: 'A crédito'),
  ];

  // ── Helpers de tipo de comprobante ─────────────────────────────────────
  bool get _isIncome =>
      _selectedVoucherType?.voucherCategory == VoucherCategoryEnum.income;
  bool get _isEgress =>
      _selectedVoucherType?.voucherCategory == VoucherCategoryEnum.egress;
  bool get _withDetails => _selectedVoucherType?.withDetails ?? false;
  bool get _showCostField => _isEgress || (_isIncome && _includePrices);

  // ── Ciclo de vida ──────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _getInitData();
    _items.add(MovItem());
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

  // ── Carga inicial ──────────────────────────────────────────────────────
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
            .map(
              (v) => CofiDropdownItem(id: v.id, label: '${v.code} - ${v.name}'),
            )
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

  // ── Carga dinámica de lotes/paquetes ───────────────────────────────────
  Future<void> _loadLots(int idx) async {
    final item = _items[idx];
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

  Future<void> _loadPackages(int idx) async {
    final item = _items[idx];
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

  // ── BUILD ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generar movimiento'),
        actions: [
          FilledButton.icon(
            onPressed: () {
              /* TODO: submit */
            },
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
            // ── Cabecera ────────────────────────────────────────────────
            SectionCard(
              title: 'Cabecera del movimiento',
              icon: Icons.receipt_long_outlined,
              child: MovHeaderForm(
                numberController: _numberController,
                exchangeRateController: _exchangeRateController,
                invoiceNumberController: _invoiceNumberController,
                descriptionController: _descriptionController,
                creditDaysController: _creditDaysController,
                date: _date,
                paymentTypeId: _paymentTypeId,
                isInitLoading: _isInitLoading,
                voucherTypesList: _voucherTypesList,
                warehouses: _warehouses,
                suppliers: _suppliers,
                customers: _customers,
                employees: _employees,
                paymentOptions: _paymentOptions,
                isIncome: _isIncome,
                isEgress: _isEgress,
                withDetails: _withDetails,
                onSelectDate: _selectDate,
                onVoucherTypeChanged: (v) {
                  setState(() {
                    _voucherTypeId = v;
                    _selectedVoucherType = v != null
                        ? _voucherTypes.firstWhere((t) => t.id == v)
                        : null;
                  });
                  _getNextNumber();
                },
                onWarehouseChanged: (v) => setState(() => _warehouseId = v),
                onSupplierChanged: (v) => setState(() => _supplierId = v),
                onCustomerChanged: (v) => setState(() => _customerId = v),
                onPaymentTypeChanged: (v) => setState(() => _paymentTypeId = v),
                onEmployeeChanged: (v) => setState(() => _employeeId = v),
              ),
            ),
            const SizedBox(height: 16),

            // ── Ítems ────────────────────────────────────────────────────
            MovItemsTable(
              items: _items,
              products: _products,
              unitMeasures: _unitMeasures,
              isInitLoading: _isInitLoading,
              isIncome: _isIncome,
              isEgress: _isEgress,
              showCostField: _showCostField,
              includePrices: _includePrices,
              warehouseId: _warehouseId,
              onAddItem: () => setState(() => _items.add(MovItem())),
              onIncludePricesChanged: (v) => setState(() => _includePrices = v),
              onRemoveItem: (idx) => setState(() {
                _items[idx].dispose();
                _items.removeAt(idx);
              }),
              onProductChanged: (idx, v) {
                setState(() {
                  final item = _items[idx];
                  item.productId = v;
                  item.lotId = null;
                  item.lotNumber = null;
                  item.lots = [];
                  item.packageId = null;
                  item.packages = [];
                });
                if (v != null) _loadLots(idx);
              },
              onLotChanged: (idx, v, label) {
                setState(() {
                  final item = _items[idx];
                  item.lotId = v;
                  item.lotNumber = label;
                  item.packageId = null;
                  item.packages = [];
                });
                if (v != null) _loadPackages(idx);
              },
              onPackageChanged: (idx, v) =>
                  setState(() => _items[idx].packageId = v),
              onUnitMeasureChanged: (idx, v) =>
                  setState(() => _items[idx].unitMeasureId = v),
              onLoadLots: _loadLots,
              onLoadPackages: _loadPackages,
              onLotCreated: (idx, item, newLot) {
                setState(() {
                  item.lots = [newLot, ...item.lots];
                  item.lotId = newLot.id;
                  item.lotNumber = newLot.label;
                  item.packageId = null;
                  item.packages = [];
                });
                _loadPackages(idx);
              },
              onPackageCreated: (idx, item, newPackage) {
                setState(() {
                  item.packages = [newPackage, ...item.packages];
                  item.packageId = newPackage.id;
                });
              },
              onItemChanged: () => setState(() {}),
            ),
          ],
        ),
      ),
    );
  }
}
