import 'package:cofigril_app/services/inventory/product_lot_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateLotDialog extends StatefulWidget {
  final int id;
  final String lotNumber;

  const UpdateLotDialog({
    super.key,
    required this.id,
    required this.lotNumber,
  });

  @override
  State<UpdateLotDialog> createState() => _UpdateLotDialogState();
}

class _UpdateLotDialogState extends State<UpdateLotDialog> {
  final _formKey = GlobalKey<FormState>();
  final ProductLotService _lotService = ProductLotService();
  late final TextEditingController _lotNumberController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _lotNumberController = TextEditingController(text: widget.lotNumber);
  }

  @override
  void dispose() {
    _lotNumberController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      await _lotService.updateLot(
        id: widget.id,
        lotNumber: _lotNumberController.text.trim(),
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
      icon: Icons.inventory_2_outlined,
      title: 'Editar Lote',
      subtitle: 'N° actual: ${widget.lotNumber}',
      showCloseButton: true,
      confirmText: _isLoading ? 'Guardando...' : 'Guardar',
      onCancel: () => Navigator.pop(context),
      onConfirm: _isLoading ? null : _submit,
      child: Form(
        key: _formKey,
        child: CofiTextInput(
          controller: _lotNumberController,
          labelText: 'Número de lote',
          prefixIcon: Icons.tag,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Campo requerido' : null,
        ),
      ),
    );
  }
}
