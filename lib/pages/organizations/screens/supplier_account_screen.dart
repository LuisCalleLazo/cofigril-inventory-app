import 'package:cofigril_app/models/business/supplier_account_model.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/services/business/supplier_account_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/widgets/business/account_filters_bar.dart';
import 'package:cofigril_app/widgets/business/account_summary_card.dart';
import 'package:cofigril_app/widgets/business/account_transactions_table.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/pdf_viewer_dialog.dart';
import 'package:flutter/material.dart';

class SupplierAccountScreen extends StatefulWidget {
  final int supplierId;
  final String supplierName;

  const SupplierAccountScreen({
    super.key,
    required this.supplierId,
    required this.supplierName,
  });

  @override
  State<SupplierAccountScreen> createState() => _SupplierAccountScreenState();
}

class _SupplierAccountScreenState extends State<SupplierAccountScreen> {
  final _service = SupplierAccountService();
  final _movementService = MovementService();

  SupplierAccountModel? _account;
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
      final account = await _service.getAll(widget.supplierId);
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
          () => _errorMessage = 'No se pudo cargar la cuenta del proveedor. $e',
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
      if (!context.mounted) return;
      await PdfViewerDialog.show(context, bytes: bytes, title: 'Movimiento');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cuenta de ${widget.supplierName}'),
        actions: [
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
        message: 'Este proveedor aún no tiene una cuenta registrada.',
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
                    accountHolderName: widget.supplierName,
                    accountHolderLabel: 'Proveedor',
                    currentBalance: account.currentBalance,
                    balanceLabel: 'Saldo por Pagar',
                    status: account.status,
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
