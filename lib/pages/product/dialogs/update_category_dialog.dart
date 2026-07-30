import 'package:cofigril_app/services/inventory/category_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateCategoryDialog extends StatefulWidget {
  final int id;
  final String name;

  /// Id de la categoría padre actual (se mantiene, no se muestra ni cambia).
  final int? parentCategoryId;

  /// Nombre del padre para mostrar como contexto (solo informativo).
  final String? parentCategoryName;

  const UpdateCategoryDialog({
    super.key,
    required this.id,
    required this.name,
    this.parentCategoryId,
    this.parentCategoryName,
  });

  @override
  State<UpdateCategoryDialog> createState() => _UpdateCategoryDialogState();
}

class _UpdateCategoryDialogState extends State<UpdateCategoryDialog> {
  final CategoryService _categoryService = CategoryService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.value = TextEditingValue(text: widget.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();

      await _categoryService.update(
        id: widget.id,
        name: name,
        parentCategoryId: widget.parentCategoryId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final hasParent = widget.parentCategoryId != null;

    return CofiDialog(
      title: 'Editar categoría',
      subtitle: 'Modifica el nombre de la categoría.',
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
            // Contexto de jerarquía (solo informativo, no editable)
            if (hasParent) ...[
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
                        'Subcategoría de: ${widget.parentCategoryName ?? 'categoría padre'}',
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
