import 'package:cofigril_app/models/inventory/product_lot_model.dart';
import 'package:cofigril_app/services/inventory/product_lot_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

/// Mini-dialog para crear un bulto/partida asociado a un lote.
/// Recibe [productLotId] del lote ya seleccionado.
/// Retorna el [ProductPackageModel] creado.
class CreateProductPackageDialog extends StatefulWidget {
  final int productLotId;
  final String lotNumber;

  const CreateProductPackageDialog({
    super.key,
    required this.productLotId,
    required this.lotNumber,
  });

  @override
  State<CreateProductPackageDialog> createState() =>
      _CreateProductPackageDialogState();
}

class _CreateProductPackageDialogState
    extends State<CreateProductPackageDialog> {
  final _formKey = GlobalKey<FormState>();
  final _packageNumberController = TextEditingController();
  final ProductLotService _service = ProductLotService();
  bool _loading = false;

  @override
  void dispose() {
    _packageNumberController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    try {
      final package = await _service.createPackage(
        packageNumber: _packageNumberController.text.trim(),
        productLotId: widget.productLotId,
      );
      if (mounted) Navigator.of(context).pop(package);
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear bulto: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return CofiDialog(
      title: 'Nuevo bulto / partida',
      subtitle: 'Se creará en el lote: ${widget.lotNumber}',
      showCloseButton: true,
      maxWidth: 420,
      onCancel: () => Navigator.of(context).pop(),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Crear bulto',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Chip informativo del lote padre
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: colorScheme.secondary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 16,
                    color: colorScheme.secondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Lote: ${widget.lotNumber}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              controller: _packageNumberController,
              labelText: 'Número de bulto / partida *',
              hintText: 'Ej: BLT-001, PART-A',
              prefixIcon: Icons.widgets_outlined,
              textInputAction: TextInputAction.done,
              validator: (v) => CofiValidators.compose(v, [
                CofiValidators.required,
                (v) => CofiValidators.minLength(v, 1),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
