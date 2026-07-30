import 'package:cofigril_app/services/inventory/category_service.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/utils/color_from_hex.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_color_input.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateProductDialog extends StatefulWidget {
  final int id;
  final String code;
  final String name;
  final String description;
  final Color color;
  final int unitMeasureId;
  final int categoryId;
  const UpdateProductDialog({
    super.key,
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.color,
    required this.unitMeasureId,
    required this.categoryId,
  });

  @override
  State<UpdateProductDialog> createState() => _UpdateProductDialogState();
}

class _UpdateProductDialogState extends State<UpdateProductDialog> {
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
    _selectedUnitMeasureId = widget.unitMeasureId;
    _selectedColor = widget.color;
    _codeController.text = widget.code;
    _nameController.text = widget.name;
    _descController.text = widget.description;
    _loadCategories();
    _loadUnitMeasures();
  }

  Future<void> _loadLines() async {
    try {
      final lines = await _categoryService.getList(null, _selectedCategoryId);

      if (!mounted) return;

      setState(() {
        _lines = lines;
        _loadingLines = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loadingLines = false;
      });
    }
  }

  Future<void> _loadCategories() async {
    try {
      final line = await _categoryService.getById(widget.categoryId);

      final categories = await _categoryService.getList(false, null);

      _selectedCategoryId = line.parentCategoryId;
      _selectedLineId = widget.categoryId;

      final lines = await _categoryService.getList(null, _selectedCategoryId);

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _lines = lines;

        _loadingCategories = false;
        _loadingLines = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadingCategories = false;
        _loadingLines = false;
      });
    }
  }

  Future<void> _loadUnitMeasures() async {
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
        await _productService.update(
          id: widget.id,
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
      title: "Actualizar producto",
      subtitle: "${widget.code} - ${widget.name}",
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
              initialValue: widget.categoryId,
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
              initialValue: _selectedLineId,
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
              initialValue: widget.unitMeasureId,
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
              initialValue: widget.color,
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
