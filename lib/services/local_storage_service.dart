import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const _kAccessToken = 'asa_access_token';
  static const _kRefreshToken = 'asa_refresh_token';
  static const _kUserJson = 'asa_user';
  static const _kLastActivity = 'asa_last_activity';

  // ── Auth ──────────────────────────────────────────────────────────────────

  static Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String userJson,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAccessToken, accessToken);
    await prefs.setString(_kRefreshToken, refreshToken);
    await prefs.setString(_kUserJson, userJson);
    // Registrar actividad al iniciar sesión
    await prefs.setInt(_kLastActivity, DateTime.now().millisecondsSinceEpoch);
  }

  static Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kAccessToken);
    return token != null && token.isNotEmpty;
  }

  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kAccessToken);
  }

  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kRefreshToken);
  }

  static Future<String> getUserDisplayName() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString(_kUserJson);
    if (user == null) return 'Usuario';
    return user;
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAccessToken);
    await prefs.remove(_kRefreshToken);
    await prefs.remove(_kUserJson);
    await prefs.remove(_kLastActivity);
  }

  // ── Actividad / Inactividad ───────────────────────────────────────────────

  /// Registra el momento actual como última actividad del usuario.
  static Future<void> saveLastActivity() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kLastActivity, DateTime.now().millisecondsSinceEpoch);
  }

  /// Retorna la fecha de la última actividad registrada.
  static Future<DateTime?> getLastActivity() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_kLastActivity);
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Retorna `true` si el usuario lleva más de [timeout] sin actividad.
  static Future<bool> isSessionExpiredByInactivity(Duration timeout) async {
    final lastActivity = await getLastActivity();
    if (lastActivity == null) return false;
    return DateTime.now().difference(lastActivity) > timeout;
  }
}
