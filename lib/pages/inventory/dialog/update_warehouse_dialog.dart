import 'package:cofigril_app/pages/inventory/dialog/subsidiary_dropdown.dart';
import 'package:cofigril_app/services/inventory/warehouse_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateWarehouseDialog extends StatefulWidget {
  final int id;
  final String name;
  final String description;
  final int subsidiaryId;
  final VoidCallback? onUpdated;

  const UpdateWarehouseDialog({
    super.key,
    required this.id,
    required this.name,
    required this.description,
    required this.subsidiaryId,
    this.onUpdated,
  });

  @override
  State<UpdateWarehouseDialog> createState() => _UpdateWarehouseDialogState();
}

class _UpdateWarehouseDialogState extends State<UpdateWarehouseDialog> {
  final WarehouseService _warehouseService = WarehouseService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  int? _subsidiaryId;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _subsidiaryId = widget.subsidiaryId > 0 ? widget.subsidiaryId : null;
    _nameController.text = widget.name;
    _descriptionController.text = widget.description;
  }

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
      await _warehouseService.update(
        id: widget.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        subsidiaryId: _subsidiaryId!,
      );
      widget.onUpdated?.call();
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      // El error ya se muestra con un toast desde BaseService
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Editar Almacén',
      subtitle: 'Actualizar almacén: ${widget.name}',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Actualizar',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            SubsidiaryDropdown(
              initialValue: _subsidiaryId,
              onChanged: (id) => _subsidiaryId = id,
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: 'Nombre',
              hintText: 'Ej: Almacén Central',
              prefixIcon: Icons.warehouse,
              controller: _nameController,
              textInputAction: TextInputAction.next,
              validator: (v) => CofiValidators.compose(v, [
                CofiValidators.required,
                (v) => CofiValidators.minLength(v, 2),
                (v) => CofiValidators.maxLength(v, 150),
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
                (v) => CofiValidators.maxLength(v, 500),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
