/// Formateador simple de moneda para no depender del paquete `intl`.
/// Si el proyecto ya usa `intl`, se puede reemplazar por
/// `NumberFormat.currency(locale: 'es_BO', symbol: 'Bs. ')`.
class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(double value, {String symbol = 'Bs. '}) {
    final isNegative = value < 0;
    final absValue = value.abs();
    final fixed = absValue.toStringAsFixed(2);
    final parts = fixed.split('.');
    final integerPart = parts[0];
    final decimalPart = parts[1];

    final buffer = StringBuffer();
    for (int i = 0; i < integerPart.length; i++) {
      final reverseIndex = integerPart.length - i;
      buffer.write(integerPart[i]);
      final isThousandBoundary = reverseIndex > 1 && reverseIndex % 3 == 1;
      if (isThousandBoundary) buffer.write(',');
    }

    final sign = isNegative ? '-' : '';
    return '$sign$symbol${buffer.toString()}.$decimalPart';
  }
}
