import 'package:cofigril_app/models/business/payment_document_list_model.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Tabla de documentos de pago de una cuenta (cliente o proveedor).
class PaymentDocumentsTable extends StatelessWidget {
  final List<PaymentDocumentModel> documents;
  final Future<void> Function(PaymentDocumentModel document) onViewDocument;
  final Future<void> Function(PaymentDocumentModel document) onEditDocument;
  final Future<void> Function(PaymentDocumentModel document) onDeleteDocument;

  const PaymentDocumentsTable({
    super.key,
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
      cardBreakpoint: 800,
      cardsScroll: false,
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
