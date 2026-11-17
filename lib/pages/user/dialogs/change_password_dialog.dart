import 'package:cofigril_app/services/security/user_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key, required this.userId});

  final int userId;

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final UserService _userService = UserService();
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      await _userService.updatePassword(
        id: widget.userId,
        password: _passwordController.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(
          () => _errorMessage = 'No se pudo actualizar la contraseña: $error',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Cambiar contraseña',
      subtitle: 'Ingresa la nueva contraseña del usuario.',
      showCloseButton: !_loading,
      barrierDismissible: !_loading,
      onCancel: _loading ? null : () => Navigator.pop(context, false),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Actualizando...' : 'Actualizar',
      confirmLoading: _loading,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CofiTextInput(
              labelText: 'Nueva contraseña',
              hintText: 'Mínimo 6 caracteres',
              prefixIcon: Icons.lock_outline,
              controller: _passwordController,
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 6),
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
