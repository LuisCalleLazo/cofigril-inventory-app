import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateWarehouseLocationDialog extends StatefulWidget {
  final int id;
  final String code;
  final String name;
  final VoidCallback? onUpdated;

  const UpdateWarehouseLocationDialog({
    super.key,
    required this.id,
    required this.code,
    required this.name,
    this.onUpdated,
  });

  @override
  State<UpdateWarehouseLocationDialog> createState() =>
      _UpdateWarehouseLocationDialogState();
}

class _UpdateWarehouseLocationDialogState
    extends State<UpdateWarehouseLocationDialog> {
  final WarehouseLocationService _locationService = WarehouseLocationService();
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _codeController.text = widget.code;
    _nameController.text = widget.name;
  }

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
      await _locationService.update(
        id: widget.id,
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
      );
      widget.onUpdated?.call();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Editar Ubicación',
      subtitle: 'Actualizar ubicación: ${widget.code} - ${widget.name}',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Actualizar',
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
