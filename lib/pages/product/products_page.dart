import 'dart:async';

import 'package:cofigril_app/models/inventory/product_model.dart';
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

class ProductsPage extends StatefulWidget {
  static String name = 'products_page';
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final ProductService _productService = ProductService();
  final WarehouseLocationService _warehouseSerivice =
      WarehouseLocationService();
  final _codeOrNameController = TextEditingController();
  final _featureController = TextEditingController();
  List<ProductModel> _products = [];
  List<CofiDropdownItem> _productsList = [];
  List<CofiDropdownItem> _warehouses = [];
  List<String> _features = [];
  List<String> _descriptions = [];
  bool _isLoading = true;
  bool _loadingFilters = true;
  bool _loadingWarehouses = true;
  int? _selectedCategory;
  Timer? _debounce;

  Future<void> _loadFilters() async {
    setState(() {
      _loadingFilters = true;
    });

    if (!mounted) return;

    final features = await _productService.getFeatures();
    final descriptions = await _productService.getDescriptions();

    if (mounted) {
      setState(() {
        _features = features;
        _descriptions = descriptions;
        _loadingFilters = false;
      });
    }
  }

  Future<void> _loadWarehouses() async {
    setState(() {
      _loadingWarehouses = true;
    });

    if (!mounted) return;

    final warehouses = await _warehouseSerivice.getList();

    if (mounted) {
      setState(() {
        _warehouses = warehouses;
        _loadingWarehouses = false;
      });
    }
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
    });

    if (!mounted) return;

    final products = await _productService.getAll(
      _selectedCategory,
      _codeOrNameController.text,
      _featureController.text,
    );

    if (mounted) {
      setState(() {
        _products = products;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadProductsList() async {
    setState(() {
      _isLoading = true;
    });

    if (!mounted) return;

    final products = await _productService.getList(null);

    if (mounted) {
      setState(() {
        _productsList = products;
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadFilters();
    _loadWarehouses();
  }

  void _showListadoPdfDialog(BuildContext context) async {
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
                onChanged: (id) => {
                  setState(() {
                    selectedCategory = id;
                  }),
                },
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

  void _showKardexPdfDialog(BuildContext context) async {
    Set<int> selectedProducts = {};
    Set<int> selectedWarehouses = {};
    DateTimeRange? dateRange;
    await _loadProductsList();

    PdfFilterViewerDialog.show(
      context,
      title: 'Kardex de Productos',
      fileName: 'kardex_productos.pdf',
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
                items: _productsList,
                label: 'Productos',
                hint: 'Todos los productos',
                prefixIcon: Icons.inventory_2_outlined,
                initialValue: selectedProducts,
                onChanged: (val) {
                  setFilterState(() => selectedProducts = val ?? {});
                },
              ),
              const SizedBox(height: 16),
              CofiMultiDropdownInput(
                items: _warehouses,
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

  void _showBalanceProducts(BuildContext context) async {
    Set<int> selectedWarehouses = {};
    DateTimeRange? dateRange;
    await _loadProductsList();

    PdfFilterViewerDialog.show(
      context,
      title: 'Saldos de productos',
      fileName: 'saldos_productos.pdf',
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
                isLoading: _loadingWarehouses,
                hint: 'Todos los almacenes',
                prefixIcon: Icons.warehouse_outlined,
                initialValue: selectedWarehouses,
                onChanged: (val) {
                  setFilterState(() => selectedWarehouses = val ?? {});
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
              const SizedBox(height: 6),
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

  @override
  void dispose() {
    _debounce?.cancel();
    _codeOrNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, pageConstraints) {
        // Anchos reales disponibles
        final width = pageConstraints.maxWidth;
        // 3 breakpoints considerando el sidebar de 200px
        final isNarrow = width < 600;
        final isMedium = width >= 600 && width < 1100;
        // final isWide = width >= 1100; // no usado, pero útil para referencia

        return Column(
          children: [
            // ===== HEADER: filtros + acciones =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: _buildHeader(
                context,
                isNarrow: isNarrow,
                isMedium: isMedium,
                width: width,
              ),
            ),

            // ===== TABLA =====
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                      child: AsaPaginatedTable<ProductModel>(
                        data: _products,
                        // ✅ clave: no forzar maxHeight alto; dejar que se adapte
                        maxHeight: pageConstraints.maxHeight * 0.9,
                        idGetter: (p) => p.id,
                        columns: [
                          AsaTableColumn(
                            key: "code",
                            label: "Codigo",
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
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
                          ),
                          AsaTableColumn(
                            key: "color",
                            label: "Color",
                            valueGetter: (p) => p.color ?? "Sin color",
                            sortValue: (p) => p.color ?? "Sin color",
                            align: TextAlign.center,
                            backgroundColorGetter: (p) => colorFromHex(p.color),
                          ),
                          AsaTableColumn(
                            key: "title",
                            label: "Titulo",
                            align: TextAlign.center,
                            valueGetter: (p) =>
                                p.feature ?? "Sin caracteristica",
                            sortValue: (p) => p.feature ?? "Sin Caracteristica",
                          ),
                          AsaTableColumn(
                            key: "stock",
                            label: "Stock",
                            valueGetter: (p) => p.stock.toString(),
                            sortValue: (p) => p.stock,
                            align: TextAlign.center,
                          ),
                          AsaTableColumn(
                            key: "unit_measure",
                            label: "Unidad de medida",
                            valueGetter: (p) => p.unitMeasure.abbreviation,
                            sortValue: (p) => p.unitMeasure.abbreviation,
                            align: TextAlign.center,
                            backgroundColorGetter: (p) => Colors.purple,
                          ),
                        ],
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
                                  color:
                                      colorFromHex(p.color) ??
                                      const Color(0x00000064),
                                  description: p.description,
                                  unitMeasureId: p.unitMeasure.id,
                                  feature: p.feature,
                                  category: p.category,
                                ),
                              );
                            },
                          ),
                          AsaTableAction(
                            label: 'Lotes',
                            icon: Icons.production_quantity_limits,
                            onPressed: (p) async {
                              final result = await Navigator.of(context)
                                  .push<bool>(
                                    PageRouteBuilder(
                                      pageBuilder:
                                          (
                                            context,
                                            animation,
                                            secondaryAnimation,
                                          ) {
                                            return ProductLotScreen(
                                              productId: p.id,
                                              productName: p.name,
                                              stock: p.stock,
                                            );
                                          },
                                      transitionsBuilder:
                                          (
                                            context,
                                            animation,
                                            secondaryAnimation,
                                            child,
                                          ) {
                                            const begin = Offset(1.0, 0.0);
                                            const end = Offset.zero;
                                            final tween =
                                                Tween(
                                                  begin: begin,
                                                  end: end,
                                                ).chain(
                                                  CurveTween(
                                                    curve: Curves.easeInOut,
                                                  ),
                                                );
                                            return SlideTransition(
                                              position: animation.drive(tween),
                                              child: child,
                                            );
                                          },
                                      transitionDuration: const Duration(
                                        milliseconds: 350,
                                      ),
                                    ),
                                  );

                              if (result == true) {
                                _loadProducts();
                              }
                            },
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
                                subtitle:
                                    "Se eliminara el producto: ${p.code}-${p.name}",
                              );
                              if (delete) {
                                await _productService.delete(p.id);
                              }
                              await _loadProducts();
                            },
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // HEADER RESPONSIVE (filtros + acciones)
  // ============================================================
  Widget _buildHeader(
    BuildContext context, {
    required bool isNarrow,
    required bool isMedium,
    required double width,
  }) {
    // Anchos adaptativos para los filtros
    final double searchWidth = isNarrow
        ? width - 30
        : isMedium
        ? (width - 80) / 2
        : 280;
    final double dropdownWidth = isNarrow
        ? width - 30
        : isMedium
        ? (width - 80) / 2
        : 260;

    final filters = Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        SizedBox(
          width: searchWidth,
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Buscar producto...',
              prefixIcon: Icon(Icons.search, size: 20),
              isDense: true,
            ),
            onChanged: (v) {
              _codeOrNameController.text = v;
              if (_debounce?.isActive ?? false) _debounce!.cancel();
              _debounce = Timer(
                const Duration(milliseconds: 400),
                () => _loadProducts(),
              );
            },
          ),
        ),
        SizedBox(
          width: dropdownWidth,
          child: CofiDropdownInput(
            items: inventoryCategory,
            prefixIcon: Icons.build,
            label: 'Filtro por categoria',
            onChanged: (id) {
              setState(() => _selectedCategory = id);
              _loadProducts();
            },
          ),
        ),
        SizedBox(
          width: dropdownWidth,
          child: CofiDropdownTextInput(
            suggestions: _features,
            prefixIcon: Icons.title_outlined,
            isLoading: _loadingFilters,
            label: 'Filtrar un titulo',
            onChanged: (value) {
              setState(() => _featureController.text = value ?? "");
              _loadProducts();
            },
          ),
        ),
      ],
    );

    final actions = Wrap(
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
          onPressed: () async {
            await showDialog(
              context: context,
              builder: (_) => const AssignGlobalUnitMeasureDialog(),
            );
          },
        ),
        CofiActionButton(
          icon: Icons.add,
          text: "Agregar",
          onPressed: () async {
            await showDialog(
              context: context,
              builder: (_) => const CreateProductDialog(),
            );
            await _loadProducts();
          },
        ),
      ],
    );

    // ===== Layout según breakpoint =====

    // 1) Muy estrecho: todo apilado, acciones scrolleables horizontal
    if (isNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          filters,
          const SizedBox(height: 10),
          // Scroll horizontal para que no se salgan las acciones
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: actions,
          ),
        ],
      );
    }

    // 2) Medio: filtros arriba, acciones abajo alineadas a la derecha
    if (isMedium) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          filters,
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: actions,
            ),
          ),
        ],
      );
    }

    // 3) Ancho: filtros a la izquierda (Expanded), acciones a la derecha
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: filters),
        const SizedBox(width: 16),
        Flexible(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: actions,
          ),
        ),
      ],
    );
  }
}
