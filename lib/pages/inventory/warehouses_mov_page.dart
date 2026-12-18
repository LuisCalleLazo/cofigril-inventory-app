import 'dart:async';
import 'package:cofigril_app/models/inventory/movement_model.dart';
import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
import 'package:cofigril_app/models/paged_result.dart';
import 'package:cofigril_app/pages/inventory/screens/historic_mov/historic_mov_screen.dart';
import 'package:cofigril_app/pages/inventory/screens/update_mov/update_mov_screen.dart';
import 'package:cofigril_app/services/business/customer_service.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_service.dart';
import 'package:cofigril_app/utils/inventory_category.dart';
import 'package:cofigril_app/widgets/button/cofi_action_outline_button.dart';
import 'package:intl/intl.dart';
import './screens/generate_mov/generate_mov_screen.dart';
import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/services/inventory/voucher_type_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/dialog/pdf_filter_viewer_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_multi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_object_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_object_dropdown_input.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

const _movementCategories = [
  CofiDropdownItem(id: 0, label: 'PRODUCTO TERMINADO'),
  CofiDropdownItem(id: 1, label: 'MATERIA PRIMA'),
  CofiDropdownItem(id: 2, label: 'DESPERDICIO'),
  CofiDropdownItem(id: 3, label: 'REPUESTOS Y MATERIALES'),
  CofiDropdownItem(id: 4, label: 'COLORES Y AUXILIARES'),
];

/// Acciones del menú de más opciones (usado en el header compacto de móvil).
enum _MovAction { detailMov, detailFinishedProduct, historic }

class WarehousesMovPage extends StatefulWidget {
  static String name = 'warehouse_mov_page';

  const WarehousesMovPage({super.key});

  @override
  State<WarehousesMovPage> createState() => _WarehousesMovPageState();
}

class _WarehousesMovPageState extends State<WarehousesMovPage> {
  // ── Breakpoints del bloque de filtros (según el ANCHO DISPONIBLE) ────────
  static const double _kFourColumnsMin = 1000; // 4 filtros en una fila
  static const double _kTwoColumnsMin = 620; // 2 filtros por fila
  static const double _kFilterSpacing = 10;
  static const double _kFieldHeight = 48;

  // ── Breakpoint móvil (misma lógica que products_page) ────────────────────
  static const double _narrowBreakpoint = 900; // < 900 -> móvil/compacto

  // Keys para conservar el estado de cada filtro al cambiar de layout
  // (ej. al girar la tablet o redimensionar la ventana).
  final List<GlobalKey> _filterKeys = List.generate(7, (_) => GlobalKey());

  bool _showFilters = false; // solo aplica en móvil

  // ── Servicios ────────────────────────────────────────────────────────────
  final _movementService = MovementService();
  final _employeeService = EmployeeService();
  final _warehouseService = WarehouseService();
  final _voucherTypeService = VoucherTypeService();
  final _unitMeasureService = UnitMeasureService();
  final _customerService = CustomerService();
  final _productService = ProductService();

  List<CofiDropdownItem> _unitMeasures = [];

  // ── Estado de la lista ───────────────────────────────────────────────────
  PagedResult<MovementModel>? _movementPage;
  bool _isLoading = true;

  // ── Filtros ──────────────────────────────────────────────────────────────
  final _searchController = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;
  int? _selectedEmployeeId;
  ProductCategoryEnum? _selectedCategory;
  int _currentPage = 1;
  int _pageSize = 10;
  String? _orderBy;
  String? _orderDirection;
  int _movementRequestId = 0;
  int _selectedVoucherId = 1;
  int? _selectedWarehouseId = 1;
  List<CofiDropdownItem> _employees = [];
  List<CofiDropdownItem> _warehouses = [];
  List<VoucherTypeModel> _voucherTypes = [];
  bool _employeesLoading = true;
  bool _warehousesLoading = true;
  bool _voucherTypesLoading = true;
  bool? _selectedIsActive = true;

  final WarehouseLocationService _warehouseLocationService =
      WarehouseLocationService();
  List<CofiDropdownItem> _warehouseLocations = [];
  bool _loadingWarehouses = true;
  Timer? _debounce;

  List<CofiDropdownItem> _customers = [];
  bool _loadingCustomers = true;

  List<CofiDropdownItem> _products = [];
  bool _loadingProducts = true;

  List<MovementModel> get _movements => _movementPage?.items ?? const [];

  // ── Ciclo de vida ────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _loadUnitMeasures();
    _loadMovements();
    _loadVoucherTypes();
    _loadWarehouses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // ── Carga de empleados ───────────────────────────────────────────────────
  Future<void> _loadEmployees() async {
    try {
      final list = await _employeeService.getList(null);
      if (mounted) setState(() => _employees = list);
    } finally {
      if (mounted) setState(() => _employeesLoading = false);
    }
  }

  Future<void> _loadProducts() async {
    try {
      final list = await _productService.getList(
        ProductCategoryEnum.finishedProduct,
      );
      if (mounted) setState(() => _products = list);
    } finally {
      if (mounted) setState(() => _loadingProducts = false);
    }
  }

  Future<void> _loadWarehouses() async {
    try {
      final list = await _warehouseService.getList();
      if (mounted) setState(() => _warehouses = list);
    } finally {
      if (mounted) setState(() => _warehousesLoading = false);
    }
  }

  Future<void> _loadWarehouseLocations() async {
    try {
      final list = await _warehouseLocationService.getList();
      if (mounted) setState(() => _warehouseLocations = list);
    } finally {
      if (mounted) setState(() => _loadingWarehouses = false);
    }
  }

  Future<void> _loadCustomers() async {
    try {
      final list = await _customerService.getList();

      if (!mounted) return;

      setState(() {
        _customers = list.map((customer) {
          return CofiDropdownItem(id: customer.id, label: customer.name);
        }).toList();
      });
    } finally {
      if (mounted) {
        setState(() => _loadingCustomers = false);
      }
    }
  }

  Future<void> _loadVoucherTypes() async {
    try {
      final list = await _voucherTypeService.getAll();
      if (mounted) setState(() => _voucherTypes = list);
    } finally {
      if (mounted) setState(() => _voucherTypesLoading = false);
    }
  }

  // ── Carga de unidades de medida ──────────────────────────────────────────
  Future<void> _loadUnitMeasures() async {
    try {
      final list = await _unitMeasureService.getList();
      if (mounted) setState(() => _unitMeasures = list);
    } catch (_) {}
  }

  // ── Carga de movimientos (con filtros) ───────────────────────────────────
  Future<void> _loadMovements({bool resetPage = false}) async {
    if (!mounted) return;
    final requestId = ++_movementRequestId;
    setState(() {
      if (resetPage) _currentPage = 1;
      _isLoading = true;
    });
    try {
      final result = await _movementService.getMovements(
        search: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        from: _fromDate,
        to: _toDate,
        employeeId: _selectedEmployeeId,
        voucherTypeId: _selectedVoucherId,
        warehouseId: _selectedWarehouseId,
        category: _selectedCategory,
        isActive: _selectedIsActive,
        page: _currentPage,
        pageSize: _pageSize,
        orderBy: _orderBy,
        orderDirection: _orderDirection,
      );
      if (!mounted || requestId != _movementRequestId) return;
      if (result.totalPages > 0 && result.page > result.totalPages) {
        setState(() => _currentPage = result.totalPages);
        await _loadMovements();
        return;
      }
      setState(() {
        _movementPage = result;
        _currentPage = result.page;
        _pageSize = result.pageSize;
      });
    } catch (_) {
    } finally {
      if (mounted && requestId == _movementRequestId) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onMovementSort(String column, bool ascending) {
    const sortableColumns = {
      'documentdate',
      'number',
      'quantity',
      'totalamount',
      'employee',
    };
    if (!sortableColumns.contains(column)) return;

    setState(() {
      _orderBy = column;
      _orderDirection = ascending ? 'asc' : 'desc';
      _currentPage = 1;
    });
    _loadMovements(resetPage: true);
  }

  void _goToPage(int page) {
    setState(() => _currentPage = page);
    _loadMovements();
  }

  void _changePageSize(int pageSize) {
    setState(() {
      _pageSize = pageSize;
      _currentPage = 1;
    });
    _loadMovements();
  }

  // ── Debounce para el campo de búsqueda ───────────────────────────────────
  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 500),
      () => _loadMovements(resetPage: true),
    );
  }

  void _onVoucherTypeChanged(VoucherTypeModel voucherType) {
    setState(() {
      _selectedVoucherId = voucherType.id;
    });
  }

  // ── Selector de rango de fechas (un solo control) ────────────────────────
  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: (_fromDate != null && _toDate != null)
          ? DateTimeRange(start: _fromDate!, end: _toDate!)
          : DateTimeRange(start: now, end: now),
      helpText: 'Rango de fechas',
      saveText: 'Aplicar',
    );
    if (picked == null) return;
    setState(() {
      _fromDate = picked.start;
      _toDate = picked.end;
    });
    _loadMovements(resetPage: true);
  }

  void _clearDateRange() {
    setState(() {
      _fromDate = null;
      _toDate = null;
    });
    _loadMovements(resetPage: true);
  }

  String _fmtDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }

  String get _dateRangeText {
    if (_fromDate == null || _toDate == null) return '';
    return '${_fmtDate(_fromDate!)}  –  ${_fmtDate(_toDate!)}';
  }

  // ── Transición reutilizable (slide desde la derecha) ─────────────────────
  Route<bool> _slideRoute(Widget screen) {
    return PageRouteBuilder<bool>(
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeInOut));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }

  void _showMovementDetails(BuildContext context) async {
    Set<int> selectedWarehouses = {};
    Set<int> selectedCustomers = {};
    DateTimeRange? dateRange;
    int selectedVoucher = _selectedVoucherId;
    int? selectedMethodPay;
    await _loadWarehouseLocations();
    await _loadCustomers();
    final items = CofiObjectDropdownItem.fromObjectList<VoucherTypeModel>(
      _voucherTypes,
      idSelector: (p) => p.id,
      labelSelector: (p) => "${p.code} - ${p.name}",
      subtitleSelector: (p) => p.voucherCategory == VoucherCategoryEnum.income
          ? "INGRESO"
          : "SALIDA",
    );
    PdfFilterViewerDialog.show(
      context,
      title: 'Detalle Movimientos',
      fileName: 'detalle_movimientos.pdf',
      filterChild: StatefulBuilder(
        builder: (context, setFilterState) {
          final theme = Theme.of(context);
          final cs = theme.colorScheme;

          String dateText = 'Todas las fechas';
          if (dateRange != null) {
            final start = DateFormat('dd/MM/yyyy').format(dateRange!.start);
            final end = DateFormat('dd/MM/yyyy').format(dateRange!.end);
            dateText = '$start - $end';
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CofiObjectDropdownInput<VoucherTypeModel>(
                items: items,
                initialValue: items.isNotEmpty ? items.first : null,
                label: 'Tipo de movimiento *',
                isLoading: _voucherTypesLoading,
                onChanged: (item) {
                  selectedVoucher = item!.object.id;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Rango de fechas',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              CofiMultiDropdownInput(
                items: _customers,
                label: 'Clientes',
                isLoading: _loadingCustomers,
                hint: 'Todos los clientes',
                prefixIcon: Icons.person,
                initialValue: selectedCustomers,
                onChanged: (val) {
                  setFilterState(() => selectedCustomers = val ?? {});
                },
              ),
              const SizedBox(height: 20),
              CofiMultiDropdownInput(
                items: _warehouseLocations,
                label: 'Almacenes',
                isLoading: _loadingWarehouses,
                hint: 'Todos los almacenes',
                prefixIcon: Icons.warehouse_outlined,
                initialValue: selectedWarehouses,
                onChanged: (val) {
                  setFilterState(() => selectedWarehouses = val ?? {});
                },
              ),

              const SizedBox(height: 16),
              CofiDropdownInput(
                items: [
                  CofiDropdownItem(id: 1, label: "CONTADO"),
                  CofiDropdownItem(id: 2, label: "CREDITO"),
                ],
                label: 'CONTADO/CREDITO',
                onChanged: (val) {
                  selectedMethodPay = val ?? 1;
                },
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(now.year - 10),
                    lastDate: DateTime(now.year + 2),
                    initialDateRange: dateRange,
                  );
                  if (picked != null) {
                    setFilterState(() => dateRange = picked);
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: InputDecorator(
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.date_range_outlined, size: 20),
                    suffixIcon: dateRange != null
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              setFilterState(() => dateRange = null);
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(dateText),
                ),
              ),
            ],
          );
        },
      ),
      onGeneratePdf: () async {
        return await _movementService.getDetailMovPdf(
          selectedVoucher,
          warehousesId: selectedWarehouses.isEmpty
              ? null
              : selectedWarehouses.toList(),
          startDate: dateRange?.start,
          customersId: selectedCustomers.isEmpty
              ? null
              : selectedCustomers.toList(),
          paymentMethod: selectedMethodPay == null
              ? null
              : selectedMethodPay == 1
              ? "CONTADO"
              : "CREDITO",
          endDate: dateRange?.end,
        );
      },
    );
  }

  void _showMovementDetailsFinishedProduct(BuildContext context) async {
    Set<int> selectedWarehouses = {};
    Set<int> selectedCustomers = {};
    Set<int> selectedProducts = {};
    DateTimeRange? dateRange;
    await _loadWarehouses();
    await _loadCustomers();
    await _loadProducts();
    PdfFilterViewerDialog.show(
      context,
      title: 'Detalle Movimientos Producto Terminado',
      fileName: 'detalle_movimientos_producto_terminado.pdf',
      filterChild: StatefulBuilder(
        builder: (context, setFilterState) {
          final theme = Theme.of(context);
          final cs = theme.colorScheme;

          String dateText = 'Todas las fechas';
          if (dateRange != null) {
            final start = DateFormat('dd/MM/yyyy').format(dateRange!.start);
            final end = DateFormat('dd/MM/yyyy').format(dateRange!.end);
            dateText = '$start - $end';
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CofiMultiDropdownInput(
                items: _warehouses,
                label: 'Almacenes',
                isLoading: _warehousesLoading,
                hint: 'Todos los almacenes',
                prefixIcon: Icons.warehouse_outlined,
                initialValue: selectedWarehouses,
                onChanged: (val) {
                  setFilterState(() => selectedWarehouses = val ?? {});
                },
              ),
              const SizedBox(height: 20),
              CofiMultiDropdownInput(
                items: _customers,
                label: 'Clientes',
                isLoading: _loadingCustomers,
                hint: 'Todos los clientes',
                prefixIcon: Icons.person,
                initialValue: selectedCustomers,
                onChanged: (val) {
                  setFilterState(() => selectedCustomers = val ?? {});
                },
              ),

              const SizedBox(height: 20),
              CofiMultiDropdownInput(
                items: _products,
                label: 'Producto Terminado',
                isLoading: _loadingProducts,
                hint: 'Todos los productos terminados',
                prefixIcon: Icons.warehouse_outlined,
                initialValue: selectedProducts,
                onChanged: (val) {
                  setFilterState(() => selectedProducts = val ?? {});
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Rango de fechas',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(now.year - 10),
                    lastDate: DateTime(now.year + 2),
                    initialDateRange: dateRange,
                  );
                  if (picked != null) {
                    setFilterState(() => dateRange = picked);
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: InputDecorator(
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.date_range_outlined, size: 20),
                    suffixIcon: dateRange != null
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              setFilterState(() => dateRange = null);
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(dateText),
                ),
              ),
            ],
          );
        },
      ),
      onGeneratePdf: () async {
        return await _movementService.getDetailMovFinishedProductPdf(
          startDate: dateRange?.start,
          endDate: dateRange?.end,
          customersId: selectedCustomers.isEmpty
              ? null
              : selectedCustomers.toList(),
          warehouseIds: selectedWarehouses.isEmpty
              ? null
              : selectedWarehouses.toList(),
          productIds: selectedProducts.isEmpty
              ? null
              : selectedProducts.toList(),
        );
      },
    );
  }

  void _showMovementHistoric(BuildContext context) async {
    DateTimeRange? dateRange;

    int? selectedVoucher;
    final items = CofiObjectDropdownItem.fromObjectList<VoucherTypeModel>(
      _voucherTypes,
      idSelector: (p) => p.id,
      labelSelector: (p) => "${p.code} - ${p.name}",
      subtitleSelector: (p) => p.voucherCategory == VoucherCategoryEnum.income
          ? "INGRESO"
          : "SALIDA",
    );
    PdfFilterViewerDialog.show(
      context,
      title: 'Movimientos Historicos',
      fileName: 'movimientos_historicos.pdf',
      filterChild: StatefulBuilder(
        builder: (context, setFilterState) {
          final theme = Theme.of(context);
          final cs = theme.colorScheme;

          String dateText = 'Todas las fechas';
          if (dateRange != null) {
            final start = DateFormat('dd/MM/yyyy').format(dateRange!.start);
            final end = DateFormat('dd/MM/yyyy').format(dateRange!.end);
            dateText = '$start - $end';
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CofiObjectDropdownInput<VoucherTypeModel>(
                items: items,
                label: 'Tipo de movimiento *',
                isLoading: _voucherTypesLoading,
                onChanged: (item) {
                  setFilterState(() {
                    selectedVoucher = item?.object.id;
                  });
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Rango de fechas',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(now.year - 10),
                    lastDate: DateTime(now.year + 2),
                    initialDateRange: dateRange,
                  );
                  if (picked != null) {
                    setFilterState(() => dateRange = picked);
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: InputDecorator(
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.date_range_outlined, size: 20),
                    suffixIcon: dateRange != null
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              setFilterState(() => dateRange = null);
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(dateText),
                ),
              ),
            ],
          );
        },
      ),
      onGeneratePdf: () async {
        return await _movementService.getMovHistoricPdf(
          voucherTypeId: selectedVoucher,
          startDate: dateRange?.start,
          endDate: dateRange?.end,
        );
      },
    );
  }

  // ── UI ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final columns = <AsaTableColumn<MovementModel>>[
      AsaTableColumn(
        key: 'number',
        label: 'Número',
        align: TextAlign.center,
        valueGetter: (p) => p.number.toString(),
        sortValue: (p) => p.number,
      ),
      AsaTableColumn(
        key: 'warehouse',
        label: 'Almacen',
        align: TextAlign.center,
        valueGetter: (p) => p.warehouse,
      ),
      AsaTableColumn(
        key: 'voucherType',
        label: 'Tipo de documento',
        align: TextAlign.center,
        valueGetter: (p) => p.voucherType,
      ),
      AsaTableColumn(
        key: 'documentdate',
        label: 'Fecha de documento',
        align: TextAlign.center,
        valueGetter: (p) => p.documentDate,
        sortValue: (p) => p.documentDate,
      ),
      AsaTableColumn(
        key: 'employee',
        label: 'Empleado encargado',
        align: TextAlign.center,
        valueGetter: (p) => p.employee,
        sortValue: (p) => p.employee,
      ),
      AsaTableColumn(
        key: 'quantity',
        label: 'Cantidad [ KG / GRS ]',
        align: TextAlign.center,
        valueGetter: (p) => p.quantity.toString(),
        sortValue: (p) => p.quantity,
      ),
      if (_selectedVoucherId != 1)
        AsaTableColumn(
          key: 'totalamount',
          label: 'Monto total [Bs]',
          align: TextAlign.center,
          valueGetter: (p) => p.totalAmount.toString(),
          sortValue: (p) => p.totalAmount,
        ),
      AsaTableColumn(
        key: 'isActice',
        label: 'Activo',
        align: TextAlign.center,
        valueGetter: (p) => p.isActive ? 'Activo' : 'Eliminado',
        backgroundColorGetter: (p) => p.isActive ? Colors.green : Colors.red,
      ),
    ];
    final sortColumnIndex = _orderBy == null
        ? null
        : columns.indexWhere((column) => column.key == _orderBy);

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: ListView(
        children: [
          // ── Barra de filtros ──────────────────────────────────────────
          _buildFilterBar(cs),
          const SizedBox(height: 20),

          // ── Tabla ─────────────────────────────────────────────────────
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : AsaPaginatedTable<MovementModel>(
                  data: _movements,
                  idGetter: (p) => p.id,
                  columns: columns,
                  maxHeight: MediaQuery.sizeOf(context).height * 0.6,
                  rowsPerPageOptions: const [10, 25, 50, 100],
                  currentPage: _movementPage?.page ?? _currentPage,
                  pageSize: _movementPage?.pageSize ?? _pageSize,
                  totalRecords: _movementPage?.totalRecords ?? 0,
                  totalPages: _movementPage?.totalPages ?? 0,
                  hasPreviousPage: _movementPage?.hasPreviousPage ?? false,
                  hasNextPage: _movementPage?.hasNextPage ?? false,
                  onPageChanged: _goToPage,
                  onPageSizeChanged: _changePageSize,
                  sortColumnIndex:
                      sortColumnIndex != null && sortColumnIndex >= 0
                      ? sortColumnIndex
                      : null,
                  sortAscending: _orderDirection != 'desc',
                  onSort: (columnIndex, ascending) {
                    _onMovementSort(columns[columnIndex].key, ascending);
                  },
                  actions: [
                    AsaTableAction(
                      label: 'Ver Documento',
                      icon: Icons.picture_as_pdf,
                      color: Colors.orange,
                      enabled: (p) => p.isActive,
                      onPressed: (p) async {
                        // Si aún no se cargaron las unidades, cargar ahora
                        if (_unitMeasures.isEmpty) {
                          await _loadUnitMeasures();
                        }
                        if (!context.mounted) return;

                        Set<int> selectedUnits = {};
                        // Capturamos la lista en este momento (ya cargada)
                        final unitItems = List.of(_unitMeasures);

                        PdfFilterViewerDialog.show(
                          context,
                          title: 'Movimiento N° ${p.number}',
                          fileName: 'movimiento_${p.number}.pdf',
                          visualizeButtonText: 'Generar PDF',
                          filterChild: StatefulBuilder(
                            builder: (ctx, setFilterState) {
                              return CofiMultiDropdownInput(
                                items: unitItems,
                                label: 'Unidades de medida',
                                hint: 'Todas las unidades',
                                prefixIcon: Icons.straighten_outlined,
                                initialValue: selectedUnits,
                                onChanged: (val) {
                                  setFilterState(
                                    () => selectedUnits = val ?? {},
                                  );
                                },
                              );
                            },
                          ),
                          onGeneratePdf: () async {
                            return await _movementService.getPdf(
                              p.id,
                              unitMeasures: selectedUnits.isEmpty
                                  ? null
                                  : selectedUnits.toList(),
                            );
                          },
                        );
                      },
                    ),
                    AsaTableAction(
                      label: 'Eliminar',
                      icon: Icons.delete,
                      enabled: (p) => p.isActive,
                      color: Colors.red,
                      onPressed: (p) async {
                        final deleted = await CofiDialog.confirmAsync(
                          context,
                          subtitle: "Se eliminara el documento: ${p.number}",
                          confirmText: 'Eliminar',
                          onConfirm: () => _movementService.delete(p.id),
                        );

                        if (deleted) await _loadMovements();
                      },
                    ),

                    AsaTableAction(
                      label: 'Editar',
                      icon: Icons.edit,
                      enabled: (p) => p.isActive,
                      color: Colors.blueAccent,
                      onPressed: (p) async {
                        final result = await Navigator.of(context).push<bool>(
                          _slideRoute(
                            UpdateMovScreen(
                              movementId: p.id,
                              number: p.number,
                              voucherType: p.voucherType,
                            ),
                          ),
                        );
                        if (result == true) {
                          _loadMovements();
                        }
                      },
                    ),
                    AsaTableAction(
                      label: 'Ver historicos',
                      icon: Icons.history,
                      onPressed: (p) async {
                        final result = await Navigator.of(context).push<bool>(
                          _slideRoute(
                            HistoricMovScreen(
                              movementId: p.id,
                              number: p.number,
                              voucherType: p.voucherType,
                            ),
                          ),
                        );
                        if (result == true) {
                          _loadMovements();
                        }
                      },
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  // ── Barra de filtros responsive ──────────────────────────────────────────
  //
  // Mobile (_narrowBreakpoint): búsqueda + botón filtro (abre panel colapsable
  // con AnimatedSize) + botón agregar + más acciones en PopupMenu.
  // Tablet / Escritorio: filtros en cuadrícula (4 / 2 / 1 columnas) y acciones
  // en una fila (o Wrap si no entran).
  //
  // Se usa el ancho REAL disponible (constraints.maxWidth).
  Widget _buildFilterBar(ColorScheme cs) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        // ── Mobile: búsqueda + botones al lado (misma fila) ─────
        if (width < _narrowBreakpoint) {
          final activeCount = _activeFiltersCount;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: KeyedSubtree(
                      key: _filterKeys[0],
                      child: _searchField(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filledTonal(
                    tooltip: _showFilters
                        ? 'Ocultar filtros'
                        : 'Mostrar filtros',
                    onPressed: () =>
                        setState(() => _showFilters = !_showFilters),
                    icon: Badge(
                      isLabelVisible: activeCount > 0,
                      label: Text('$activeCount'),
                      child: Icon(
                        _showFilters
                            ? Icons.filter_list_off
                            : Icons.filter_list,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(
                    tooltip: 'Agregar',
                    icon: const Icon(Icons.add),
                    onPressed: () async {
                      final result = await Navigator.of(
                        context,
                      ).push<bool>(_slideRoute(const GenerateMovScreen()));
                      if (result == true) {
                        _loadMovements(resetPage: true);
                      }
                    },
                  ),
                  const SizedBox(width: 6),
                  PopupMenuButton<_MovAction>(
                    tooltip: 'Más acciones',
                    icon: const Icon(Icons.more_vert),
                    onSelected: (action) => _runMovAction(context, action),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: _MovAction.detailMov,
                        child: ListTile(
                          leading: Icon(Icons.picture_as_pdf),
                          title: Text('Detalle Mov.'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: _MovAction.detailFinishedProduct,
                        child: ListTile(
                          leading: Icon(Icons.picture_as_pdf),
                          title: Text('Producto Term.'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: _MovAction.historic,
                        child: ListTile(
                          leading: Icon(Icons.history),
                          title: Text('Historicos'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Panel de filtros colapsable (mantiene estado al ocultarse)
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: Visibility(
                  visible: _showFilters,
                  maintainState: true,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: _buildFiltersGrid(width, columns: 1, cs: cs),
                  ),
                ),
              ),
            ],
          );
        }

        // ── Tablet / Escritorio ───────────────────────────────────────────
        final columns = width >= _kFourColumnsMin
            ? 4
            : width >= _kTwoColumnsMin
            ? 2
            : 1;
        final itemWidth = (width - _kFilterSpacing * (columns - 1)) / columns;

        final filters = <Widget>[
          _voucherTypeDropdown(),
          _warehouseDropdown(),
          _categoryDropdown(),
          _dateRangeChip(cs),
          _employeeDropdown(),
          _isActiveDropdown(),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: _searchField()),
                const SizedBox(width: _kFilterSpacing),
                _addButton(),
                const SizedBox(width: _kFilterSpacing),
                _addReportDetailMov(),
                const SizedBox(width: _kFilterSpacing),
                _addReportDetailMovFinishedProduct(),
                const SizedBox(width: _kFilterSpacing),
                _addReportMovementHistoric(),
              ],
            ),
            const SizedBox(height: _kFilterSpacing),
            Wrap(
              spacing: _kFilterSpacing,
              runSpacing: _kFilterSpacing,
              children: [
                for (final f in filters)
                  SizedBox(width: itemWidth, child: f),
              ],
            ),
          ],
        );
      },
    );
  }

  // ── Acciones de reporte para móvil ───────────────────────────────────────
  void _runMovAction(BuildContext context, _MovAction action) {
    switch (action) {
      case _MovAction.detailMov:
        _showMovementDetails(context);
      case _MovAction.detailFinishedProduct:
        _showMovementDetailsFinishedProduct(context);
      case _MovAction.historic:
        _showMovementHistoric(context);
    }
  }

  int get _activeFiltersCount => [
    _selectedEmployeeId != null,
    _selectedCategory != null,
    _selectedIsActive != null,
    _selectedVoucherId != 1,
    _fromDate != null,
  ].where((active) => active).length;

  /// Grilla de filtros: reparte el ancho disponible en N columnas iguales.
  Widget _buildFiltersGrid(
    double width, {
    required int columns,
    required ColorScheme cs,
  }) {
    const spacing = 12.0;
    final itemWidth = ((width - spacing * (columns - 1)) / columns)
        .floorToDouble();

    final filters = <Widget>[
      _voucherTypeDropdown(),
      _warehouseDropdown(),
      _categoryDropdown(),
      _dateRangeChip(cs),
      _employeeDropdown(),
      _isActiveDropdown(),
    ];

    return Wrap(
      spacing: spacing,
      runSpacing: 10,
      children: [
        for (final f in filters) SizedBox(width: itemWidth, child: f),
      ],
    );
  }

  Widget _isActiveDropdown() {
    // Mapeo: 1 -> true, 2 -> false, 3 -> null (todos)
    final items = const [
      CofiDropdownItem(id: 1, label: 'Activos'),
      CofiDropdownItem(id: 2, label: 'Eliminados'),
      CofiDropdownItem(id: 3, label: 'Todos'),
    ];

    final initialId = _selectedIsActive == null
        ? 3
        : (_selectedIsActive! ? 1 : 2);

    return CofiDropdownInput(
      items: items,
      label: 'Estado',
      initialValue: initialId,
      prefixIcon: Icons.toggle_on_outlined,
      showClearButton: false,
      onChanged: (v) {
        setState(() {
          _selectedIsActive = switch (v) {
            1 => true,
            2 => false,
            _ => null,
          };
        });
        _loadMovements(resetPage: true);
      },
    );
  }

  // ── Sub-widgets de filtros ───────────────────────────────────────────────
  Widget _searchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Buscar movimiento...',
        prefixIcon: const Icon(Icons.search, size: 20),
        isDense: true,
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, size: 18),
                onPressed: () {
                  _searchController.clear();
                  _loadMovements(resetPage: true);
                },
              )
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      onChanged: (v) {
        setState(() {}); // refresca el botón de limpiar
        _onSearchChanged(v);
      },
    );
  }

  Widget _voucherTypeDropdown() {
    final items = CofiObjectDropdownItem.fromObjectList<VoucherTypeModel>(
      _voucherTypes,
      idSelector: (p) => p.id,
      labelSelector: (p) => "${p.code} - ${p.name}",
      subtitleSelector: (p) => p.voucherCategory == VoucherCategoryEnum.income
          ? "INGRESO"
          : "SALIDA",
    );

    return CofiObjectDropdownInput<VoucherTypeModel>(
      items: items,
      label: 'Tipo de movimiento *',
      initialValue: items.isNotEmpty ? items.first : null,
      isLoading: _voucherTypesLoading,
      onChanged: (item) {
        _onVoucherTypeChanged(item!.object);
        _loadMovements(resetPage: true);
      },
    );
  }

  Widget _dateRangeChip(ColorScheme cs) {
    return _DateRangeFilter(
      label: 'Rango de fechas',
      value: _dateRangeText,
      height: _kFieldHeight,
      onTap: _pickDateRange,
      onClear: _fromDate != null ? _clearDateRange : null,
      cs: cs,
    );
  }

  Widget _employeeDropdown() {
    return CofiDropdownInput(
      isLoading: _employeesLoading,
      items: _employees,
      label: 'Empleado',
      prefixIcon: Icons.person_outline,
      showClearButton: true,
      onChanged: (v) {
        setState(() => _selectedEmployeeId = v);
        _loadMovements(resetPage: true);
      },
    );
  }

  Widget _warehouseDropdown() {
    return CofiDropdownInput(
      isLoading: _warehousesLoading,
      items: _warehouses,
      label: 'Almacen',
      initialValue: 1,
      prefixIcon: Icons.warehouse,
      showClearButton: true,
      onChanged: (v) {
        setState(() => _selectedWarehouseId = v);
        _loadMovements(resetPage: true);
      },
    );
  }

  Widget _categoryDropdown() {
    return CofiDropdownInput(
      items: _movementCategories,
      label: 'Categoría',
      prefixIcon: Icons.category_outlined,
      onChanged: (value) {
        setState(() {
          _selectedCategory = value == null
              ? null
              : ProductCategoryEnum.values[value];
        });
        _loadMovements(resetPage: true);
      },
    );
  }

  Widget _addButton() {
    return CofiActionButton(
      icon: Icons.add,
      text: 'Agregar',
      onPressed: () async {
        final result = await Navigator.of(
          context,
        ).push<bool>(_slideRoute(const GenerateMovScreen()));
        if (result == true) {
          _loadMovements(resetPage: true);
        }
      },
    );
  }

  Widget _addReportDetailMov() {
    return CofiActionOutlineButton(
      icon: Icons.picture_as_pdf,
      text: 'Detalle Mov.',
      onPressed: () => _showMovementDetails(context),
    );
  }

  Widget _addReportDetailMovFinishedProduct() {
    return CofiActionOutlineButton(
      icon: Icons.picture_as_pdf,
      text: 'Producto Term.',
      onPressed: () => _showMovementDetailsFinishedProduct(context),
    );
  }

  Widget _addReportMovementHistoric() {
    return CofiActionOutlineButton(
      icon: Icons.history,
      text: 'Historicos',
      onPressed: () => _showMovementHistoric(context),
    );
  }
}

// ── Filtro de rango de fechas (un solo control, alto uniforme) ───────────────
class _DateRangeFilter extends StatelessWidget {
  final String label;
  final String value;
  final double height;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final ColorScheme cs;

  const _DateRangeFilter({
    required this.label,
    required this.value,
    required this.height,
    required this.onTap,
    required this.cs,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value.isNotEmpty;
    final fg = hasValue ? cs.primary : cs.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: hasValue
                ? cs.primary.withValues(alpha: 0.6)
                : cs.outline.withValues(alpha: 0.5),
            width: hasValue ? 1.4 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: hasValue ? cs.primary.withValues(alpha: 0.07) : cs.surface,
        ),
        child: Row(
          children: [
            Icon(Icons.date_range_outlined, size: 18, color: fg),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                hasValue ? value : label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: fg,
                  fontWeight: hasValue ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            if (onClear != null) ...[
              const SizedBox(width: 4),
              InkWell(
                onTap: onClear,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.close, size: 16, color: cs.primary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
