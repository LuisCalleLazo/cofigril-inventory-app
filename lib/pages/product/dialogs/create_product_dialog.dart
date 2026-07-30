import 'package:cofigril_app/services/inventory/category_service.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/utils/color_from_hex.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_color_input.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class CreateProductDialog extends StatefulWidget {
  const CreateProductDialog({super.key});

  @override
  State<CreateProductDialog> createState() => _CreateProductDialogState();
}

class _CreateProductDialogState extends State<CreateProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final CategoryService _categoryService = CategoryService();
  final UnitMeasureService _unitMeasureService = UnitMeasureService();
  final ProductService _productService = ProductService();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();

  int? _selectedCategoryId;
  int? _selectedLineId;
  int? _selectedUnitMeasureId;
  Color? _selectedColor;

  List<CofiDropdownItem> _categories = [];
  List<CofiDropdownItem> _lines = [];
  List<CofiDropdownItem> _unitMeasures = [];
  bool _loadingCategories = true;
  bool _loadingLines = true;
  bool _loadingUnitMeasures = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadUnitMeasures();
  }

  Future<void> _loadLines() async {
    if (!mounted) return;

    try {
      final lines = await _categoryService.getList(null, _selectedCategoryId);

      if (mounted) {
        setState(() {
          _lines = lines;
          _loadingLines = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingLines = false);
      }
    }
  }

  Future<void> _loadUnitMeasures() async {
    if (!mounted) return;

    try {
      final categories = await _categoryService.getList(false, null);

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

  Future<void> _loadCategories() async {
    if (!mounted) return;

    try {
      final unitMeasures = await _unitMeasureService.getList();

      if (mounted) {
        setState(() {
          _unitMeasures = unitMeasures;
          _loadingUnitMeasures = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingUnitMeasures = false);
      }
    }
  }

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedColor != null &&
          _selectedCategoryId != null &&
          _selectedUnitMeasureId != null) {
        await _productService.create(
          code: _codeController.text.trim(),
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          color: colorToHex(_selectedColor!),
          baseUnitId: _selectedUnitMeasureId!,
          categoryId: _selectedLineId!,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: "Crear producto",
      subtitle: "Nuevo producto para el inventario",
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: () {
        _submit();
        Navigator.pop(context);
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CofiTextInput(
              labelText: "Codigo de producto",
              prefixIcon: Icons.code,
              controller: _codeController,
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: "Nombre de producto",
              prefixIcon: Icons.description_sharp,
              controller: _nameController,
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: "Descripcion (Opcional)",
              prefixIcon: Icons.description,
              controller: _descController,
            ),
            const SizedBox(height: 16),
            CofiDropdownInput(
              items: _categories,
              prefixIcon: Icons.category,
              isLoading: _loadingCategories,
              label: 'Selecciona una categoria',
              validator: (v) => v == null ? 'Campo requerido' : null,
              onChanged: (id) => {
                setState(() {
                  _selectedCategoryId = id;
                }),
                _loadLines(),
              },
            ),
            const SizedBox(height: 16),
            CofiDropdownInput(
              items: _lines,
              prefixIcon: Icons.category,
              isLoading: _loadingLines,
              label: 'Selecciona una linea',
              validator: (v) => v == null ? 'Campo requerido' : null,
              onChanged: (id) => {
                setState(() {
                  _selectedLineId = id;
                }),
              },
            ),
            const SizedBox(height: 16),
            CofiDropdownInput(
              items: _unitMeasures,
              prefixIcon: Icons.build,
              isLoading: _loadingUnitMeasures,
              label: 'Selecciona una unidad de medida',
              validator: (v) => v == null ? 'Campo requerido' : null,
              onChanged: (id) => {
                setState(() {
                  _selectedUnitMeasureId = id;
                }),
              },
            ),
            const SizedBox(height: 16),
            CofiColorInput(
              labelText: 'Color principal',
              validator: (color) =>
                  color == null ? 'Selecciona un color' : null,
              onChanged: (color) => _selectedColor = color,
            ),
          ],
        ),
      ),
    );
  }
}
