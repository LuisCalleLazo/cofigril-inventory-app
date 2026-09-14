import 'package:flutter/material.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';

class GeneratePaymentDialog extends StatefulWidget {
  const GeneratePaymentDialog({super.key});

  @override
  State<GeneratePaymentDialog> createState() => _GeneratePaymentDialogState();
}

class _GeneratePaymentDialogState extends State<GeneratePaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _creating = false;

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _creating = true;
    });

    try {
      // await _productService.create(
      //   code: _codeController.text.trim(),
      //   name: _nameController.text.trim(),
      //   description: _selectedDescription,
      //   color: colorToHex(_selectedColor!),
      //   baseUnitId: _selectedUnitMeasureId!,
      //   feature: _selectedFeature,
      //   warehouses: warehouseIds,
      //   category: _selectedCategory!,
      // );

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _creating = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: "Generar pago",
      subtitle: "Pago unico sin documento",
      showCloseButton: true,
      maxWidth: 700,
      onCancel: () => Navigator.pop(context),
      onConfirm: _creating ? null : _submit,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            ],
          ),
        ),
      ),
    );
  }
}
