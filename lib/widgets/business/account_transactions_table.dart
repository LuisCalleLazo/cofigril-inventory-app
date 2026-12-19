import 'package:cofigril_app/models/business/transaction.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/models/paged_result.dart';
import 'package:cofigril_app/utils/currency_formatter.dart';
import 'package:cofigril_app/utils/transaction_type_extension.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

/// Tabla de movimientos de una cuenta (cliente o proveedor), construida
/// sobre el `AsaPaginatedTable<T>` existente en el proyecto. Reutilizable en
/// ambas pantallas ya que `TransactionModel` es común a ambos tipos de cuenta.
///
/// Las columnas no se ordenan: el saldo es acumulado y solo se entiende por
/// fecha, que es el orden en que las devuelve la API.
class AccountTransactionsTable extends StatelessWidget {
  final PagedResult<TransactionModel>? page;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPageSizeChanged;

  /// Callback para ver el documento origen (venta, compra, recibo, etc.)
  /// cuando `documentId` no es nulo.
  final ValueChanged<TransactionModel>? onViewDocument;
  final ValueChanged<TransactionModel>? onViewMovement;

  const AccountTransactionsTable({
    super.key,
    required this.page,
    required this.onPageChanged,
    required this.onPageSizeChanged,
    this.onViewDocument,
    this.onViewMovement,
  });

  @override
  Widget build(BuildContext context) {
    final page = this.page;
    if (page == null || page.items.isEmpty) {
      return const _EmptyTransactionsState();
    }

    return AsaPaginatedTable<TransactionModel>(
      data: page.items,
      rowsPerPageOptions: const [10, 25, 50, 100],
      currentPage: page.page,
      pageSize: page.pageSize,
      totalRecords: page.totalRecords,
      totalPages: page.totalPages,
      hasPreviousPage: page.hasPreviousPage,
      hasNextPage: page.hasNextPage,
      onPageChanged: onPageChanged,
      onPageSizeChanged: onPageSizeChanged,
      idGetter: (t) => t.id,
      striped: true,
      // Con menos ancho las seis columnas no entran sin cortar los montos
      cardBreakpoint: 1040,
      cardsScroll: false,
      cardBuilder: (context, t, actions) => _TransactionCard(
        transaction: t,
        date: _formatDate(t.transactionDate),
        actions: actions,
      ),
      columns: [
        AsaTableColumn(
          key: 'transactionDate',
          label: 'Fecha',
          width: 125,
          align: TextAlign.center,
          valueGetter: (t) => _formatDate(t.transactionDate),
        ),
        AsaTableColumn(
          key: 'transactionType',
          label: 'Tipo',
          width: 180,
          align: TextAlign.center,
          cellBuilder: (context, t) =>
              _TransactionTypeChip(type: t.transactionType),
          valueGetter: (t) => t.transactionType.label,
        ),
        AsaTableColumn(
          key: 'description',
          label: 'Descripción',
          align: TextAlign.left,
          valueGetter: (t) => t.description ?? '-',
        ),
        AsaTableColumn(
          key: 'debitAmount',
          label: 'Debe',
          width: 165,
          align: TextAlign.center,
          valueGetter: (t) => t.debitAmount == 0
              ? '-'
              : CurrencyFormatter.format(t.debitAmount),
        ),
        AsaTableColumn(
          key: 'assetAmount',
          label: 'Haber',
          width: 165,
          align: TextAlign.center,
          valueGetter: (t) => t.assetAmount == 0
              ? '-'
              : CurrencyFormatter.format(t.assetAmount),
        ),
        AsaTableColumn(
          key: 'balanceAfter',
          label: 'Saldo',
          width: 165,
          align: TextAlign.center,
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          valueGetter: (t) => CurrencyFormatter.format(t.balanceAfter),
        ),
      ],
      actions: [
        if (onViewDocument != null)
          AsaTableAction(
            label: 'Ver documento',
            icon: Icons.description_outlined,
            color: Colors.blueAccent,
            enabled: (t) => t.documentId != null,
            onPressed: onViewDocument!,
          ),

        if (onViewMovement != null)
          AsaTableAction(
            label: 'Ver movimiento',
            icon: Icons.picture_as_pdf,
            color: Colors.orange,
            enabled: (t) => t.movementId != null,
            onPressed: onViewMovement!,
          ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }
}

/// Transacción en pantallas angostas: los mismos datos de la tabla.
class _TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  final String date;
  final Widget actions;

  const _TransactionCard({
    required this.transaction,
    required this.date,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final t = transaction;

    Widget amount(String label, double value, {bool bold = false}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: muted),
        Text(
          CurrencyFormatter.format(value),
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: bold ? FontWeight.bold : null,
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: _TransactionTypeChip(type: t.transactionType),
              ),
            ),
            const SizedBox(width: 8),
            Text(date, style: muted),
          ],
        ),
        const SizedBox(height: 8),
        Text(t.description ?? '-', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 24,
                runSpacing: 8,
                children: [
                  if (t.debitAmount != 0) amount('Debe', t.debitAmount),
                  if (t.assetAmount != 0) amount('Haber', t.assetAmount),
                  amount('Saldo', t.balanceAfter, bold: true),
                ],
              ),
            ),
            actions,
          ],
        ),
      ],
    );
  }
}

class _TransactionTypeChip extends StatelessWidget {
  final TransactionEnum type;
  const _TransactionTypeChip({required this.type});

  @override
  Widget build(BuildContext context) {
    final color = type.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(type.icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              type.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTransactionsState extends StatelessWidget {
  const _EmptyTransactionsState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 48,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'No hay movimientos que coincidan con los filtros aplicados',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
