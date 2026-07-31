import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateUnitMeasureDialog extends StatefulWidget {
  final int id;
  final String name;
  final String abbreviation;
  const UpdateUnitMeasureDialog({
    super.key,
    required this.id,
    required this.name,
    required this.abbreviation,
  });

  @override
  State<UpdateUnitMeasureDialog> createState() =>
      _UpdateUnitMeasureDialogState();
}

class _UpdateUnitMeasureDialogState extends State<UpdateUnitMeasureDialog> {
  final _formKey = GlobalKey<FormState>();
  final UnitMeasureService _unitMeasureService = UnitMeasureService();
  final _nameController = TextEditingController();
  final _abbreviationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.name;
    _abbreviationController.text = widget.abbreviation;
  }

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      await _unitMeasureService.update(
        id: widget.id,
        name: _nameController.text.trim(),
        abbreviation: _abbreviationController.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: "Actualizar unidad de medida",
      subtitle: "${widget.name} - ${widget.abbreviation}",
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
              labelText: "Nombre de producto",
              prefixIcon: Icons.description_sharp,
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
