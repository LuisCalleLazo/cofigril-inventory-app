import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class CreateUnitMeasureDialog extends StatefulWidget {
  const CreateUnitMeasureDialog({super.key});

  @override
  State<CreateUnitMeasureDialog> createState() =>
      _CreateUnitMeasureDialogState();
}

class _CreateUnitMeasureDialogState extends State<CreateUnitMeasureDialog> {
  final _formKey = GlobalKey<FormState>();
  final UnitMeasureService _service = UnitMeasureService();
  final _nameController = TextEditingController();
  final _abbreviationController = TextEditingController();

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      await _service.create(
        name: _nameController.text,
        abbreviation: _abbreviationController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: "Crear unidad de medida",
      subtitle: "Nueva unidad de medida",
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: () {
        _submit();
        Navigator.pop(context);
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CofiTextInput(
              labelText: "Nombre de la unidad de medida",
              prefixIcon: Icons.straighten,
              controller: _nameController,
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: "Abreviacion",
              prefixIcon: Icons.description,
              controller: _abbreviationController,
            ),
          ],
        ),
      ),
    );
  }
}
