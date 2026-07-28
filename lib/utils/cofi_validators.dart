
// ═══════════════════════════════════════════════════════════════
//  HELPER DE VALIDACIONES
// ═══════════════════════════════════════════════════════════════

class CofiValidators {
  CofiValidators._();

  /// Campo obligatorio
  static String? required(String? value, {String? message}) {
    if (value == null || value.trim().isEmpty) {
      return message ?? 'Este campo es obligatorio';
    }
    return null;
  }

  /// Correo electrónico válido
  static String? email(String? value, {String? message}) {
    if (value == null || value.isEmpty) return null;
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value)) {
      return message ?? 'Ingresa un correo válido';
    }
    return null;
  }

  /// Longitud mínima
  static String? minLength(String? value, int min, {String? message}) {
    if (value == null || value.isEmpty) return null;
    if (value.length < min) {
      return message ?? 'Mínimo $min caracteres';
    }
    return null;
  }

  /// Longitud máxima
  static String? maxLength(String? value, int max, {String? message}) {
    if (value == null || value.isEmpty) return null;
    if (value.length > max) {
      return message ?? 'Máximo $max caracteres';
    }
    return null;
  }

  /// Solo números
  static String? numeric(String? value, {String? message}) {
    if (value == null || value.isEmpty) return null;
    if (double.tryParse(value) == null) {
      return message ?? 'Solo se permiten números';
    }
    return null;
  }

  /// Confirmación de contraseña (match con otro controller)
  static String? match(String? value, String matchValue, {String? message}) {
    if (value == null || value.isEmpty) return null;
    if (value != matchValue) {
      return message ?? 'Los valores no coinciden';
    }
    return null;
  }

  /// Patrón personalizado
  static String? pattern(String? value, RegExp regex, {String? message}) {
    if (value == null || value.isEmpty) return null;
    if (!regex.hasMatch(value)) {
      return message ?? 'Formato inválido';
    }
    return null;
  }

  /// Componer múltiples validadores (se ejecutan en orden)
  static String? compose(
    String? value,
    List<String? Function(String?)> validators,
  ) {
    for (final validator in validators) {
      final result = validator(value);
      if (result != null) return result;
    }
    return null;
  }
}
