import 'package:cofigril_app/models/inventory/movement_with_debt.dart';
import 'package:cofigril_app/services/business/customer_account_service.dart';
import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_object_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_object_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/models/enums/payment_method_enum.dart';
import 'package:cofigril_app/models/enums/transaction_enum.dart';

/// Representa una fila editable de "movimiento a pagar". A diferencia de un
/// item ya "confirmado", esta fila se puede seguir editando (cambiar el
/// movimiento o el monto) en cualquier momento, incluso después de haber
/// agregado más filas.
class _PaymentRow {
  MovementWithDebtModel? movement;
  final TextEditingController amountController = TextEditingController();
  double? amount;
  String? amountError;

  void dispose() {
    amountController.dispose();
  }
}

class GeneratePaymentDocumentDialog extends StatefulWidget {
  final int customerId;
  final int customerAccountId;
  const GeneratePaymentDocumentDialog({
    super.key,
    required this.customerId,
    required this.customerAccountId,
  });

  @override
  State<GeneratePaymentDocumentDialog> createState() =>
      _GeneratePaymentDocumentDialogState();
}

class _GeneratePaymentDocumentDialogState
    extends State<GeneratePaymentDocumentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _employeeService = EmployeeService();
  final _movService = MovementService();
  final _paymentService = CustomerAccountService();

  final _paymentRefController = TextEditingController();
  final _exchangeRateController = TextEditingController();
  final _descriptionController = TextEditingController();

  PaymentMethodEnum? _selectedPaymentMethod;
  int? _selectedEmployeeId;
  DateTime _documentDate = DateTime.now();

  bool _creating = false;
  bool _loadingRate = true;
  List<CofiDropdownItem> _employees = [];
  bool _loadingEmployees = true;

  bool _loadingMovements = true;
  List<MovementWithDebtModel> _allMovements = [];

  final List<_PaymentRow> _rows = [_PaymentRow()];

  // Altura máxima visible de las filas de movimientos antes de hacer scroll.
  static const double _rowsMaxHeight = 260;

  @override
  void initState() {
    super.initState();
    _loadExchangeRate();
    _loadEmployees();
    _loadMovements();
  }

  @override
  void dispose() {
    _paymentRefController.dispose();
    _exchangeRateController.dispose();
    _descriptionController.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _loadExchangeRate() async {
    try {
      final rate = await _movService.getExchangeRate();
      _exchangeRateController.text = rate.toString();
    } catch (_) {
      // si falla, queda vacío y el usuario lo llena a mano
    } finally {
      if (mounted) setState(() => _loadingRate = false);
    }
  }

  Future<void> _loadEmployees() async {
    try {
      final list = await _employeeService.getList(null);
      if (mounted) setState(() => _employees = list);
    } catch (_) {
      // opcional: mostrar snackbar
    } finally {
      if (mounted) setState(() => _loadingEmployees = false);
    }
  }

  Future<void> _loadMovements() async {
    try {
      final list = await _movService.getMovementsWithDebt(widget.customerId);
      if (mounted) setState(() => _allMovements = list);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _loadingMovements = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _documentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _documentDate = picked);
    }
  }

  double? _parseAmount(String text) {
    if (text.trim().isEmpty) return null;
    return double.tryParse(text.trim().replaceAll(',', '.'));
  }

  String? _validateRowAmount(_PaymentRow row, double? amount) {
    if (row.movement == null) return null;
    if (amount == null) return 'Campo requerido';
    if (amount <= 0) return 'Debe ser mayor a 0';
    if (amount > row.movement!.debt) return 'No puede superar la deuda';
    return null;
  }

  /// Movimientos disponibles para el dropdown de una fila: todos los que no
  /// estén ya elegidos en OTRA fila (el propio movimiento de la fila se
  /// mantiene disponible para que no desaparezca de su propio dropdown).
  List<MovementWithDebtModel> _availableMovementsFor(_PaymentRow row) {
    final usedByOthers = _rows
        .where((r) => r != row && r.movement != null)
        .map((r) => r.movement!.id)
        .toSet();
    return _allMovements.where((m) => !usedByOthers.contains(m.id)).toList();
  }

  void _onRowMovementChanged(_PaymentRow row, MovementWithDebtModel? movement) {
    setState(() {
      row.movement = movement;
      if (movement != null) {
        // se precarga el monto máximo (la deuda) como referencia, el
        // usuario puede editarlo libremente
        row.amountController.text = movement.debt.toStringAsFixed(2);
        row.amount = movement.debt;
        row.amountError = null;
      } else {
        row.amountController.clear();
        row.amount = null;
        row.amountError = null;
      }
    });
  }

  void _onRowAmountChanged(_PaymentRow row, String text) {
    if (row.movement == null) return;
    final parsed = _parseAmount(text);

    // no dejar pasar el monto de la deuda: si se pasa, se recorta al límite
    if (parsed != null && parsed > row.movement!.debt) {
      final clamped = row.movement!.debt;
      final clampedText = clamped.toStringAsFixed(2);
      row.amountController.value = TextEditingValue(
        text: clampedText,
        selection: TextSelection.collapsed(offset: clampedText.length),
      );
      setState(() {
        row.amount = clamped;
        row.amountError = null;
      });
      return;
    }

    setState(() {
      row.amount = parsed;
      row.amountError = _validateRowAmount(row, parsed);
    });
  }

  void _addRow() {
    setState(() => _rows.add(_PaymentRow()));
  }

  void _removeRow(_PaymentRow row) {
    setState(() {
      if (_rows.length == 1) {
        // no se elimina la única fila, simplemente se limpia
        row.movement = null;
        row.amountController.clear();
        row.amount = null;
        row.amountError = null;
      } else {
        _rows.remove(row);
        row.dispose();
      }
    });
  }

  bool get _hasCompleteRow => _rows.any(
    (r) => r.movement != null && r.amount != null && r.amountError == null,
  );

  double get _totalToPay => _rows
      .where(
        (r) => r.movement != null && r.amount != null && r.amountError == null,
      )
      .fold(0.0, (sum, r) => sum + r.amount!);

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (!_hasCompleteRow) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos un movimiento')),
      );
      return;
    }

    setState(() => _creating = true);

    try {
      final transactions = _rows
          .where(
            (r) =>
                r.movement != null && r.amount != null && r.amountError == null,
          )
          .map((r) => {'movementId': r.movement!.id, 'amount': r.amount!})
          .toList();

      await _paymentService.registerDocumentPayment(
        customerAccountId: widget.customerAccountId,
        paymentMethod: _selectedPaymentMethod!.value,
        paymentRef: _paymentRefController.text.trim().isEmpty
            ? null
            : _paymentRefController.text.trim(),
        currency: 'BOB',
        exchangeRate: double.parse(_exchangeRateController.text),
        typeTransaction: TransactionEnum.customerReceipt.value,
        employeeId: _selectedEmployeeId!,
        documentDate: _documentDate,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        transactions: transactions,
      );

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() => _creating = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Widget _buildMovementRow(_PaymentRow row, ColorScheme cs) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 3,
          child: CofiObjectDropdownInput<MovementWithDebtModel>(
            items: CofiObjectDropdownItem.fromObjectList<MovementWithDebtModel>(
              _availableMovementsFor(row),
              idSelector: (p) => p.id,
              labelSelector: (p) => p.name,
            ),
            label: 'Movimiento',
            isLoading: _loadingMovements,
            initialValue: null,
            onChanged: (item) => _onRowMovementChanged(row, item?.object),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: CofiTextInput(
            controller: row.amountController,
            labelText: 'Monto a pagar',
            enabled: row.movement != null,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: (text) => _onRowAmountChanged(row, text),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Deuda pendiente',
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
              row.movement == null
                  ? '-'
                  : 'Bs. ${row.movement!.debt.toStringAsFixed(2)}',
              style: TextStyle(
                color: row.movement == null ? cs.onSurfaceVariant : cs.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 56,
          width: 56,
          child: OutlinedButton(
            onPressed: () => _removeRow(row),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Icon(Icons.close, size: 20, color: cs.error),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return CofiDialog(
      title: "Generar Documento de pago",
      subtitle: "Pago a mas de 1 movimiento",
      showCloseButton: true,
      maxWidth: 900,
      onCancel: () => Navigator.pop(context),
      onConfirm: _creating ? null : _submit,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ------- Cabecera -------
              Row(
                children: [
                  Expanded(
                    child: CofiDropdownInput(
                      items: PaymentMethodEnum.values
                          .map(
                            (e) =>
                                CofiDropdownItem(id: e.value, label: e.label),
                          )
                          .toList(),
                      prefixIcon: Icons.payments_outlined,
                      label: 'Método de pago',
                      validator: (v) => v == null ? 'Campo requerido' : null,
                      onChanged: (id) {
                        setState(() {
                          _selectedPaymentMethod = PaymentMethodEnum.values
                              .firstWhere((e) => e.value == id);
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CofiTextInput(
                      controller: _paymentRefController,
                      labelText: 'Nro. Cheque, Nro. de Qr, etc (Opcional)',
                      keyboardType: TextInputType.text,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CofiDropdownInput(
                      enabled: false,
                      initialValue: TransactionEnum.customerReceipt.value,
                      items: TransactionEnum.values
                          .map(
                            (e) =>
                                CofiDropdownItem(id: e.value, label: e.label),
                          )
                          .toList(),
                      prefixIcon: Icons.swap_horiz,
                      label: 'Tipo de transacción',
                      validator: (v) => v == null ? 'Campo requerido' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _loadingEmployees
                        ? const InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Empleado encargado',
                              border: OutlineInputBorder(),
                            ),
                            child: SizedBox(
                              height: 20,
                              child: Center(
                                child: SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : CofiDropdownInput(
                            items: _employees,
                            prefixIcon: Icons.badge_outlined,
                            label: 'Empleado',
                            validator: (v) =>
                                v == null ? 'Campo requerido' : null,
                            onChanged: (id) {
                              setState(() => _selectedEmployeeId = id);
                            },
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 150,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Moneda',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: cs.surfaceContainerHighest.withValues(
                          alpha: 0.4,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      child: const Row(
                        children: [
                          Text('🇧🇴', style: TextStyle(fontSize: 16)),
                          SizedBox(width: 8),
                          Text('BOB'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 130,
                    child: _loadingRate
                        ? const InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'T. Cambio',
                              border: OutlineInputBorder(),
                            ),
                            child: SizedBox(
                              height: 20,
                              child: Center(
                                child: SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : CofiTextInput(
                            controller: _exchangeRateController,
                            labelText: 'T. Cambio',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.,]'),
                              ),
                            ],
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Campo requerido';
                              }
                              return null;
                            },
                          ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 150,
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Fecha',
                          prefixIcon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: cs.surfaceContainerHighest.withValues(
                            alpha: 0.4,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        child: Text(
                          '${_documentDate.day.toString().padLeft(2, '0')}/'
                          '${_documentDate.month.toString().padLeft(2, '0')}/'
                          '${_documentDate.year}',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CofiTextInput(
                controller: _descriptionController,
                labelText: 'Descripción (Opcional)',
                keyboardType: TextInputType.text,
                maxLines: 2,
              ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 8),

              // ------- Filas de movimientos (todas editables) -------
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: _rowsMaxHeight),
                child: Scrollbar(
                  thumbVisibility: _rows.length > 3,
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(right: 4),
                    itemCount: _rows.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final row = _rows[index];
                      return KeyedSubtree(
                        key: ValueKey(row),
                        child: _buildMovementRow(row, cs),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _addRow,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Agregar movimiento'),
                ),
              ),

              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),

              // ------- Total -------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total a pagar',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Bs. ${_totalToPay.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
