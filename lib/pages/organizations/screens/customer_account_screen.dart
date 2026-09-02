import 'package:cofigril_app/models/business/customer_account_model.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/services/business/customer_account_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/widgets/business/account_filters_bar.dart';
import 'package:cofigril_app/widgets/business/account_summary_card.dart';
import 'package:cofigril_app/widgets/business/account_transactions_table.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/pdf_filter_viewer_dialog.dart';
import 'package:cofigril_app/widgets/dialog/pdf_viewer_dialog.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomerAccountScreen extends StatefulWidget {
  final String customerName;
  final int customerId;

  const CustomerAccountScreen({
    super.key,
    required this.customerName,
    required this.customerId,
  });

  @override
  State<CustomerAccountScreen> createState() => _CustomerAccountScreenState();
}

class _CustomerAccountScreenState extends State<CustomerAccountScreen> {
  final _service = CustomerAccountService();
  final _movementService = MovementService();

  CustomerAccountModel? _account;
  List<TransactionModel> _transactions = [];
  bool _isLoading = true;
  String? _errorMessage;
  AccountFilters _filters = const AccountFilters();

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  Future<void> _loadAccount() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final account = await _service.getAll(widget.customerId);
      final transactions = await _service.getTransactions(
        account.id,
        search: _filters.searchText,
        type: _filters.transactionType?.value,
        startDate: _filters.dateRange?.start,
        endDate: _filters.dateRange?.end,
      );
      if (mounted) {
        setState(() {
          _account = account;
          _transactions = transactions;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorMessage = 'No se pudo cargar la cuenta del cliente. $e',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadTransactions() async {
    if (_account == null) return;
    try {
      final transactions = await _service.getTransactions(
        _account!.id,
        search: _filters.searchText,
        type: _filters.transactionType?.value,
        startDate: _filters.dateRange?.start,
        endDate: _filters.dateRange?.end,
      );
      if (mounted) {
        setState(() {
          _transactions = transactions;
        });
      }
    } catch (e) {
      debugPrint('Error cargando transacciones: $e');
    }
  }

  List<TransactionModel> get _allTransactions {
    final list = List<TransactionModel>.from(_transactions);
    list.sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
    return list;
  }

  void _editTransaction(TransactionModel transaction) {
    // TODO: abrir diálogo de edición del movimiento y refrescar con
    // _loadAccount() al guardar.
  }

  void _deleteTransaction(TransactionModel transaction) {
    // TODO: abrir diálogo de edición del movimiento y refrescar con
    // _loadAccount() al guardar.
  }

  void _viewDocument(TransactionModel transaction) {
    // TODO: abrir diálogo de edición del movimiento y refrescar con
    // _loadAccount() al guardar.
  }

  Future<void> _viewMovement(TransactionModel transaction) async {
    try {
      final bytes = await _movementService.getPdf(transaction.movementId ?? 0);
      if (!mounted) return;
      await PdfViewerDialog.show(context, bytes: bytes, title: 'Movimiento');
    } catch (_) {}
  }

  void _showAccountStatePdfDialog(BuildContext context) {
    DateTimeRange? dateRange;

    PdfFilterViewerDialog.show(
      context,
      title: 'Estado de Cuenta',
      fileName: 'estado_cuenta_${widget.customerId}.pdf',
      filterChild: StatefulBuilder(
        builder: (context, setFilterState) {
          final theme = Theme.of(context);
          final cs = theme.colorScheme;

          String dateText = 'Todas las fechas';
          if (dateRange != null) {
            final start = DateFormat('dd/MM/yyyy').format(dateRange!.start);
            final end = DateFormat('dd/MM/yyyy').format(dateRange!.end);
            dateText = '$start - $end';
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: cs.primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.person_outline, size: 20, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cliente',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            widget.customerName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Rango de fechas',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(now.year - 10),
                    lastDate: DateTime(now.year + 2),
                    initialDateRange: dateRange,
                  );
                  if (picked != null) {
                    setFilterState(() => dateRange = picked);
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: InputDecorator(
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.date_range_outlined, size: 20),
                    suffixIcon: dateRange != null
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              setFilterState(() => dateRange = null);
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(dateText),
                ),
              ),
            ],
          );
        },
      ),
      onGeneratePdf: () async {
        return await _service.getAccountStatePdf(
          customersId: [widget.customerId],
          startDate: dateRange?.start,
          endDate: dateRange?.end,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cuenta de ${widget.customerName}'),
        actions: [
          TextButton.icon(
            onPressed: () => _showAccountStatePdfDialog(context),
            icon: const Icon(Icons.picture_as_pdf, size: 18),
            label: const Text('Obtener estado de cuenta'),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _loadAccount,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _ErrorState(message: _errorMessage!, onRetry: _loadAccount);
    }

    final account = _account;
    if (account == null) {
      return const _ErrorState(
        message: 'Este cliente aún no tiene una cuenta registrada.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAccount,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AccountSummaryCard(
                    accountHolderName: account.customerName,
                    accountHolderLabel: 'Cliente',
                    currentBalance: account.currentBalance,
                    balanceLabel: 'Saldo por Cobrar',
                    status: account.status,
                    creditLimit: account.creditLimit,
                    lastMovementDate: account.lastMovementDate,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Historial de Movimientos',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AccountFiltersBar(
                        initialFilters: _filters,
                        onChanged: (filters) {
                          setState(() => _filters = filters);
                          _loadTransactions();
                        },
                      ),
                      Row(
                        children: [
                          CofiActionButton(
                            text: 'Agregar pago',
                            icon: Icons.add_circle_outline,
                            onPressed: () {},
                          ),
                          SizedBox(width: 15),
                          CofiActionButton(
                            text: 'Generar Documento',
                            icon: Icons.receipt_long_rounded,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 300),
                    child: AccountTransactionsTable(
                      transactions: _allTransactions,
                      onEdit: _editTransaction,
                      onDelete: _deleteTransaction,
                      onViewDocument: _viewDocument,
                      onViewMovement: _viewMovement,
                    ),
                  ),
                  const SizedBox(height: 80), // espacio para el FAB
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _ErrorState({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onRetry,
                child: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
