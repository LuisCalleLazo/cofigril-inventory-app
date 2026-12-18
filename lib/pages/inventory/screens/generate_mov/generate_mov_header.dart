import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
import 'package:cofigril_app/models/inventory/warehouse_locations_list_model.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/utils/inventory_category.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_object_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_object_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Widget de formulario de la cabecera del movimiento.
/// Recibe todos los datos y callbacks del estado padre [GenerateMovScreen]
/// para mantener una sola fuente de verdad.
class MovHeaderForm extends StatefulWidget {
  // Controllers
  final TextEditingController numberController;
  final TextEditingController exchangeRateController;
  final TextEditingController descriptionController;
  final TextEditingController creditDaysController;
  final TextEditingController refMovController;
  final TextEditingController folderController;
  final TextEditingController lotController;
  final TextEditingController amountController;

  // Estado de la cabecera
  final DateTime date;
  final int? paymentTypeId;
  final int? supplierId;
  final int? customerId;
  final int? employeeId;
  final int? finishProductId;
  final bool isInitLoading;
  final VoucherTypeModel? voucherTypeSelected;
  final WarehouseLocationsListModel? warehouseSelected;
  final bool isLoadingWarehouse;

  // Listas de dropdowns
  final List<VoucherTypeModel> voucherTypes;
  final List<WarehouseLocationsListModel> warehouses;
  final List<CofiDropdownItem> suppliers;
  final List<CofiDropdownItem> customers;
  final List<CofiDropdownItem> employees;
  final List<CofiDropdownItem> paymentOptions;
  final List<CofiDropdownItem> finishedProducts;

  // Flags del tipo de comprobante
  final bool isIncome;
  final bool isEgress;
  final bool withDetails;

  // Callbacks
  final VoidCallback onSelectDate;
  final ValueChanged<int?> onSupplierChanged;
  final ValueChanged<int?> onCustomerChanged;
  final ValueChanged<int?> onPaymentTypeChanged;
  final ValueChanged<int?> onEmployeeChanged;
  final ValueChanged<int?> onProductChanged;
  final ValueChanged<VoucherTypeModel?> onVoucherTypeChanged;
  final ValueChanged<WarehouseLocationsListModel?> onWarehouseChanged;

  /// Email del usuario autenticado que genera el movimiento.
  final String currentUserEmail;

  const MovHeaderForm({
    super.key,
    required this.numberController,
    required this.exchangeRateController,
    required this.finishedProducts,
    required this.descriptionController,
    required this.creditDaysController,
    required this.folderController,
    required this.date,
    required this.paymentTypeId,
    this.supplierId,
    this.customerId,
    this.employeeId,
    this.finishProductId,
    required this.isInitLoading,
    required this.voucherTypes,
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
    required this.isLoadingWarehouse,
    this.voucherTypeSelected,
    this.warehouseSelected,
    required this.lotController,
    required this.amountController,
    required this.onProductChanged,
  });

  @override
  State<MovHeaderForm> createState() => _MovHeaderFormState();
}

class _MovHeaderFormState extends State<MovHeaderForm> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.currentUserEmail.isNotEmpty) ...[
          _buildUserBadge(context),
          const SizedBox(height: 16),
        ],
        _buildRow1(context),
        if (widget.withDetails) ...[
          const SizedBox(height: 14),
          _buildDetailsRow(context),
        ],
        if (widget.voucherTypeSelected?.code == 'TO' &&
            widget.warehouseSelected?.category ==
                ProductCategoryEnum.dyesAndAuxiliaries) ...[
          const SizedBox(height: 14),
          _buildGenerateProductRow(context),
        ],
        const SizedBox(height: 14),
        CofiTextInput(
          controller: widget.descriptionController,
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
                  widget.currentUserEmail,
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
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 700;

    if (isNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: double.infinity,
            child: CofiTextInput(
              controller: widget.numberController,
              labelText: 'Número',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) {
                final required = CofiValidators.required(v);
                if (required != null) return required;
                return null;
              },
            ),
          ),
          const SizedBox(height: 10),
          CofiObjectDropdownInput<VoucherTypeModel>(
            items: CofiObjectDropdownItem.fromObjectList<VoucherTypeModel>(
              widget.voucherTypes,
              idSelector: (p) => p.id,
              labelSelector: (p) => "${p.code} - ${p.name}",
              subtitleSelector: (p) =>
                  p.voucherCategory == VoucherCategoryEnum.income
                  ? "INGRESO"
                  : "SALIDA",
            ),
            label: 'Tipo de movimiento *',
            initialValue: widget.voucherTypeSelected == null
                ? null
                : CofiObjectDropdownItem.fromObject<VoucherTypeModel>(
                    widget.voucherTypeSelected!,
                    idSelector: (p) => p.id,
                    labelSelector: (p) => "${p.code} - ${p.name}",
                    subtitleSelector: (p) =>
                        p.voucherCategory == VoucherCategoryEnum.income
                        ? "INGRESO"
                        : "SALIDA",
                  ),
            isLoading: widget.isInitLoading,
            onChanged: (item) => widget.onVoucherTypeChanged(item?.object),
          ),
          const SizedBox(height: 10),
          CofiObjectDropdownInput<WarehouseLocationsListModel>(
            items:
                CofiObjectDropdownItem.fromObjectList<
                  WarehouseLocationsListModel
                >(
                  widget.warehouses,
                  idSelector: (p) => p.id,
                  labelSelector: (p) => p.name,
                ),
            label: 'Almacén *',
            initialValue: widget.warehouseSelected == null
                ? null
                : CofiObjectDropdownItem.fromObject<
                    WarehouseLocationsListModel
                  >(
                    widget.warehouseSelected!,
                    idSelector: (p) => p.id,
                    labelSelector: (p) => p.name,
                  ),
            isLoading: widget.isLoadingWarehouse,
            onChanged: (item) => widget.onWarehouseChanged(item?.object),
          ),
          if (widget.voucherTypeSelected?.code == 'TK' ||
              widget.voucherTypeSelected?.code == 'TA' ||
              widget.voucherTypeSelected?.code == 'TO') ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: CofiTextInput(
                controller: widget.folderController,
                labelText: 'Telonario',
                keyboardType: TextInputType.text,
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CofiTextInput(
              controller: widget.exchangeRateController,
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
              onTap: widget.onSelectDate,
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
                  '${widget.date.day.toString().padLeft(2, '0')}/'
                  '${widget.date.month.toString().padLeft(2, '0')}/'
                  '${widget.date.year}',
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
          child: CofiTextInput(
            controller: widget.numberController,
            labelText: 'Número',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) {
              final required = CofiValidators.required(v);
              if (required != null) return required;
              return null;
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: CofiObjectDropdownInput<VoucherTypeModel>(
            items: CofiObjectDropdownItem.fromObjectList<VoucherTypeModel>(
              widget.voucherTypes,
              idSelector: (p) => p.id,
              labelSelector: (p) => "${p.code} - ${p.name}",
              subtitleSelector: (p) =>
                  p.voucherCategory == VoucherCategoryEnum.income
                  ? "INGRESO"
                  : "SALIDA",
            ),
            label: 'Tipo de movimiento *',
            initialValue: widget.voucherTypeSelected == null
                ? null
                : CofiObjectDropdownItem.fromObject<VoucherTypeModel>(
                    widget.voucherTypeSelected!,
                    idSelector: (p) => p.id,
                    labelSelector: (p) => "${p.code} - ${p.name}",
                    subtitleSelector: (p) =>
                        p.voucherCategory == VoucherCategoryEnum.income
                        ? "INGRESO"
                        : "SALIDA",
                  ),
            isLoading: widget.isInitLoading,
            onChanged: (item) => widget.onVoucherTypeChanged(item?.object),
          ),
        ),
        const SizedBox(width: 12),

        Expanded(
          flex: 2,
          child: CofiObjectDropdownInput<WarehouseLocationsListModel>(
            items:
                CofiObjectDropdownItem.fromObjectList<
                  WarehouseLocationsListModel
                >(
                  widget.warehouses,
                  idSelector: (p) => p.id,
                  labelSelector: (p) => p.name,
                ),
            label: 'Almacén *',
            initialValue: widget.warehouseSelected == null
                ? null
                : CofiObjectDropdownItem.fromObject<
                    WarehouseLocationsListModel
                  >(
                    widget.warehouseSelected!,
                    idSelector: (p) => p.id,
                    labelSelector: (p) => p.name,
                  ),
            isLoading: widget.isLoadingWarehouse,
            onChanged: (item) => widget.onWarehouseChanged(item?.object),
          ),
        ),
        if (widget.voucherTypeSelected?.code == 'TK' ||
            widget.voucherTypeSelected?.code == 'TA' ||
            widget.voucherTypeSelected?.code == 'TO') ...[
          const SizedBox(width: 12),
          SizedBox(
            width: 200,
            child: CofiTextInput(
              controller: widget.folderController,
              labelText: 'Telonario',
              keyboardType: TextInputType.text,
            ),
          ),
        ],
        const SizedBox(width: 12),
        SizedBox(
          width: 130,
          child: CofiTextInput(
            controller: widget.exchangeRateController,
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
            onTap: widget.onSelectDate,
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
                '${widget.date.day.toString().padLeft(2, '0')}/'
                '${widget.date.month.toString().padLeft(2, '0')}/'
                '${widget.date.year}',
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Fila 2: campos condicionales según tipo ──────────────────────────────
  Widget _buildDetailsRow(BuildContext context) {
    final referenceLabel = switch (widget.voucherTypeSelected?.code) {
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
            isLoading: widget.isInitLoading,
            items: widget.employees,
            label: 'Empleado',
            prefixIcon: Icons.store_mall_directory,
            initialValue: widget.employeeId,
            onChanged: widget.onEmployeeChanged,
          ),
          if (widget.isIncome) ...[
            const SizedBox(height: 10),
            CofiDropdownInput(
              isLoading: widget.isInitLoading,
              items: widget.suppliers,
              label: 'Proveedor',
              prefixIcon: Icons.store_outlined,
              initialValue: widget.supplierId,
              onChanged: widget.onSupplierChanged,
            ),
          ],
          if (widget.voucherTypeSelected?.code == 'TK') ...[
            const SizedBox(height: 10),
            CofiDropdownInput(
              isLoading: widget.isInitLoading,
              items: widget.customers,
              label: 'Cliente',
              prefixIcon: Icons.person_outline,
              initialValue: widget.customerId,
              onChanged: widget.onCustomerChanged,
            ),
          ],
          const SizedBox(height: 10),
          CofiTextInput(
            controller: widget.refMovController,
            labelText: referenceLabel,
            prefixIcon: Icons.receipt_outlined,
          ),
          if (widget.voucherTypeSelected?.code == 'TK' ||
              widget.voucherTypeSelected?.code == 'TC') ...[
            const SizedBox(height: 10),
            CofiDropdownInput(
              items: widget.paymentOptions,
              label: 'Forma de pago',
              prefixIcon: Icons.payments_outlined,
              initialValue: widget.paymentTypeId,
              onChanged: widget.onPaymentTypeChanged,
            ),
            if (widget.paymentTypeId == 2) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: CofiTextInput(
                  controller: widget.creditDaysController,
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
            isLoading: widget.isInitLoading,
            items: widget.employees,
            label: 'Empleado',
            prefixIcon: Icons.store_mall_directory,
            initialValue: widget.employeeId,
            onChanged: widget.onEmployeeChanged,
          ),
        ),

        const SizedBox(width: 12),
        if (widget.isIncome) ...[
          Expanded(
            flex: 2,
            child: CofiDropdownInput(
              isLoading: widget.isInitLoading,
              items: widget.suppliers,
              label: 'Proveedor',
              prefixIcon: Icons.store_outlined,
              initialValue: widget.supplierId,
              onChanged: widget.onSupplierChanged,
            ),
          ),
        ],
        if (widget.voucherTypeSelected?.code == 'TK') ...[
          Expanded(
            flex: 2,
            child: CofiDropdownInput(
              isLoading: widget.isInitLoading,
              items: widget.customers,
              label: 'Cliente',
              prefixIcon: Icons.person_outline,
              initialValue: widget.customerId,
              onChanged: widget.onCustomerChanged,
            ),
          ),
        ],
        const SizedBox(width: 12),
        Expanded(
          child: CofiTextInput(
            controller: widget.refMovController,
            labelText: referenceLabel,
            prefixIcon: Icons.receipt_outlined,
          ),
        ),
        if (widget.voucherTypeSelected?.code == 'TK' ||
            widget.voucherTypeSelected?.code == 'TC') ...[
          const SizedBox(width: 12),
          Expanded(
            child: CofiDropdownInput(
              items: widget.paymentOptions,
              label: 'Forma de pago',
              prefixIcon: Icons.payments_outlined,
              initialValue: widget.paymentTypeId,
              onChanged: widget.onPaymentTypeChanged,
            ),
          ),
          const SizedBox(width: 12),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: widget.paymentTypeId == 2
                ? Row(
                    children: [
                      SizedBox(
                        width: 130,
                        child: CofiTextInput(
                          controller: widget.creditDaysController,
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

  // ── Fila 2: campos condicionales según tipo ──────────────────────────────
  Widget _buildGenerateProductRow(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 700;

    if (isNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CofiDropdownInput(
            isLoading: widget.isInitLoading,
            items: widget.finishedProducts,
            label: 'PRODUCTO TERMINADO *',
            prefixIcon: Icons.inventory_2_outlined,
            initialValue: widget.finishProductId,
            onChanged: widget.onProductChanged,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CofiTextInput(
              labelText: "Partida",
              prefixIcon: Icons.qr_code_2_outlined,
              controller: widget.lotController,

              validator: CofiValidators.required,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CofiTextInput(
              labelText: "Cantidad [Madejas]",
              prefixIcon: Icons.numbers_outlined,
              controller: widget.amountController,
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
            isLoading: widget.isInitLoading,
            items: widget.finishedProducts,
            label: 'PRODUCTO TERMINADO *',
            prefixIcon: Icons.inventory_2_outlined,
            initialValue: widget.finishProductId,
            onChanged: widget.onProductChanged,
          ),
        ),
        SizedBox(width: 14),
        Expanded(
          flex: 1,
          child: CofiTextInput(
            labelText: "Partida",
            prefixIcon: Icons.qr_code_2_outlined,
            controller: widget.lotController,

            validator: CofiValidators.required,
          ),
        ),
        SizedBox(width: 14),
        Expanded(
          flex: 1,
          child: CofiTextInput(
            labelText: "Cantidad [Madejas]",
            prefixIcon: Icons.numbers_outlined,
            controller: widget.amountController,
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
