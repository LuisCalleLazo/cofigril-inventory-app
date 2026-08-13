import 'package:cofigril_app/models/inventory/product_lot_model.dart';
import 'package:cofigril_app/services/inventory/product_lot_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

/// Mini-dialog para crear un lote de producto rápidamente.
/// Recibe [productId], [unitMeasureId] y [warehouseLocationId] del contexto
/// del formulario principal. Retorna el [ProductLotModel] creado.
class CreateProductLotDialog extends StatefulWidget {
  final int productId;
  final int unitMeasureId;
  final int warehouseLocationId;

  const CreateProductLotDialog({
    super.key,
    required this.productId,
    required this.unitMeasureId,
    required this.warehouseLocationId,
  });

  @override
  State<CreateProductLotDialog> createState() => _CreateProductLotDialogState();
}

class _CreateProductLotDialogState extends State<CreateProductLotDialog> {
  final _formKey = GlobalKey<FormState>();
  final _lotNumberController = TextEditingController();
  final ProductLotService _service = ProductLotService();

  DateTime? _manufacturingDate;
  DateTime? _expirationDate;
  bool _loading = false;

  @override
  void dispose() {
    _lotNumberController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isManufacturing}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isManufacturing
          ? (_manufacturingDate ?? now)
          : (_expirationDate ?? now),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isManufacturing) {
          _manufacturingDate = picked;
        } else {
          _expirationDate = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Sin fecha';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    try {
      final lot = await _service.createLot(
        lotNumber: _lotNumberController.text.trim(),
        productId: widget.productId,
        unitMeasureId: widget.unitMeasureId,
        warehouseLocationId: widget.warehouseLocationId,
        manufacturingDate: _manufacturingDate,
        expirationDate: _expirationDate,
      );
      if (mounted) Navigator.of(context).pop(lot);
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear lote: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return CofiDialog(
      title: 'Nuevo lote',
      subtitle: 'Registra el número de lote y las fechas opcionales.',
      showCloseButton: true,
      maxWidth: 480,
      onCancel: () => Navigator.of(context).pop(),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Crear lote',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CofiTextInput(
              controller: _lotNumberController,
              labelText: 'Número de lote *',
              hintText: 'Ej: LOT-2024-001',
              prefixIcon: Icons.inventory_2_outlined,
              textInputAction: TextInputAction.done,
              validator: (v) => CofiValidators.compose(v, [
                CofiValidators.required,
                (v) => CofiValidators.minLength(v, 2),
              ]),
            ),
            const SizedBox(height: 14),
            // Fecha de manufactura (opcional)
            _DatePickerField(
              label: 'Fecha de manufactura',
              value: _manufacturingDate,
              formattedValue: _formatDate(_manufacturingDate),
              colorScheme: colorScheme,
              theme: theme,
              onTap: () => _pickDate(isManufacturing: true),
              onClear: _manufacturingDate != null
                  ? () => setState(() => _manufacturingDate = null)
                  : null,
            ),
            const SizedBox(height: 14),
            // Fecha de vencimiento (opcional)
            _DatePickerField(
              label: 'Fecha de vencimiento',
              value: _expirationDate,
              formattedValue: _formatDate(_expirationDate),
              colorScheme: colorScheme,
              theme: theme,
              onTap: () => _pickDate(isManufacturing: false),
              onClear: _expirationDate != null
                  ? () => setState(() => _expirationDate = null)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final String formattedValue;
  final ColorScheme colorScheme;
  final ThemeData theme;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _DatePickerField({
    required this.label,
    required this.value,
    required this.formattedValue,
    required this.colorScheme,
    required this.theme,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            Icons.calendar_month_outlined,
            size: 20,
            color: colorScheme.onSurfaceVariant,
          ),
          suffixIcon: onClear != null
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: onClear,
                  tooltip: 'Quitar fecha',
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: colorScheme.outline.withValues(alpha: 0.5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: colorScheme.outline.withValues(alpha: 0.5)),
          ),
          filled: true,
          fillColor:
              colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        child: Text(
          value != null ? formattedValue : 'Opcional — toca para seleccionar',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: value != null
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }
}
