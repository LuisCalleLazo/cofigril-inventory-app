import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class CreateWarehouseLocationDialog extends StatefulWidget {
  final int warehouseId;
  final VoidCallback? onCreated;

  const CreateWarehouseLocationDialog({
    super.key,
    required this.warehouseId,
    this.onCreated,
  });

  @override
  State<CreateWarehouseLocationDialog> createState() =>
      _CreateWarehouseLocationDialogState();
}

class _CreateWarehouseLocationDialogState
    extends State<CreateWarehouseLocationDialog> {
  final WarehouseLocationService _locationService = WarehouseLocationService();
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      await _locationService.create(
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        warehouseId: widget.warehouseId,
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
      title: 'Nueva Ubicación',
      subtitle: 'Ingresa los datos de la ubicación del almacén.',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Crear',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CofiTextInput(
              labelText: 'Código',
              hintText: 'Ej: A-01, RACK-B',
              prefixIcon: Icons.qr_code,
              controller: _codeController,
              textInputAction: TextInputAction.next,
              validator: (v) => CofiValidators.compose(v, [
                CofiValidators.required,
                (v) => CofiValidators.minLength(v, 1),
                (v) => CofiValidators.maxLength(v, 20),
              ]),
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: 'Nombre',
              hintText: 'Ej: Pasillo A Rack 1',
              prefixIcon: Icons.place,
              controller: _nameController,
              textInputAction: TextInputAction.done,
              validator: (v) => CofiValidators.compose(v, [
                CofiValidators.required,
                (v) => CofiValidators.minLength(v, 2),
                (v) => CofiValidators.maxLength(v, 100),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
