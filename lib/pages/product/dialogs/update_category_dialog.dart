import 'package:cofigril_app/services/inventory/category_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateCategoryDialog extends StatefulWidget {
  final int id;
  final String name;
  final int parentCategoryId;
  const UpdateCategoryDialog({
    super.key,
    required this.id,
    required this.name,
    required this.parentCategoryId,
  });

  @override
  State<UpdateCategoryDialog> createState() => _UpdateCategoryDialogState();
}

class _UpdateCategoryDialogState extends State<UpdateCategoryDialog> {
  final CategoryService _categoryService = CategoryService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int? _selectedCategoryId;

  List<CofiDropdownItem> _categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _nameController.value = TextEditingValue(text: widget.name);
    _selectedCategoryId = widget.parentCategoryId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    if (!mounted) return;

    try {
      final categories = await _categoryService.getList();

      if (mounted) {
        setState(() {
          _categories = categories;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }

      debugPrint(e.toString());
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();

      await _categoryService.update(
        id: widget.id,
        name: name,
        parentCategoryId: _selectedCategoryId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Nueva categoría',
      subtitle: 'Ingresa los datos de la categoría que deseas crear.',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: () {
        _submit();
        Navigator.pop(context);
      },
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CofiTextInput(
              labelText: 'Nombre',
              hintText: 'Ej: Bebidas, Postres, Entradas...',
              prefixIcon: Icons.label_outline,
              controller: _nameController,
              textInputAction: TextInputAction.next,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 2),
                (v) => CofiValidators.maxLength(v, 50),
              ]),
            ),
            const SizedBox(height: 16),
            CofiDropdownInput(
              items: _categories,
              prefixIcon: Icons.category,
              isLoading: _loading,
              initialValue: widget.parentCategoryId,
              label: 'Selecciona una categoria',
              validator: (v) => v == null ? 'Campo requerido' : null,
              onChanged: (id) => {
                setState(() {
                  _selectedCategoryId = id;
                }),
              },
            ),
          ],
        ),
      ),
    );
  }
}
