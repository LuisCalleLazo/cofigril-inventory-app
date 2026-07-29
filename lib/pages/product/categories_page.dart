import 'package:cofigril_app/models/inventory/category_model.dart';
import 'package:cofigril_app/pages/product/dialogs/create_category_dialog.dart';
import 'package:cofigril_app/pages/product/dialogs/update_category_dialog.dart';
import 'package:cofigril_app/services/inventory/category_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

class CategoriesPage extends StatefulWidget {
  static String name = "categories_page";

  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final CategoryService _categoryService = CategoryService();

  List<CategoryModel> _categories = [];
  String _search = "";
  bool _loading = true;

  List<CategoryModel> get _filteredCategories {
    if (_search.isEmpty) return _categories;

    final search = _search.toLowerCase();

    return _categories.where((c) {
      return c.name.toLowerCase().contains(search);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _categoryService.getAll();

      setState(() {
        _categories = categories;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 300,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: "Buscar categoría...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (value) {
                    setState(() => _search = value);
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Acciones generales
                  CofiActionButton(
                    text: "Agregar categoria",
                    icon: Icons.add,
                    onPressed: () async {
                      await showDialog(
                        context: context,
                        builder: (_) => const CreateCategoryDialog(),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: AsaTable<CategoryModel>(
              data: _filteredCategories,
              idGetter: (p) => p.id,
              columns: [
                AsaTableColumn(
                  key: 'name',
                  label: 'Nombre',
                  valueGetter: (p) => p.name,
                  sortValue: (p) => p.name,
                ),
                AsaTableColumn(
                  key: 'warehouses',
                  label: 'Almacenes',
                  align: TextAlign.center,
                  valueGetter: (p) => p.warehouses,
                  sortValue: (p) => p.warehouses,
                ),
                AsaTableColumn(
                  key: 'products',
                  label: 'Productos en uso',
                  align: TextAlign.center,
                  valueGetter: (p) => '${p.products} [Unds]',
                  sortValue: (p) => p.products,
                  numeric: true,
                ),
                AsaTableColumn(
                  key: 'category_father',
                  label: 'Categoría padre',
                  align: TextAlign.center,
                  valueGetter: (p) => p.category?.name ?? "SIN PADRE",
                  sortValue: (p) => p.category?.name ?? "SIN PADRE",
                ),
              ],
              actions: [
                AsaTableAction(
                  label: 'Editar',
                  icon: Icons.edit,
                  onPressed: (p) async {
                    await showDialog(
                      context: context,
                      builder: (_) => UpdateCategoryDialog(
                        id: p.id,
                        name: p.name,
                        parentCategoryId: p.category?.id ?? 0,
                      ),
                    );
                  },
                ),
                AsaTableAction(
                  label: 'Eliminar',
                  icon: Icons.delete,
                  color: Colors.red,
                  onPressed: (p) async {
                    final delete = await CofiDialog.confirm(
                      context,
                      subtitle: "Se eliminara la categoria: ${p.name}",
                    );

                    if (delete) {
                      await _categoryService.delete(p.id);
                    }
                  },
                ),
                // AsaTableAction(
                //   label: 'Relaciones',
                //   icon: Icons.account_tree,
                //   color: Colors.green,
                //   onPressed: (p) => print('ver ${p.id}'),
                // ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
