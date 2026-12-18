import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Widget de formulario de la cabecera del movimiento, para actualización.
///
/// A diferencia de `MovHeaderForm` (creación), `número`, `tipo de
/// comprobante` y `almacén` NO son editables: se muestran solo como
/// referencia (ya definidos al crear el movimiento). Se agrega el campo
/// obligatorio `reasonUpdate` (motivo de la actualización).
class UpdateMovHeaderForm extends StatelessWidget {
  // ── Datos fijos (no editables) ───────────────────────────────────────
  final int number;
  final String voucherTypeName;
  final String voucherTypeCode;
  final String warehouseName;

  // Controllers editables
  final TextEditingController exchangeRateController;
  final TextEditingController descriptionController;
  final TextEditingController creditDaysController;
  final TextEditingController refMovController;
  final TextEditingController folderController;
  final TextEditingController reasonUpdateController;
  final TextEditingController lotController;
  final TextEditingController amountController;

  // Estado de la cabecera
  final DateTime date;
  final int? paymentTypeId;
  final bool isInitLoading;

  // Listas de dropdowns
  final List<CofiDropdownItem> suppliers;
  final List<CofiDropdownItem> customers;
  final List<CofiDropdownItem> employees;
  final List<CofiDropdownItem> paymentOptions;
  final List<CofiDropdownItem> finishedProducts;
  final int? supplierId;
  final int? customerId;
  final int? employeeId;
  final int? finishProductId;

  // Flags del tipo de comprobante
  final bool isIncome;
  final bool isEgress;
  final bool withDetails;
  final bool showGenerateProduct;

  // Callbacks
  final VoidCallback onSelectDate;
  final ValueChanged<int?> onSupplierChanged;
  final ValueChanged<int?> onCustomerChanged;
  final ValueChanged<int?> onPaymentTypeChanged;
  final ValueChanged<int?> onEmployeeChanged;
  final ValueChanged<int?> onProductChanged;

  const UpdateMovHeaderForm({
    super.key,
    required this.number,
    required this.voucherTypeName,
    required this.voucherTypeCode,
    required this.warehouseName,
    required this.exchangeRateController,
    required this.descriptionController,
    required this.creditDaysController,
    required this.refMovController,
    required this.folderController,
    required this.reasonUpdateController,
    required this.lotController,
    required this.amountController,
    required this.date,
    required this.paymentTypeId,
    required this.isInitLoading,
    required this.suppliers,
    required this.customers,
    required this.employees,
    required this.paymentOptions,
    required this.finishedProducts,
    required this.supplierId,
    required this.customerId,
    required this.employeeId,
    required this.finishProductId,
    required this.isIncome,
    required this.isEgress,
    required this.withDetails,
    required this.showGenerateProduct,
    required this.onSelectDate,
    required this.onSupplierChanged,
    required this.onCustomerChanged,
    required this.onPaymentTypeChanged,
    required this.onEmployeeChanged,
    required this.onProductChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildLockedRow(context),
        const SizedBox(height: 14),
        if (withDetails) ...[
          _buildDetailsRow(context),
          const SizedBox(height: 14),
        ],
        if (showGenerateProduct) ...[
          _buildGenerateProductRow(context),
          const SizedBox(height: 14),
        ],
        CofiTextInput(
          controller: descriptionController,
          labelText: 'Descripción',
          hintText: 'Observaciones o descripción del movimiento...',
          prefixIcon: Icons.notes_outlined,
          maxLines: 2,
          minLines: 2,
        ),
        const SizedBox(height: 14),
        CofiTextInput(
          controller: reasonUpdateController,
          labelText: 'Motivo de actualización *',
          hintText: '¿Por qué se está actualizando este movimiento?',
          prefixIcon: Icons.edit_note_outlined,
          maxLines: 2,
          minLines: 1,
          validator: CofiValidators.required,
        ),
      ],
    );
  }

  // ── Fila con datos bloqueados: Número | Tipo | Almacén | T.Cambio | Fecha
  Widget _buildLockedRow(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 700;

    if (isNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: double.infinity,
            child: _lockedField(context, label: 'Número', value: '$number'),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: _lockedField(
              context,
              label: 'Tipo de movimiento',
              value: voucherTypeName,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: _lockedField(context, label: 'Almacén', value: warehouseName),
          ),
          if (voucherTypeCode == 'TK' ||
              voucherTypeCode == 'TA' ||
              voucherTypeCode == 'TO') ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: CofiTextInput(
                controller: folderController,
                labelText: 'Telonario',
                keyboardType: TextInputType.text,
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CofiTextInput(
              controller: exchangeRateController,
              labelText: 'T. Cambio',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: InkWell(
              onTap: onSelectDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Fecha',
                  prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                child: Text(
                  '${date.day.toString().padLeft(2, '0')}/'
                  '${date.month.toString().padLeft(2, '0')}/'
                  '${date.year}',
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: _lockedField(context, label: 'Número', value: '$number'),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: _lockedField(
            context,
            label: 'Tipo de movimiento',
            value: voucherTypeName,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: _lockedField(context, label: 'Almacén', value: warehouseName),
        ),
        if (voucherTypeCode == 'TK' ||
            voucherTypeCode == 'TA' ||
            voucherTypeCode == 'TO') ...[
          const SizedBox(width: 12),
          SizedBox(
            width: 200,
            child: CofiTextInput(
              controller: folderController,
              labelText: 'Telonario',
              keyboardType: TextInputType.text,
            ),
          ),
        ],
        const SizedBox(width: 12),
        SizedBox(
          width: 130,
          child: CofiTextInput(
            controller: exchangeRateController,
            labelText: 'T. Cambio',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 150,
          child: InkWell(
            onTap: onSelectDate,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Fecha',
                prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              child: Text(
                '${date.day.toString().padLeft(2, '0')}/'
                '${date.month.toString().padLeft(2, '0')}/'
                '${date.year}',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _lockedField(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline, size: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      child: Text(
        value,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
      ),
    );
  }

  // ── Fila 2: campos condicionales según tipo ──────────────────────────────
  Widget _buildDetailsRow(BuildContext context) {
    final referenceLabel = switch (voucherTypeCode) {
      'TC' => 'Nro. Factura',
      'TK' => 'Nro. Pedido',
      _ => 'Nro. Referencia',
    };
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 700;

    if (isNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CofiDropdownInput(
            isLoading: isInitLoading,
            items: employees,
            initialValue: employeeId,
            label: 'Empleado',
            prefixIcon: Icons.store_mall_directory,
            onChanged: onEmployeeChanged,
          ),
          if (isIncome) ...[
            const SizedBox(height: 10),
            CofiDropdownInput(
              isLoading: isInitLoading,
              items: suppliers,
              initialValue: supplierId,
              label: 'Proveedor',
              prefixIcon: Icons.store_outlined,
              onChanged: onSupplierChanged,
            ),
          ],
          if (voucherTypeCode == 'TK') ...[
            const SizedBox(height: 10),
            CofiDropdownInput(
              isLoading: isInitLoading,
              items: customers,
              initialValue: customerId,
              label: 'Cliente',
              prefixIcon: Icons.person_outline,
              onChanged: onCustomerChanged,
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CofiTextInput(
              controller: refMovController,
              labelText: referenceLabel,
              prefixIcon: Icons.receipt_outlined,
            ),
          ),
          if (voucherTypeCode == 'TK' || voucherTypeCode == 'TC') ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: CofiDropdownInput(
                items: paymentOptions,
                initialValue: paymentTypeId,
                label: 'Forma de pago',
                prefixIcon: Icons.payments_outlined,
                onChanged: onPaymentTypeChanged,
              ),
            ),
            if (paymentTypeId == 2) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: CofiTextInput(
                  controller: creditDaysController,
                  labelText: 'Días crédito',
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  prefixIcon: Icons.calendar_month_outlined,
                ),
              ),
            ],
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: CofiDropdownInput(
            isLoading: isInitLoading,
            items: employees,
            initialValue: employeeId,
            label: 'Empleado',
            prefixIcon: Icons.store_mall_directory,
            onChanged: onEmployeeChanged,
          ),
        ),
        const SizedBox(width: 12),
        if (isIncome) ...[
          Expanded(
            flex: 2,
            child: CofiDropdownInput(
              isLoading: isInitLoading,
              items: suppliers,
              initialValue: supplierId,
              label: 'Proveedor',
              prefixIcon: Icons.store_outlined,
              onChanged: onSupplierChanged,
            ),
          ),
        ],
        if (voucherTypeCode == 'TK') ...[
          Expanded(
            flex: 2,
            child: CofiDropdownInput(
              isLoading: isInitLoading,
              items: customers,
              initialValue: customerId,
              label: 'Cliente',
              prefixIcon: Icons.person_outline,
              onChanged: onCustomerChanged,
            ),
          ),
        ],
        const SizedBox(width: 12),
        Expanded(
          child: CofiTextInput(
            controller: refMovController,
            labelText: referenceLabel,
            prefixIcon: Icons.receipt_outlined,
          ),
        ),
        if (voucherTypeCode == 'TK' || voucherTypeCode == 'TC') ...[
          const SizedBox(width: 12),
          Expanded(
            child: CofiDropdownInput(
              items: paymentOptions,
              initialValue: paymentTypeId,
              label: 'Forma de pago',
              prefixIcon: Icons.payments_outlined,
              onChanged: onPaymentTypeChanged,
            ),
          ),
          const SizedBox(width: 12),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: paymentTypeId == 2
                ? Row(
                    children: [
                      SizedBox(
                        width: 130,
                        child: CofiTextInput(
                          controller: creditDaysController,
                          labelText: 'Días crédito',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          prefixIcon: Icons.calendar_month_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ],
    );
  }

  // ── Fila del producto generado (salida Colores y Auxiliares) ──────────
  Widget _buildGenerateProductRow(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 700;

    if (isNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CofiDropdownInput(
            isLoading: isInitLoading,
            items: finishedProducts,
            initialValue: finishProductId,
            label: 'PRODUCTO TERMINADO *',
            prefixIcon: Icons.inventory_2_outlined,
            onChanged: onProductChanged,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CofiTextInput(
              labelText: 'Partida',
              prefixIcon: Icons.qr_code_2_outlined,
              controller: lotController,
              validator: CofiValidators.required,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CofiTextInput(
              labelText: 'Cantidad [Madejas]',
              prefixIcon: Icons.numbers_outlined,
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              validator: CofiValidators.numeric,
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: CofiDropdownInput(
            isLoading: isInitLoading,
            items: finishedProducts,
            initialValue: finishProductId,
            label: 'PRODUCTO TERMINADO *',
            prefixIcon: Icons.inventory_2_outlined,
            onChanged: onProductChanged,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          flex: 1,
          child: CofiTextInput(
            labelText: 'Partida',
            prefixIcon: Icons.qr_code_2_outlined,
            controller: lotController,
            validator: CofiValidators.required,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          flex: 1,
          child: CofiTextInput(
            labelText: 'Cantidad [Madejas]',
            prefixIcon: Icons.numbers_outlined,
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            validator: CofiValidators.numeric,
          ),
        ),
      ],
    );
  }
}
