import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:flutter/material.dart';

class AssignUnitMeasureDialog extends StatefulWidget {
  final int? productId;
  const AssignUnitMeasureDialog({super.key, this.productId});

  @override
  State<AssignUnitMeasureDialog> createState() =>
      _AssignUnitMeasureDialogState();
}

class _AssignUnitMeasureDialogState extends State<AssignUnitMeasureDialog> {
  final _formKey = GlobalKey<FormState>();

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      // if (_selectedColor != null &&
      //     _selectedUnitMeasureId != null) {
      //   await _productService.create(
      //     code: _codeController.text.trim(),
      //     name: _nameController.text.trim(),
      //     description: _descController.text.trim(),
      //     color: colorToHex(_selectedColor!),
      //     baseUnitId: _selectedUnitMeasureId!,
      //   );
      // }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: "Asignar unidad de medida",
      subtitle: "Asigna el valor de una unidad de medida base a otra",
      maxWidth: 700,

      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: () {
        _submit();
        Navigator.pop(context);
      },
      child: Form(key: _formKey, child: Column()),
    );
  }
}
