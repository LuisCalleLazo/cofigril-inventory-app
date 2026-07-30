import 'package:cofigril_app/models/inventory/product_model.dart';
import 'package:cofigril_app/pages/product/dialogs/create_product_dialog.dart';
import 'package:cofigril_app/pages/product/dialogs/update_product_dialog.dart';
import 'package:cofigril_app/services/inventory/category_service.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/utils/color_from_hex.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/button/cofi_action_outline_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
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
  final CategoryService _categoryService = CategoryService();
  final ProductService _productService = ProductService();
  List<CofiDropdownItem> _categories = [];
  List<ProductModel> _products = [];
  bool _loadingCategories = true;
  int? _selectedCategoryId;

  Future<void> _loadCategories() async {
    if (!mounted) return;

    try {
      final categories = await _categoryService.getList(true, null);

      if (mounted) {
        setState(() {
          _categories = categories;
          _loadingCategories = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingCategories = false);
      }
    }
  }

  Future<void> _loadProducts() async {
    if (!mounted) return;

    final products = await _productService.getAll();

    if (mounted) {
      setState(() {
        _products = products;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Cabecera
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
                      onChanged: (v) {},
                    ),
                  ),
                  SizedBox(
                    width: isNarrow ? double.infinity : 250,
                    child: CofiDropdownInput(
                      items: _categories,
                      prefixIcon: Icons.category,
                      isLoading: _loadingCategories,
                      label: 'Busca por categoria',
                      onChanged: (id) => {
                        setState(() {
                          _selectedCategoryId = id;
                        }),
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
                  CofiActionOutlineButton(
                    icon: Icons.download,
                    text: "Reporte",
                    onPressed: () {},
                  ),
                  CofiActionButton(
                    icon: Icons.build,
                    text: "Unidades de medida",
                    onPressed: () {},
                  ),
                  CofiActionButton(
                    icon: Icons.add,
                    text: "Agregar",
                    onPressed: () async {
                      await showDialog(
                        context: context,
                        builder: (_) => const CreateProductDialog(),
                      );
                      _loadProducts();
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
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(10),
            child: AsaPaginatedTable<ProductModel>(
              data: _products,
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
                  key: "unit_measure",
                  label: "Unidad de medida",
                  valueGetter: (p) => p.unitMeasure.abbreviation,
                  sortValue: (p) => p.unitMeasure.abbreviation,
                  align: TextAlign.center,
                  backgroundColorGetter: (p) => Colors.purple,
                ),
                AsaTableColumn(
                  key: "category",
                  label: "Categoria",
                  valueGetter: (p) => p.category.name,
                  sortValue: (p) => p.category.name,
                  align: TextAlign.center,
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
                        categoryId: p.category.id,
                        unitMeasureId: p.unitMeasure.id,
                      ),
                    );

                    _loadProducts();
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
                    }

                    _loadProducts();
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
