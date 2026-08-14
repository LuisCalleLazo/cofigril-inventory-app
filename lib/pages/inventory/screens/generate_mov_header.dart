import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Widget de formulario de la cabecera del movimiento.
/// Recibe todos los datos y callbacks del estado padre [GenerateMovScreen]
/// para mantener una sola fuente de verdad.
class MovHeaderForm extends StatelessWidget {
  // Controllers
  final TextEditingController numberController;
  final TextEditingController exchangeRateController;
  final TextEditingController invoiceNumberController;
  final TextEditingController descriptionController;
  final TextEditingController creditDaysController;

  // Estado de la cabecera
  final DateTime date;
  final int? paymentTypeId;
  final bool isInitLoading;

  // Listas de dropdowns
  final List<CofiDropdownItem> voucherTypesList;
  final List<CofiDropdownItem> warehouses;
  final List<CofiDropdownItem> suppliers;
  final List<CofiDropdownItem> customers;
  final List<CofiDropdownItem> employees;
  final List<CofiDropdownItem> paymentOptions;

  // Flags del tipo de comprobante
  final bool isIncome;
  final bool isEgress;
  final bool withDetails;

  // Callbacks
  final VoidCallback onSelectDate;
  final ValueChanged<int?> onVoucherTypeChanged;
  final ValueChanged<int?> onWarehouseChanged;
  final ValueChanged<int?> onSupplierChanged;
  final ValueChanged<int?> onCustomerChanged;
  final ValueChanged<int?> onPaymentTypeChanged;
  final ValueChanged<int?> onEmployeeChanged;

  const MovHeaderForm({
    super.key,
    required this.numberController,
    required this.exchangeRateController,
    required this.invoiceNumberController,
    required this.descriptionController,
    required this.creditDaysController,
    required this.date,
    required this.paymentTypeId,
    required this.isInitLoading,
    required this.voucherTypesList,
    required this.warehouses,
    required this.suppliers,
    required this.customers,
    required this.employees,
    required this.paymentOptions,
    required this.isIncome,
    required this.isEgress,
    required this.withDetails,
    required this.onSelectDate,
    required this.onVoucherTypeChanged,
    required this.onWarehouseChanged,
    required this.onSupplierChanged,
    required this.onCustomerChanged,
    required this.onPaymentTypeChanged,
    required this.onEmployeeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildRow1(context),
        if (withDetails) ...[
          const SizedBox(height: 14),
          _buildDetailsRow(context),
        ],
        const SizedBox(height: 14),
        CofiTextInput(
          controller: descriptionController,
          labelText: 'Descripción',
          hintText: 'Observaciones o descripción del movimiento...',
          prefixIcon: Icons.notes_outlined,
          maxLines: 2,
          minLines: 2,
        ),
      ],
    );
  }

  // ── Fila 1: Número | Tipo | Almacén | T.Cambio | Fecha ──────────────────
  Widget _buildRow1(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: CofiTextInput(
            controller: numberController,
            labelText: 'Número',
            keyboardType: TextInputType.number,
            readOnly: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: CofiDropdownInput(
            isLoading: isInitLoading,
            items: voucherTypesList,
            label: 'Tipo de movimiento *',
            onChanged: onVoucherTypeChanged,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: CofiDropdownInput(
            isLoading: isInitLoading,
            items: warehouses,
            label: 'Almacén *',
            onChanged: onWarehouseChanged,
          ),
        ),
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

  // ── Fila 2: campos condicionales según tipo ──────────────────────────────
  Widget _buildDetailsRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isIncome) ...[
          Expanded(
            flex: 2,
            child: CofiDropdownInput(
              isLoading: isInitLoading,
              items: suppliers,
              label: 'Proveedor',
              prefixIcon: Icons.store_outlined,
              onChanged: onSupplierChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CofiTextInput(
              controller: invoiceNumberController,
              labelText: 'Nro. Factura',
              prefixIcon: Icons.receipt_outlined,
            ),
          ),
        ] else if (isEgress) ...[
          Expanded(
            flex: 2,
            child: CofiDropdownInput(
              isLoading: isInitLoading,
              items: customers,
              label: 'Cliente',
              prefixIcon: Icons.person_outline,
              onChanged: onCustomerChanged,
            ),
          ),
          // const SizedBox(width: 12),
          // Expanded(
          //   child: CofiTextInput(
          //     controller: invoiceNumberController,
          //     labelText: 'Nro. Pedido',
          //     prefixIcon: Icons.receipt_outlined,
          //   ),
          // ),
        ],
        if (isIncome || isEgress) ...[
          const SizedBox(width: 12),
          Expanded(
            child: CofiDropdownInput(
              items: paymentOptions,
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
          Expanded(
            child: CofiDropdownInput(
              isLoading: isInitLoading,
              items: employees,
              label: 'Vendedor',
              prefixIcon: Icons.badge_outlined,
              onChanged: onEmployeeChanged,
            ),
          ),
        ],
      ],
    );
  }
}
