import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Clave fija en SharedPreferences para el borrador del movimiento.
const _kDraftKey = 'generate_mov_draft';

/// Serializa y deserializa el estado del formulario de generación de movimientos.
/// Compatible con Linux, Windows y Web (todos soportados por shared_preferences).
class GenerateMovDraftService {
  const GenerateMovDraftService();

  /// Persiste [draft] como JSON en SharedPreferences.
  Future<void> save(Map<String, dynamic> draft) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kDraftKey, jsonEncode(draft));
    } catch (_) {
      // No interrumpir el flujo si el guardado falla
    }
  }

  /// Carga el borrador guardado. Devuelve `null` si no existe o está corrupto.
  Future<Map<String, dynamic>?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kDraftKey);
      if (raw == null) return null;
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Elimina el borrador guardado.
  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kDraftKey);
    } catch (_) {}
  }
}
