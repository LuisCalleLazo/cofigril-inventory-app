import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const _kAccessToken = 'asa_access_token';
  static const _kRefreshToken = 'asa_refresh_token';
  static const _kUserJson = 'asa_user';
  static const _kLastActivity = 'asa_last_activity';
  static const _kApiUrl = 'asa_api_url';

  // ── Servidor ──────────────────────────────────────────────────────────────
  //
  // Es del dispositivo, no de la sesión: [clearSession] no la borra.

  static Future<String?> getApiUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kApiUrl);
  }

  static Future<void> saveApiUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kApiUrl, url);
  }

  static Future<void> clearApiUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kApiUrl);
  }

  // ── Última sección del menú (por usuario) ────────────────────────────────
  //
  // [clearSession] no la borra: al volver a entrar se abre donde se quedó.

  static String _lastRouteKey(String user) => 'asa_last_route_$user';

  static Future<String?> getLastRoute() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastRouteKey(await getUserDisplayName()));
  }

  static Future<void> saveLastRoute(String route) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastRouteKey(await getUserDisplayName()), route);
  }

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

  // ── Notificaciones (estado local por usuario) ────────────────────────────
  //
  // El "leído" no se guarda en la base de datos: se guarda aquí la lista de
  // Ids leídos. Además, la primera vez que el usuario usa la bandeja se guarda
  // el Id de la última notificación existente como punto de partida: todo lo
  // anterior no se le muestra (notificaciones pasadas no cuentan).

  static String _notifSinceKey(String user) => 'asa_notif_since_$user';
  static String _notifReadKey(String user) => 'asa_notif_read_$user';

  /// Id desde el cual se muestran notificaciones. `null` = primera vez.
  static Future<int?> getNotificationSinceId(String user) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_notifSinceKey(user));
  }

  static Future<void> saveNotificationSinceId(String user, int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_notifSinceKey(user), id);
  }

  static Future<Set<int>> getReadNotificationIds(String user) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_notifReadKey(user)) ?? const [];
    return list.map(int.tryParse).whereType<int>().toSet();
  }

  static Future<void> saveReadNotificationIds(String user, Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _notifReadKey(user),
      ids.map((e) => '$e').toList(),
    );
  }
}
