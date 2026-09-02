import 'package:cofigril_app/models/business/transaction.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
import 'package:cofigril_app/utils/currency_formatter.dart';
import 'package:cofigril_app/utils/transaction_type_extension.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

/// Tabla de movimientos de una cuenta (cliente o proveedor), construida
/// sobre el `AsaTable<T>` existente en el proyecto. Reutilizable en ambas
/// pantallas ya que `TransactionModel` es común a ambos tipos de cuenta.
class AccountTransactionsTable extends StatelessWidget {
  final List<TransactionModel> transactions;

  /// Callback para editar un movimiento (p. ej. corregir descripción o
  /// anular un pago). Se deja el hook listo; la implementación del
  /// diálogo queda a cargo de la pantalla que lo use.
  final ValueChanged<TransactionModel>? onEdit;

  /// Callback para eliminar/anular un movimiento.
  final ValueChanged<TransactionModel>? onDelete;

  /// Callback para ver el documento origen (venta, compra, recibo, etc.)
  /// cuando `documentId` no es nulo.
  final ValueChanged<TransactionModel>? onViewDocument;
  final ValueChanged<TransactionModel>? onViewMovement;

  const AccountTransactionsTable({
    super.key,
    required this.transactions,
    this.onEdit,
    this.onDelete,
    this.onViewDocument,
    this.onViewMovement,
  });

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const _EmptyTransactionsState();
    }

    return AsaTable<TransactionModel>(
      data: transactions,
      idGetter: (t) => t.id,
      striped: true,
      columns: [
        AsaTableColumn(
          key: 'transactionDate',
          label: 'Fecha',
          align: TextAlign.center,
          valueGetter: (t) => _formatDate(t.transactionDate),
          sortValue: (t) => t.transactionDate,
        ),
        AsaTableColumn(
          key: 'transactionType',
          label: 'Tipo',
          align: TextAlign.center,
          cellBuilder: (context, t) =>
              _TransactionTypeChip(type: t.transactionType),
          sortValue: (t) => t.transactionType.label,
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
          align: TextAlign.center,
          valueGetter: (t) => t.debitAmount == 0
              ? '-'
              : CurrencyFormatter.format(t.debitAmount),
          sortValue: (t) => t.debitAmount,
        ),
        AsaTableColumn(
          key: 'assetAmount',
          label: 'Haber',
          align: TextAlign.center,
          valueGetter: (t) => t.assetAmount == 0
              ? '-'
              : CurrencyFormatter.format(t.assetAmount),
          sortValue: (t) => t.assetAmount,
        ),
        AsaTableColumn(
          key: 'balanceAfter',
          label: 'Saldo',
          align: TextAlign.center,
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          valueGetter: (t) => CurrencyFormatter.format(t.balanceAfter),
          sortValue: (t) => t.balanceAfter,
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

        if (onEdit != null)
          AsaTableAction(label: 'Editar', icon: Icons.edit, onPressed: onEdit!),

        if (onDelete != null)
          AsaTableAction(
            label: 'Eliminar',
            icon: Icons.delete,
            color: Colors.red,
            onPressed: onDelete!,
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
          Text(
            type.label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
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
