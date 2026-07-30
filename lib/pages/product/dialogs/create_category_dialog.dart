import 'package:cofigril_app/services/inventory/category_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class CreateCategoryDialog extends StatefulWidget {
  /// Si se pasa, la nueva categoría será hija de esta.
  final int? parentCategoryId;

  /// Nombre del padre para mostrarlo como contexto (solo informativo).
  final String? parentCategoryName;

  const CreateCategoryDialog({
    super.key,
    this.parentCategoryId,
    this.parentCategoryName,
  });

  @override
  State<CreateCategoryDialog> createState() => _CreateCategoryDialogState();
}

class _CreateCategoryDialogState extends State<CreateCategoryDialog> {
  final CategoryService _categoryService = CategoryService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();

      await _categoryService.create(
        name: name,
        parentCategoryId: widget.parentCategoryId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isSubcategory = widget.parentCategoryId != null;

    return CofiDialog(
      title: isSubcategory ? 'Nueva subcategoría' : 'Nueva categoría',
      subtitle: isSubcategory
          ? 'Ingresa el nombre de la subcategoría que deseas agregar.'
          : 'Ingresa el nombre de la nueva categoría raíz.',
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
            // Contexto: indicar a qué categoría pertenecerá (si es subcategoría)
            if (isSubcategory) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: colorScheme.secondary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.account_tree_outlined,
                      size: 16,
                      color: colorScheme.secondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Subcategoría de: ${widget.parentCategoryName ?? 'categoría seleccionada'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            CofiTextInput(
              labelText: 'Nombre',
              hintText: 'Ej: Bebidas, Postres, Entradas...',
              prefixIcon: Icons.label_outline,
              controller: _nameController,
              textInputAction: TextInputAction.done,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 2),
                (v) => CofiValidators.maxLength(v, 50),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
