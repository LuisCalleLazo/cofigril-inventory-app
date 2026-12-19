import 'package:cofigril_app/models/business/payment_document_list_model.dart';
import 'package:cofigril_app/models/business/supplier_account_model.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/models/paged_result.dart';
import 'package:cofigril_app/pages/organizations/dialogs/generate_payment_document_dialog.dart';
import 'package:cofigril_app/pages/organizations/dialogs/ledger_excel_dialog.dart';
import 'package:cofigril_app/services/business/supplier_account_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/widgets/business/account_controls_bar.dart';
import 'package:cofigril_app/widgets/business/account_filters_bar.dart';
import 'package:cofigril_app/widgets/business/account_summary_card.dart';
import 'package:cofigril_app/widgets/business/account_transactions_table.dart';
import 'package:cofigril_app/widgets/business/payment_documents_table.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/dialog/pdf_viewer_dialog.dart';
import 'package:flutter/material.dart';

enum _AccountView { transactions, documents }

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
  /// Ancho por debajo del cual los controles se apilan (teléfono).
  static const _narrowWidth = 600.0;

  final _service = SupplierAccountService();
  final _movementService = MovementService();

  SupplierAccountModel? _account;
  PagedResult<TransactionModel>? _transactions;
  int _pageSize = 10;
  List<PaymentDocumentModel> _documents = [];
  bool _isLoadingList = false;
  _AccountView _view = _AccountView.transactions;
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
      if (mounted) {
        setState(() => _account = account);
      }
      await _loadList();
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

  /// Sin [page] se muestra la última página: las transacciones más recientes.
  Future<void> _loadList({int? page}) async {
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
            page: page,
            pageSize: _pageSize,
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
        holderId: widget.supplierId,
        accountId: _account!.id,
        isSupplier: true,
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

  Future<void> _showLedgerExcelDialog() => showLedgerExcelDialog(
    context,
    title: 'Debe y haber - ${widget.supplierName}',
    fileName: 'debe_haber_${widget.supplierId}.xlsx',
    initialDateRange: _filters.dateRange,
    onGenerate: (_, {startDate, endDate}) => _service.getTransactionsExcel(
      [widget.supplierId],
      startDate: startDate,
      endDate: endDate,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cuenta de ${widget.supplierName}'),
        actions: [
          IconButton(
            tooltip: 'Exportar debe y haber a Excel',
            onPressed: _showLedgerExcelDialog,
            icon: const Icon(Icons.table_view_outlined),
          ),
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
          final isNarrow = constraints.maxWidth < _narrowWidth;
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(isNarrow ? 12 : 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AccountSummaryCard(
                    accountHolderName: widget.supplierName,
                    accountHolderLabel: 'Proveedor',
                    currentBalance: account.currentBalance,
                    balanceLabel: 'Saldo por Pagar',
                    status: account.status,
                  ),
                  const SizedBox(height: 20),
                  AccountControlsBar(
                    stacked: isNarrow,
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
                  AccountControlsBar(
                    stacked: isNarrow,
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
                                holderId: widget.supplierId,
                                accountId: _account!.id,
                                isSupplier: true,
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
                            page: _transactions,
                            onPageChanged: (page) => _loadList(page: page),
                            onPageSizeChanged: (size) {
                              setState(() => _pageSize = size);
                              _loadList();
                            },
                            onViewDocument: _viewDocument,
                            onViewMovement: _viewMovement,
                          )
                        : PaymentDocumentsTable(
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
