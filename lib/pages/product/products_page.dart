import 'dart:async';

import 'package:cofigril_app/models/inventory/product_model.dart';
import 'package:cofigril_app/models/paged_result.dart';
import 'package:cofigril_app/pages/product/dialogs/assign_global_unit_measure_dialog.dart';
import 'package:cofigril_app/pages/product/dialogs/assign_unit_measure_dialog.dart';
import 'package:cofigril_app/pages/product/dialogs/create_product_dialog.dart';
import 'package:cofigril_app/pages/product/dialogs/update_product_dialog.dart';
import 'package:cofigril_app/pages/product/screen/product_lot_screen.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/utils/color_from_hex.dart';
import 'package:cofigril_app/utils/inventory_category.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/button/cofi_action_outline_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_text_input.dart';
import 'package:cofigril_app/widgets/dialog/pdf_filter_viewer_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_multi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Acciones del header (usadas en el menú compacto de móvil).
enum _ProductAction { balance, kardex, list, units }

class ProductsPage extends StatefulWidget {
  static String name = 'products_page';
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  // ===== Breakpoints (ancho real disponible, ya descontado el sidebar) =====
  static const double _narrowBreakpoint = 600; // < 600  -> móvil
  static const double _wideBreakpoint = 1100; // < 1100 -> medio (2 columnas)
  static const double _xWideBreakpoint =
      1600; // >= 1600 -> filtros y acciones en una fila

  final ProductService _productService = ProductService();
  final WarehouseLocationService _warehouseService = WarehouseLocationService();
  final _codeOrNameController = TextEditingController();
  final _featureController = TextEditingController();

  // Keys para conservar el estado de cada filtro cuando cambia el layout
  // (ej. al girar la tablet o redimensionar la ventana).
  final List<GlobalKey> _filterKeys = List.generate(4, (_) => GlobalKey());

  PagedResult<ProductModel>? _productPage;
  List<CofiDropdownItem> _productsList = [];
  List<CofiDropdownItem> _warehouses = [];
  List<String> _features = [];
  List<String> _descriptions = [];
  bool _isLoading = true;
  bool _loadingFilters = true;
  bool _loadingWarehouses = true;
  bool _showFilters = false; // solo aplica en móvil
  String? _selectedTypeProcess;
  int? _selectedCategory;
  int _currentPage = 1;
  int _pageSize = 10;
  String? _orderBy;
  String? _orderDirection;
  int _productsRequestId = 0;
  Timer? _debounce;

  List<ProductModel> get _products => _productPage?.items ?? const [];

  int get _activeFiltersCount => [
    _selectedTypeProcess != null,
    _selectedCategory != null,
    _featureController.text.isNotEmpty,
  ].where((active) => active).length;

  // ============================================================
  // CARGA DE DATOS
  // ============================================================
  Future<void> _loadFilters() async {
    final features = await _productService.getFeatures();
    final descriptions = await _productService.getDescriptions();

    if (!mounted) return;
    setState(() {
      _features = features;
      _descriptions = descriptions;
      _loadingFilters = false;
    });
  }

  Future<void> _loadWarehouses() async {
    final warehouses = await _warehouseService.getList();

    if (!mounted) return;
    setState(() {
      _warehouses = warehouses;
      _loadingWarehouses = false;
    });
  }

  Future<void> _loadProducts({bool resetPage = false}) async {
    if (!mounted) return;
    final requestId = ++_productsRequestId;
    setState(() {
      if (resetPage) _currentPage = 1;
      _isLoading = true;
    });

    try {
      final result = await _productService.getAll(
        _selectedCategory,
        _codeOrNameController.text,
        _featureController.text,
        _selectedTypeProcess,
        page: _currentPage,
        pageSize: _pageSize,
        orderBy: _orderBy,
        orderDirection: _orderDirection,
      );

      if (!mounted || requestId != _productsRequestId) return;
      if (result.totalPages > 0 && result.page > result.totalPages) {
        setState(() => _currentPage = result.totalPages);
        await _loadProducts();
        return;
      }

      setState(() {
        _productPage = result;
        _currentPage = result.page;
        _pageSize = result.pageSize;
      });
    } finally {
      if (mounted && requestId == _productsRequestId) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onProductSort(String column, bool ascending) {
    const sortableColumns = {
      'code',
      'name',
      'stock',
      'typeProcess',
      'unitMeasure',
      'feature',
    };
    if (!sortableColumns.contains(column)) return;

    setState(() {
      _orderBy = column;
      _orderDirection = ascending ? 'asc' : 'desc';
      _currentPage = 1;
    });
    _loadProducts(resetPage: true);
  }

  void _goToPage(int page) {
    setState(() => _currentPage = page);
    _loadProducts();
  }

  void _changePageSize(int pageSize) {
    setState(() {
      _pageSize = pageSize;
      _currentPage = 1;
    });
    _loadProducts();
  }

  /// Lista para los reportes. Ya no toca `_isLoading`, así la tabla
  /// no parpadea cada vez que se abre un reporte.
  Future<void> _loadProductsList() async {
    final products = await _productService.getList(null);
    if (!mounted) return;
    _productsList = products;
  }

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadFilters();
    _loadWarehouses();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _codeOrNameController.dispose();
    _featureController.dispose();
    super.dispose();
  }

  // ============================================================
  // ACCIONES
  // ============================================================
  Future<void> _onAddProduct(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (_) => const CreateProductDialog(),
    );
    await _loadProducts(resetPage: true);
  }

  Future<void> _onGlobalUnits(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (_) => const AssignGlobalUnitMeasureDialog(),
    );
  }

  void _runAction(BuildContext context, _ProductAction action) {
    switch (action) {
      case _ProductAction.balance:
        _showBalanceProducts(context);
      case _ProductAction.kardex:
        _showKardexPdfDialog(context);
      case _ProductAction.list:
        _showListadoPdfDialog(context);
      case _ProductAction.units:
        _onGlobalUnits(context);
    }
  }

  Future<void> _openLots(BuildContext context, ProductModel p) async {
    final result = await Navigator.of(context).push<bool>(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          return ProductLotScreen(
            productId: p.id,
            productName: p.name,
            stock: p.stock,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final tween = Tween(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );

    if (result == true) _loadProducts();
  }

  // ============================================================
  // DIÁLOGOS PDF
  // ============================================================
  void _showListadoPdfDialog(BuildContext context) {
    String? selectedFeature;
    int? selectedCategory;
    String? selectedDescription;
    final searchController = TextEditingController();

    PdfFilterViewerDialog.show(
      context,
      title: 'Listado de Productos',
      fileName: 'listado_productos.pdf',
      filterChild: StatefulBuilder(
        builder: (context, setFilterState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CofiDropdownInput(
                items: inventoryCategory,
                prefixIcon: Icons.build,
                label: 'Filtro por categoria',
                // Antes usaba setState de la página (reconstruía toda la tabla)
                onChanged: (id) => setFilterState(() => selectedCategory = id),
              ),
              const SizedBox(height: 16),
              CofiDropdownTextInput(
                label: 'Característica',
                hint: 'Todas',
                suggestions: _features,
                initialValue: selectedFeature,
                onChanged: (val) => setFilterState(() => selectedFeature = val),
              ),
              const SizedBox(height: 16),
              CofiDropdownTextInput(
                label: 'Descripción',
                hint: 'Todas',
                suggestions: _descriptions,
                initialValue: selectedDescription,
                onChanged: (val) =>
                    setFilterState(() => selectedDescription = val),
              ),
              const SizedBox(height: 16),
              CofiTextInput(
                controller: searchController,
                labelText: 'Búsqueda',
                hintText: 'Buscar por código o nombre...',
                prefixIcon: Icons.search,
              ),
            ],
          );
        },
      ),
      onGeneratePdf: () async {
        return await _productService.getListProductsPdf(
          feature: selectedFeature,
          description: selectedDescription,
          search: searchController.text,
          category: selectedCategory != null
              ? ProductCategoryEnum.values[selectedCategory!]
              : null,
        );
      },
    );
  }

  Future<void> _showKardexPdfDialog(BuildContext context) async {
    Set<int> selectedProducts = {};
    Set<int> selectedWarehouses = {};
    DateTimeRange? dateRange;
    await _loadProductsList();
    if (!context.mounted) return;

    PdfFilterViewerDialog.show(
      context,
      title: 'Kardex de Productos',
      fileName: 'kardex_productos.pdf',
      filterChild: StatefulBuilder(
        builder: (context, setFilterState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CofiMultiDropdownInput(
                items: _productsList,
                label: 'Productos',
                hint: 'Todos los productos',
                prefixIcon: Icons.inventory_2_outlined,
                initialValue: selectedProducts,
                onChanged: (val) =>
                    setFilterState(() => selectedProducts = val ?? {}),
              ),
              const SizedBox(height: 16),
              CofiMultiDropdownInput(
                items: _warehouses,
                label: 'Almacenes',
                isLoading: _loadingWarehouses,
                hint: 'Todos los almacenes',
                prefixIcon: Icons.warehouse_outlined,
                initialValue: selectedWarehouses,
                onChanged: (val) =>
                    setFilterState(() => selectedWarehouses = val ?? {}),
              ),
              const SizedBox(height: 16),
              _DateRangeField(
                value: dateRange,
                onChanged: (range) => setFilterState(() => dateRange = range),
              ),
            ],
          );
        },
      ),
      onGeneratePdf: () async {
        return await _productService.getProductKardexPdf(
          productsId: selectedProducts.isEmpty
              ? null
              : selectedProducts.toList(),
          warehousesId: selectedWarehouses.isEmpty
              ? null
              : selectedWarehouses.toList(),
          startDate: dateRange?.start,
          endDate: dateRange?.end,
        );
      },
    );
  }

  Future<void> _showBalanceProducts(BuildContext context) async {
    Set<int> selectedWarehouses = {};
    DateTimeRange? dateRange;

    PdfFilterViewerDialog.show(
      context,
      title: 'Saldos de productos',
      fileName: 'saldos_productos.pdf',
      filterChild: StatefulBuilder(
        builder: (context, setFilterState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CofiMultiDropdownInput(
                items: _warehouses,
                label: 'Almacenes',
                isLoading: _loadingWarehouses,
                hint: 'Todos los almacenes',
                prefixIcon: Icons.warehouse_outlined,
                initialValue: selectedWarehouses,
                onChanged: (val) =>
                    setFilterState(() => selectedWarehouses = val ?? {}),
              ),
              const SizedBox(height: 16),
              _DateRangeField(
                value: dateRange,
                onChanged: (range) => setFilterState(() => dateRange = range),
              ),
            ],
          );
        },
      ),
      onGeneratePdf: () async {
        return await _productService.getBalanceProducts(
          warehousesId: selectedWarehouses.isEmpty
              ? null
              : selectedWarehouses.toList(),
          startDate: dateRange?.start,
          endDate: dateRange?.end,
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, pageConstraints) {
        final width = pageConstraints.maxWidth;
        final isNarrow = width < _narrowBreakpoint;
        final hPadding = isNarrow ? 10.0 : 15.0;

        return Column(
          children: [
            // ===== HEADER: filtros + acciones =====
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 10),
              // Se pasa el ancho real que tiene el header (sin padding)
              child: _buildHeader(context, width - hPadding * 2),
            ),

            // ===== TABLA =====
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Padding(
                      padding: EdgeInsets.fromLTRB(
                        isNarrow ? 4 : 10,
                        0,
                        isNarrow ? 4 : 10,
                        10,
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: _buildProductsTable(
                              isNarrow,
                              pageConstraints.maxHeight,
                              context,
                            ),
                          ),
                          _buildPaginationControls(),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductsTable(
    bool isNarrow,
    double availableHeight,
    BuildContext context,
  ) {
    final columns = _productColumns(isNarrow);
    final sortColumnIndex = _orderBy == null
        ? null
        : columns.indexWhere((column) => column.key == _orderBy);

    return AsaTable<ProductModel>(
      data: _products,
      maxHeight: availableHeight * 0.9,
      idGetter: (p) => p.id,
      sortColumnIndex: sortColumnIndex != null && sortColumnIndex >= 0
          ? sortColumnIndex
          : null,
      sortAscending: _orderDirection != 'desc',
      onSort: (columnIndex, ascending) {
        _onProductSort(columns[columnIndex].key, ascending);
      },
      columns: columns,
      actions: [
        AsaTableAction(
          label: 'Editar',
          icon: Icons.edit,
          onPressed: (p) async {
            await showDialog(
              context: context,
              builder: (_) => UpdateProductDialog(
                id: p.id,
                code: p.code,
                name: p.name,
                color: colorFromHex(p.color) ?? const Color(0x00000064),
                description: p.description,
                unitMeasureId: p.unitMeasure.id,
                feature: p.feature,
                category: p.category,
                typeProcess: p.typeProcess,
              ),
            );
          },
        ),
        AsaTableAction(
          label: 'Lotes',
          icon: Icons.production_quantity_limits,
          onPressed: (p) => _openLots(context, p),
        ),
        AsaTableAction(
          label: 'Unidades de medida',
          icon: Icons.straighten,
          color: Colors.blue,
          onPressed: (p) async {
            await showDialog(
              context: context,
              builder: (_) => AssignUnitMeasureDialog(
                productId: p.id,
                unitBase: p.unitMeasure,
                product: '${p.code} - ${p.name}',
              ),
            );
            await _loadProducts();
          },
        ),
        AsaTableAction(
          label: 'Eliminar',
          icon: Icons.delete,
          color: Colors.red,
          onPressed: (p) async {
            final delete = await CofiDialog.confirm(
              context,
              subtitle: "Se eliminara el producto: ${p.code}-${p.name}",
            );
            if (delete) {
              await _productService.delete(p.id);
              await _loadProducts();
            }
          },
        ),
      ],
    );
  }

  List<AsaTableColumn<ProductModel>> _productColumns(bool isNarrow) {
    return [
      AsaTableColumn(
        key: "code",
        label: "Codigo",
        textStyle: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: isNarrow ? 14 : 16,
        ),
        valueGetter: (p) => p.code,
        sortValue: (p) => p.code,
        align: TextAlign.center,
      ),
      AsaTableColumn(
        key: "name",
        label: "Nombre",
        valueGetter: (p) => p.name,
        sortValue: (p) => p.name,
        align: TextAlign.center,
        backgroundColorGetter: (p) => colorFromHex(p.color),
      ),
      // En móvil se ocultan columnas secundarias
      if (!isNarrow)
        AsaTableColumn(
          key: "typeProcess",
          label: "Tipo Proceso",
          valueGetter: (p) => (p.typeProcess == null || p.typeProcess!.isEmpty)
              ? "SIN PROCESO"
              : p.typeProcess!,
          sortValue: (p) => p.typeProcess ?? "",
          align: TextAlign.center,
        ),
      if (!isNarrow)
        AsaTableColumn(
          key: "feature",
          label: "Titulo",
          align: TextAlign.center,
          valueGetter: (p) => p.feature ?? "Sin caracteristica",
          sortValue: (p) => p.feature ?? '',
        ),
      AsaTableColumn(
        key: "stock",
        label: "Stock",
        valueGetter: (p) => p.stock.toString(),
        sortValue: (p) => p.stock,
        align: TextAlign.center,
      ),
      AsaTableColumn(
        key: "unitMeasure",
        label: isNarrow ? "U.M." : "Unidad de medida",
        valueGetter: (p) => p.unitMeasure.abbreviation,
        sortValue: (p) => p.unitMeasure.abbreviation,
        align: TextAlign.center,
        backgroundColorGetter: (p) => Colors.purple,
      ),
    ];
  }

  Widget _buildPaginationControls() {
    final result = _productPage;
    if (result == null) return const SizedBox.shrink();

    final displayedPage = result.totalPages == 0 ? 0 : result.page;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Filas por página:'),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: _pageSize,
                items: const [10, 25, 50, 100]
                    .map(
                      (size) =>
                          DropdownMenuItem(value: size, child: Text('$size')),
                    )
                    .toList(),
                onChanged: (size) {
                  if (size != null && size != _pageSize) {
                    _changePageSize(size);
                  }
                },
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Página $displayedPage de ${result.totalPages} · '
                '${result.totalRecords} productos',
              ),
              IconButton(
                tooltip: 'Página anterior',
                icon: const Icon(Icons.chevron_left),
                onPressed: result.hasPreviousPage
                    ? () => _goToPage(result.page - 1)
                    : null,
              ),
              IconButton(
                tooltip: 'Página siguiente',
                icon: const Icon(Icons.chevron_right),
                onPressed: result.hasNextPage
                    ? () => _goToPage(result.page + 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER RESPONSIVE
  // ============================================================
  Widget _buildHeader(BuildContext context, double width) {
    // 1) Móvil: búsqueda + botón de filtros + menú de acciones
    if (width < _narrowBreakpoint) {
      return _buildNarrowHeader(context, width);
    }

    // 2) Muy ancho: filtros (4 columnas) y acciones en la misma fila
    if (width >= _xWideBreakpoint) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (_, c) => _buildFiltersGrid(c.maxWidth, columns: 4),
            ),
          ),
          const SizedBox(width: 16),
          _buildActionsWrap(context),
        ],
      );
    }

    // 3) Medio (2 columnas) o ancho (4 columnas): filtros arriba, acciones abajo
    final columns = width < _wideBreakpoint ? 2 : 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFiltersGrid(width, columns: columns),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: _buildActionsWrap(context)),
      ],
    );
  }

  Widget _buildNarrowHeader(BuildContext context, double width) {
    final activeCount = _activeFiltersCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: KeyedSubtree(
                key: _filterKeys[0],
                child: _buildSearchField(),
              ),
            ),
            const SizedBox(width: 6),
            IconButton.filledTonal(
              tooltip: _showFilters ? 'Ocultar filtros' : 'Mostrar filtros',
              onPressed: () => setState(() => _showFilters = !_showFilters),
              icon: Badge(
                isLabelVisible: activeCount > 0,
                label: Text('$activeCount'),
                child: Icon(
                  _showFilters ? Icons.filter_list_off : Icons.filter_list,
                ),
              ),
            ),
            IconButton.filled(
              tooltip: 'Agregar producto',
              onPressed: () => _onAddProduct(context),
              icon: const Icon(Icons.add),
            ),
            PopupMenuButton<_ProductAction>(
              tooltip: 'Más acciones',
              icon: const Icon(Icons.more_vert),
              onSelected: (action) => _runAction(context, action),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _ProductAction.balance,
                  child: ListTile(
                    leading: Icon(Icons.picture_as_pdf),
                    title: Text('Saldos'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: _ProductAction.kardex,
                  child: ListTile(
                    leading: Icon(Icons.picture_as_pdf),
                    title: Text('Kardex / Reporte'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: _ProductAction.list,
                  child: ListTile(
                    leading: Icon(Icons.picture_as_pdf),
                    title: Text('Listado'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuDivider(),
                PopupMenuItem(
                  value: _ProductAction.units,
                  child: ListTile(
                    leading: Icon(Icons.build),
                    title: Text('Unidades'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ),
        // Panel de filtros colapsable. maintainState conserva lo elegido
        // aunque el panel se oculte.
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: Visibility(
            visible: _showFilters,
            maintainState: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _buildFiltersGrid(width, columns: 1, includeSearch: false),
            ),
          ),
        ),
      ],
    );
  }

  /// Grilla de filtros: reparte el ancho disponible en N columnas iguales.
  Widget _buildFiltersGrid(
    double width, {
    required int columns,
    bool includeSearch = true,
  }) {
    const spacing = 12.0;
    final itemWidth = ((width - spacing * (columns - 1)) / columns)
        .floorToDouble();

    return Wrap(
      spacing: spacing,
      runSpacing: 10,
      children: [
        for (final filter in _filterWidgets(includeSearch: includeSearch))
          SizedBox(width: itemWidth, child: filter),
      ],
    );
  }

  List<Widget> _filterWidgets({required bool includeSearch}) {
    return [
      if (includeSearch)
        KeyedSubtree(key: _filterKeys[0], child: _buildSearchField()),
      KeyedSubtree(
        key: _filterKeys[1],
        child: CofiDropdownInput(
          items: [
            CofiDropdownItem(label: "SUAVIZADO", id: 1),
            CofiDropdownItem(label: "TEÑIDO", id: 2),
            CofiDropdownItem(label: "VAPORIZADO", id: 3),
          ],
          prefixIcon: Icons.category,
          label: 'Tipo de proceso',
          onChanged: (id) {
            setState(() {
              _selectedTypeProcess = switch (id) {
                1 => "SUAVIZADO",
                2 => "TEÑIDO",
                3 => "VAPORIZADO",
                _ => null,
              };
            });
            _loadProducts();
          },
        ),
      ),
      KeyedSubtree(
        key: _filterKeys[2],
        child: CofiDropdownInput(
          items: inventoryCategory,
          prefixIcon: Icons.build,
          label: 'Filtro por categoria',
          onChanged: (id) {
            setState(() => _selectedCategory = id);
            _loadProducts(resetPage: true);
          },
        ),
      ),
      KeyedSubtree(
        key: _filterKeys[3],
        child: CofiDropdownTextInput(
          suggestions: _features,
          prefixIcon: Icons.title_outlined,
          isLoading: _loadingFilters,
          label: 'Filtrar un titulo',
          onChanged: (value) {
            setState(() => _featureController.text = value ?? "");
            _loadProducts(resetPage: true);
          },
        ),
      ),
    ];
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _codeOrNameController,
      decoration: const InputDecoration(
        hintText: 'Buscar producto...',
        prefixIcon: Icon(Icons.search, size: 20),
        isDense: true,
      ),
      onChanged: (_) {
        _debounce?.cancel();
        _debounce = Timer(
          const Duration(milliseconds: 400),
          () => _loadProducts(resetPage: true),
        );
      },
    );
  }

  /// Acciones completas (tablet / escritorio). Se envuelven a la siguiente
  /// línea si no entran, en lugar de usar scroll horizontal.
  Widget _buildActionsWrap(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 10,
      runSpacing: 10,
      children: [
        CofiActionOutlineButton(
          icon: Icons.picture_as_pdf,
          text: "Saldos",
          onPressed: () => _showBalanceProducts(context),
        ),
        CofiActionOutlineButton(
          icon: Icons.picture_as_pdf,
          text: "Kardex / Reporte",
          onPressed: () => _showKardexPdfDialog(context),
        ),
        CofiActionOutlineButton(
          icon: Icons.picture_as_pdf,
          text: "Listado",
          onPressed: () => _showListadoPdfDialog(context),
        ),
        CofiActionButton(
          icon: Icons.build,
          text: "Unidades",
          onPressed: () => _onGlobalUnits(context),
        ),
        CofiActionButton(
          icon: Icons.add,
          text: "Agregar",
          onPressed: () => _onAddProduct(context),
        ),
      ],
    );
  }
}

// ============================================================
// Campo de rango de fechas reutilizable (Kardex y Saldos)
// ============================================================
class _DateRangeField extends StatelessWidget {
  final DateTimeRange? value;
  final ValueChanged<DateTimeRange?> onChanged;

  const _DateRangeField({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final dateText = value == null
        ? 'Todas las fechas'
        : '${DateFormat('dd/MM/yyyy').format(value!.start)} - '
              '${DateFormat('dd/MM/yyyy').format(value!.end)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rango de fechas',
          style: theme.textTheme.labelMedium?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final now = DateTime.now();
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(now.year - 10),
              lastDate: DateTime(now.year + 2),
              initialDateRange: value,
            );
            if (picked != null) onChanged(picked);
          },
          borderRadius: BorderRadius.circular(10),
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.date_range_outlined, size: 20),
              suffixIcon: value != null
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () => onChanged(null),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(dateText, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
  }
}
