/// Campo "Stock de alerta" de los formularios de producto.
/// Vacío o 0 = sin alerta. Acepta coma o punto decimal.
class StockAlertHelper {
  StockAlertHelper._();

  /// Texto del campo → valor a enviar (null = sin alerta).
  static double? parse(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    if (value == null || value <= 0) return null;
    return value;
  }

  /// Valor guardado → texto inicial del campo (sin ".0" sobrante).
  static String format(double? value) {
    if (value == null || value <= 0) return '';
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  static String? validate(String? text) {
    final raw = text?.trim() ?? '';
    if (raw.isEmpty) return null;
    final value = double.tryParse(raw.replaceAll(',', '.'));
    if (value == null) return 'Ingresa un número válido';
    if (value < 0) return 'No puede ser negativo';
    return null;
  }
}
