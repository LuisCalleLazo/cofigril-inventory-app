import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:flutter/material.dart';

class CreateMovementDialog extends StatefulWidget {
  const CreateMovementDialog({super.key});

  @override
  State<CreateMovementDialog> createState() => _CreateMovementDialogState();
}

class _CreateMovementDialogState extends State<CreateMovementDialog> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {}
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Generar nuevo movimiento',
      subtitle: 'Ingresa los campos requeridos',
      showCloseButton: true,
      maxWidth: 1200,
      onCancel: () => Navigator.pop(context),
      onConfirm: () {
        _submit();
        Navigator.pop(context);
      },
      child: Form(
        key: _formKey,
        child: Column(children: []),
      ),
    );
  }
}
