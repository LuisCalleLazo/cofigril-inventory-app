import 'dart:async';

import 'package:cofigril_app/models/inventory/product_model.dart';
import 'package:cofigril_app/pages/product/dialogs/assign_global_unit_measure_dialog.dart';
import 'package:cofigril_app/pages/product/dialogs/assign_unit_measure_dialog.dart';
import 'package:cofigril_app/pages/product/dialogs/create_product_dialog.dart';
import 'package:cofigril_app/pages/product/dialogs/update_product_dialog.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/utils/color_from_hex.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
// import 'package:cofigril_app/widgets/button/cofi_action_outline_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

class ProductsPage extends StatefulWidget {
  static String name = 'products_page';
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final ProductService _productService = ProductService();
  final WarehouseLocationService _warehouseService = WarehouseLocationService();
  final _codeOrNameController = TextEditingController();
  List<ProductModel> _products = [];
  List<CofiDropdownItem> _warehouses = [];
  bool _isLoading = true;
  bool _loadingWarehouses = true;
  int? _selectedWarehouse;
  Timer? _debounce;

  Future<void> _loadWarehouses() async {
    setState(() {
      _loadingWarehouses = true;
    });

    if (!mounted) return;

    final warehouses = await _warehouseService.getList();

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
      _selectedWarehouse,
      _codeOrNameController.text,
    );

    if (mounted) {
      setState(() {
        _products = products;
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadWarehouses();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _codeOrNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 768;

              final filters = Wrap(
                spacing: 20,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: isNarrow ? double.infinity : 300,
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
                          () {
                            _loadProducts();
                          },
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: isNarrow ? double.infinity : 300,
                    child: CofiDropdownInput(
                      items: _warehouses,
                      prefixIcon: Icons.build,
                      isLoading: _loadingWarehouses,
                      label: 'Selecciona un almacen',
                      onChanged: (id) => {
                        setState(() {
                          _selectedWarehouse = id;
                        }),
                        _loadProducts(),
                      },
                    ),
                  ),
                ],
              );

              final actions = Wrap(
                alignment: WrapAlignment.end,
                spacing: 20,
                runSpacing: 10,
                children: [
                  // CofiActionOutlineButton(
                  //   icon: Icons.download,
                  //   text: "Reporte",
                  //   onPressed: () {},
                  // ),
                  CofiActionButton(
                    icon: Icons.build,
                    text: "Unidades de medida",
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

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [filters, const SizedBox(height: 10), actions],
                );
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: filters),
                  actions,
                ],
              );
            },
          ),
        ),

        // Datos de productos
        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Expanded(
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: AsaPaginatedTable<ProductModel>(
                    data: _products,
                    maxHeight: 800,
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
                        valueGetter: (p) => p.color,
                        sortValue: (p) => p.color,
                        align: TextAlign.center,
                        backgroundColorGetter: (p) => colorFromHex(p.color),
                      ),
                      AsaTableColumn(
                        key: "title",
                        label: "Titulo",
                        valueGetter: (p) => p.feature ?? "Sin caracteristica",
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
                              color: colorFromHex(p.color) ?? Color(0x00000064),
                              description: p.description,
                              unitMeasureId: p.unitMeasure.id,
                              feature: p.feature,
                              warehouses: p.warehouses
                                  .map((w) => w.id)
                                  .toList(),
                            ),
                          );
                        },
                      ),
                      AsaTableAction(
                        label: 'Unidades de medida',
                        icon: Icons.straighten,
                        color: Colors.blue,
                        onPressed: (p) async {
                          await showDialog(
                            context: context,
                            builder: (_) =>
                                AssignUnitMeasureDialog(productId: p.id),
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
  }
}
