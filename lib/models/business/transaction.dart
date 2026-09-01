enum TransactionEnum {
  openingBalance(1),

  sale(2),
  purchase(3),

  customerReceipt(4),
  supplierPayment(5),

  creditNote(6),
  debitNote(7),

  adjustment(8),
  refund(9);

  final int value;

  const TransactionEnum(this.value);

  static TransactionEnum fromValue(int value) {
    return TransactionEnum.values.firstWhere(
      (transaction) => transaction.value == value,
      orElse: () => TransactionEnum.adjustment,
    );
  }
}
