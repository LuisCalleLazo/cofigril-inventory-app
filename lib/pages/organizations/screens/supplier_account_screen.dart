import 'package:cofigril_app/models/business/supplier_account_model.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/services/business/supplier_account_service.dart';
import 'package:cofigril_app/widgets/business/account_filters_bar.dart';
import 'package:cofigril_app/widgets/business/account_summary_card.dart';
import 'package:cofigril_app/widgets/business/account_transactions_table.dart';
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

  SupplierAccountModel? _account;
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
      setState(() => _account = account);
    } catch (e) {
      setState(
        () => _errorMessage = 'No se pudo cargar la cuenta del proveedor.',
      );
      print(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<TransactionModel> get _allTransactions {
    final transactions = List<TransactionModel>.from(
      _account?.transactions ?? const [],
    );
    transactions.sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
    return transactions;
  }

  List<TransactionModel> get _filteredTransactions =>
      _allTransactions.where(_filters.matches).toList();

  void _registerPayment() {
    // TODO: abrir diálogo para registrar un pago (supplierPayment) y
    // refrescar la cuenta al finalizar con _loadAccount().
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Registrar pago'),
        content: const Text(
          'Aquí se integrará el formulario de registro de pago a proveedor.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _editTransaction(TransactionModel transaction) {
    // TODO: abrir diálogo de edición del movimiento y refrescar con
    // _loadAccount() al guardar.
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _registerPayment,
        icon: const Icon(Icons.add),
        label: const Text('Registrar pago'),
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
                    // SupplierAccountModel no trae el nombre; se usa el
                    // recibido por navegación.
                    accountHolderName: widget.supplierName,
                    accountHolderLabel: 'Proveedor',
                    currentBalance: account.currentBalance,
                    balanceLabel: 'Saldo por Pagar',
                    status: account.status,
                    // SupplierAccountModel no maneja límite de crédito ni
                    // fecha de último movimiento; se omiten esas filas.
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Historial de Movimientos',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AccountFiltersBar(
                    initialFilters: _filters,
                    onChanged: (filters) => setState(() => _filters = filters),
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 300),
                    child: AccountTransactionsTable(
                      transactions: _filteredTransactions,
                      onEdit: _editTransaction,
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
