// lib/models/enums/payment_method_enum.dart

enum PaymentMethodEnum {
  bankTransfer(0, 'Transferencia bancaria'),
  cash(1, 'Efectivo'),
  check(3, 'Cheque'),
  debitCard(4, 'Tarjeta de débito'),
  creditCard(5, 'Tarjeta de crédito'),
  qr(6, 'QR'),
  mobileWallet(7, 'Billetera móvil'),
  other(8, 'Otro');

  final int value;
  final String label;

  const PaymentMethodEnum(this.value, this.label);

  static PaymentMethodEnum fromValue(int value) {
    return PaymentMethodEnum.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaymentMethodEnum.other,
    );
  }
}
