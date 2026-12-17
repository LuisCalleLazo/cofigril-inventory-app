import 'package:cofigril_app/models/business/customer_account_model.dart';
import 'package:cofigril_app/models/business/payment_document_list_model.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/pages/organizations/dialogs/generate_payment_document_dialog.dart';
import 'package:cofigril_app/services/business/customer_account_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/widgets/business/account_filters_bar.dart';
import 'package:cofigril_app/widgets/business/account_summary_card.dart';
import 'package:cofigril_app/widgets/business/account_transactions_table.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:cofigril_app/widgets/dialog/pdf_filter_viewer_dialog.dart';
import 'package:cofigril_app/widgets/dialog/pdf_viewer_dialog.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum _AccountView { transactions, documents }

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
  List<PaymentDocumentModel> _documents = [];
  bool _isLoading = true;
  bool _isLoadingList = false;
  String? _errorMessage;
  AccountFilters _filters = const AccountFilters();
  _AccountView _view = _AccountView.transactions;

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
      if (mounted) {
        setState(() => _account = account);
      }
      await _loadList();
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

  Future<void> _loadList() async {
    if (_account == null) return;
    setState(() => _isLoadingList = true);
    try {
      switch (_view) {
        case _AccountView.transactions:
          final transactions = await _service.getTransactions(
            _account!.id,
            search: _filters.searchText,
            type: _filters.transactionType?.value,
            startDate: _filters.dateRange?.start,
            endDate: _filters.dateRange?.end,
          );
          if (mounted) setState(() => _transactions = transactions);
          break;
        case _AccountView.documents:
          final documents = await _service.getPaymentDocuments(
            _account!.id,
            search: _filters.searchText,
            startDate: _filters.dateRange?.start,
            endDate: _filters.dateRange?.end,
          );
          if (mounted) setState(() => _documents = documents);
          break;
      }
    } catch (e) {
      debugPrint('Error cargando lista: $e');
    } finally {
      if (mounted) setState(() => _isLoadingList = false);
    }
  }

  void _changeView(_AccountView view) {
    if (view == _view) return;
    setState(() => _view = view);
    _loadList();
  }

  /// Transacción de pago: muestra el documento de pago (con el detalle de
  /// cuánto se aplicó a cada movimiento).
  Future<void> _viewDocument(TransactionModel transaction) async {
    final documentId = transaction.documentId;
    if (documentId == null) return;
    await PdfViewerDialog.show(
      context,
      loadPdf: () => _service.getPaymentDocumentPdf(documentId),
      title: 'Documento de pago',
      fileName: 'documento_pago_$documentId.pdf',
    );
  }

  Future<void> _viewPaymentDocument(PaymentDocumentModel document) async {
    await PdfViewerDialog.show(
      context,
      loadPdf: () => _service.getPaymentDocumentPdf(document.id),
      title: 'Documento de pago N° ${document.number}',
      fileName: 'documento_pago_${document.number}.pdf',
    );
  }

  /// Abre el diálogo en modo edición. Al guardar se recarga la cuenta para
  /// reflejar el nuevo saldo y las transacciones recalculadas.
  Future<void> _editPaymentDocument(PaymentDocumentModel document) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => GeneratePaymentDocumentDialog(
        customerId: widget.customerId,
        customerAccountId: _account!.id,
        documentId: document.id,
      ),
    );
    if (saved == true) await _loadAccount();
  }

  Future<void> _deletePaymentDocument(PaymentDocumentModel document) async {
    final deleted = await CofiDialog.confirmAsync(
      context,
      title: 'Eliminar documento',
      subtitle: 'Se eliminará el documento N° ${document.number}.',
      confirmText: 'Eliminar',
      onConfirm: () => _service.delete(document.id),
    );

    if (deleted) await _loadAccount();
  }

  Future<void> _viewMovement(TransactionModel transaction) async {
    await PdfViewerDialog.show(
      context,
      loadPdf: () => _movementService.getPdf(transaction.movementId ?? 0),
      title: 'Movimiento',
    );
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _view == _AccountView.transactions
                            ? 'Historial de Movimientos'
                            : 'Documentos de Pago',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SegmentedButton<_AccountView>(
                        segments: const [
                          ButtonSegment(
                            value: _AccountView.transactions,
                            label: Text('Transacciones'),
                            icon: Icon(Icons.receipt_long_outlined),
                          ),
                          ButtonSegment(
                            value: _AccountView.documents,
                            label: Text('Documentos'),
                            icon: Icon(Icons.description_outlined),
                          ),
                        ],
                        selected: {_view},
                        onSelectionChanged: (selection) =>
                            _changeView(selection.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AccountFiltersBar(
                        initialFilters: _filters,
                        showTypeFilter: _view == _AccountView.transactions,
                        onChanged: (filters) {
                          setState(() => _filters = filters);
                          _loadList();
                        },
                      ),
                      if (_view == _AccountView.transactions)
                        CofiActionButton(
                          text: 'Generar Documento',
                          icon: Icons.receipt_long_rounded,
                          onPressed: () async {
                            final saved = await showDialog<bool>(
                              context: context,
                              builder: (_) => GeneratePaymentDocumentDialog(
                                customerId: widget.customerId,
                                customerAccountId: _account!.id,
                              ),
                            );
                            if (saved == true) await _loadAccount();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 300),
                    child: _isLoadingList
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : _view == _AccountView.transactions
                        ? AccountTransactionsTable(
                            transactions: _transactions,
                            onViewDocument: _viewDocument,
                            onViewMovement: _viewMovement,
                          )
                        : _PaymentDocumentsTable(
                            documents: _documents,
                            onViewDocument: _viewPaymentDocument,
                            onEditDocument: _editPaymentDocument,
                            onDeleteDocument: _deletePaymentDocument,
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

class _PaymentDocumentsTable extends StatelessWidget {
  final List<PaymentDocumentModel> documents;
  final Future<void> Function(PaymentDocumentModel document) onViewDocument;
  final Future<void> Function(PaymentDocumentModel document) onEditDocument;
  final Future<void> Function(PaymentDocumentModel document) onDeleteDocument;

  const _PaymentDocumentsTable({
    required this.documents,
    required this.onViewDocument,
    required this.onEditDocument,
    required this.onDeleteDocument,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '');

    return AsaPaginatedTable<PaymentDocumentModel>(
      data: documents,
      maxHeight: 800,
      idGetter: (d) => d.id,
      columns: [
        AsaTableColumn(
          key: 'number',
          label: 'N°',
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          valueGetter: (d) => d.number.toString(),
          sortValue: (d) => d.number,
          align: TextAlign.center,
        ),
        AsaTableColumn(
          key: 'documentDate',
          label: 'Fecha',
          valueGetter: (d) => DateFormat('dd/MM/yyyy').format(d.documentDate),
          sortValue: (d) => d.documentDate,
          align: TextAlign.center,
        ),
        AsaTableColumn(
          key: 'paymentMethod',
          label: 'Método de Pago',
          valueGetter: (d) => d.paymentMethod.label,
          sortValue: (d) => d.paymentMethod.label,
          align: TextAlign.center,
        ),
        AsaTableColumn(
          key: 'currency',
          label: 'Moneda',
          valueGetter: (d) => d.currency,
          sortValue: (d) => d.currency,
          align: TextAlign.center,
        ),
        AsaTableColumn(
          key: 'totalAmount',
          label: 'Total',
          valueGetter: (d) => currencyFormat.format(d.total),
          sortValue: (d) => d.total,
          align: TextAlign.center,
        ),
        AsaTableColumn(
          key: 'observation',
          label: 'Observación',
          valueGetter: (d) => d.observation ?? '-',
          sortValue: (d) => d.observation ?? '',
          align: TextAlign.center,
        ),
      ],
      actions: [
        AsaTableAction(
          label: 'Ver documento',
          icon: Icons.visibility_outlined,
          onPressed: (d) => onViewDocument(d),
        ),
        AsaTableAction(
          label: 'Editar documento',
          icon: Icons.edit,
          color: Colors.blue,
          onPressed: (d) => onEditDocument(d),
        ),
        AsaTableAction(
          label: 'Eliminar documento',
          icon: Icons.delete,
          color: Colors.red,
          onPressed: (d) => onDeleteDocument(d),
        ),
      ],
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
