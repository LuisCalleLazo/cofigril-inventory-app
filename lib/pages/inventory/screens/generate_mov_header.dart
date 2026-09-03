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
  final TextEditingController descriptionController;
  final TextEditingController creditDaysController;
  final TextEditingController refMovController;
  final TextEditingController folderController;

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

  /// Email del usuario autenticado que genera el movimiento.
  final String currentUserEmail;

  const MovHeaderForm({
    super.key,
    required this.numberController,
    required this.exchangeRateController,
    required this.descriptionController,
    required this.creditDaysController,
    required this.folderController,
    required this.date,
    required this.paymentTypeId,
    required this.isInitLoading,
    required this.voucherTypesList,
    required this.warehouses,
    required this.suppliers,
    required this.customers,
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
    required this.refMovController,
    required this.employees,
    required this.onEmployeeChanged,
    this.currentUserEmail = '',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (currentUserEmail.isNotEmpty) ...[
          _buildUserBadge(context),
          const SizedBox(height: 16),
        ],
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

  // ── Badge de usuario activo ──────────────────────────────────────────────
  Widget _buildUserBadge(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary.withValues(alpha: 0.12),
            cs.secondary.withValues(alpha: 0.08),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.primary.withValues(alpha: 0.25), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.verified_user_outlined,
              size: 16,
              color: cs.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Generado por',
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.55),
                    fontSize: 10,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  currentUserEmail,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: cs.primary.withValues(alpha: 0.3),
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 7, color: Colors.green.shade400),
                const SizedBox(width: 5),
                Text(
                  'Sesión activa',
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w500,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
          width: 200,
          child: CofiTextInput(
            controller: folderController,
            labelText: 'Telonario',
            keyboardType: TextInputType.text,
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
        Expanded(
          flex: 1,
          child: CofiDropdownInput(
            isLoading: isInitLoading,
            items: employees,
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
              label: 'Proveedor',
              prefixIcon: Icons.store_outlined,
              onChanged: onSupplierChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CofiTextInput(
              controller: refMovController,
              labelText: 'Nro. Referencia',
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
          const SizedBox(width: 12),
          Expanded(
            child: CofiTextInput(
              controller: refMovController,
              labelText: 'Nro. Pedido',
              prefixIcon: Icons.receipt_outlined,
            ),
          ),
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
        ],
      ],
    );
  }
}
