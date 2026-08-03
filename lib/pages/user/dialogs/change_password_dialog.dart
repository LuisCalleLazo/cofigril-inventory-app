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

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      await _userService.updatePassword(
        id: widget.userId,
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Cambiar contraseña',
      subtitle: 'Ingresa la nueva contraseña del usuario.',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context, false),
      onConfirm: () {
        _submit();
        Navigator.pop(context, true);
      },
      child: Form(
        key: _formKey,
        child: CofiTextInput(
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
      ),
    );
  }
}
