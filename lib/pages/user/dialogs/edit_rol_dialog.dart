import 'package:cofigril_app/models/security/rol_model.dart';
import 'package:cofigril_app/services/security/rol_permission_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class EditRolDialog extends StatefulWidget {
  const EditRolDialog({super.key, required this.rol});

  final RolModel rol;

  @override
  State<EditRolDialog> createState() => _EditRolDialogState();
}

class _EditRolDialogState extends State<EditRolDialog> {
  final RolPermissionService _service = RolPermissionService();
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.rol.name);
  late final _descriptionController = TextEditingController(
    text: widget.rol.description ?? '',
  );
  bool _loading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      await _service.updateRol(
        id: widget.rol.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'No se pudo actualizar el rol: $error');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Editar Rol',
      subtitle: 'Actualiza el nombre y la descripción del rol.',
      showCloseButton: !_loading,
      barrierDismissible: !_loading,
      onCancel: _loading ? null : () => Navigator.pop(context, false),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Guardar',
      confirmLoading: _loading,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          children: [
            CofiTextInput(
              labelText: 'Nombre',
              hintText: 'Ej: Administrador',
              prefixIcon: Icons.badge_outlined,
              controller: _nameController,
              textInputAction: TextInputAction.next,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 2),
                (v) => CofiValidators.maxLength(v, 50),
              ]),
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: 'Descripción',
              hintText: 'Ej: Acceso total al sistema',
              prefixIcon: Icons.description_outlined,
              controller: _descriptionController,
              textInputAction: TextInputAction.done,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.maxLength(v, 150),
              ]),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
