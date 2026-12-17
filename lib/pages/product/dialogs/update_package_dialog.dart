import 'package:cofigril_app/services/inventory/product_lot_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdatePackageDialog extends StatefulWidget {
  final int id;
  final String packageNumber;

  const UpdatePackageDialog({
    super.key,
    required this.id,
    required this.packageNumber,
  });

  @override
  State<UpdatePackageDialog> createState() => _UpdatePackageDialogState();
}

class _UpdatePackageDialogState extends State<UpdatePackageDialog> {
  final _formKey = GlobalKey<FormState>();
  final ProductLotService _lotService = ProductLotService();
  late final TextEditingController _packageNumberController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _packageNumberController =
        TextEditingController(text: widget.packageNumber);
  }

  @override
  void dispose() {
    _packageNumberController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      await _lotService.updatePackage(
        id: widget.id,
        packageNumber: _packageNumberController.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      // El error ya se muestra con un toast desde BaseService
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      icon: Icons.layers_outlined,
      title: 'Editar Bulto / Partida',
      subtitle: 'N° actual: ${widget.packageNumber}',
      showCloseButton: true,
      confirmText: _isLoading ? 'Guardando...' : 'Guardar',
      onCancel: () => Navigator.pop(context),
      onConfirm: _isLoading ? null : _submit,
      child: Form(
        key: _formKey,
        child: CofiTextInput(
          controller: _packageNumberController,
          labelText: 'Número de bulto / partida',
          prefixIcon: Icons.tag,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Campo requerido' : null,
        ),
      ),
    );
  }
}
