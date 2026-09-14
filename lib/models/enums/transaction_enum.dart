// lib/models/enums/transaction_enum.dart
enum TransactionEnum {
  openingBalance(1, 'Saldo inicial'),
  sale(2, 'Venta'),
  purchase(3, 'Compra'),
  customerReceipt(4, 'Cobro a cliente'),
  supplierPayment(5, 'Pago a proveedor'),
  creditNote(6, 'Nota de crédito'),
  debitNote(7, 'Nota de débito'),
  adjustment(8, 'Ajuste'),
  refund(9, 'Reembolso');

  final int value;
  final String label;
  const TransactionEnum(this.value, this.label);
}
