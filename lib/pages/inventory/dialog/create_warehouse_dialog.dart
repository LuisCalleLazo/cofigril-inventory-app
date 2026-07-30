import 'package:cofigril_app/services/inventory/warehouse_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class CreateWarehouseDialog extends StatefulWidget {
  final int subsidiaryId;
  final VoidCallback? onCreated;

  const CreateWarehouseDialog({
    super.key,
    required this.subsidiaryId,
    this.onCreated,
  });

  @override
  State<CreateWarehouseDialog> createState() => _CreateWarehouseDialogState();
}

class _CreateWarehouseDialogState extends State<CreateWarehouseDialog> {
  final WarehouseService _warehouseService = WarehouseService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      await _warehouseService.create(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        subsidiaryId: widget.subsidiaryId,
      );
      widget.onCreated?.call();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Nuevo Almacén',
      subtitle: 'Ingresa los datos del almacén que deseas crear.',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Crear',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CofiTextInput(
              labelText: 'Nombre',
              hintText: 'Ej: Almacén Central',
              prefixIcon: Icons.warehouse,
              controller: _nameController,
              textInputAction: TextInputAction.next,
              validator: (v) => CofiValidators.compose(v, [
                CofiValidators.required,
                (v) => CofiValidators.minLength(v, 2),
                (v) => CofiValidators.maxLength(v, 100),
              ]),
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: 'Descripción',
              hintText: 'Ej: Almacén principal de materia prima',
              prefixIcon: Icons.description,
              controller: _descriptionController,
              textInputAction: TextInputAction.done,
              validator: (v) => CofiValidators.compose(v, [
                CofiValidators.required,
                (v) => CofiValidators.maxLength(v, 200),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
