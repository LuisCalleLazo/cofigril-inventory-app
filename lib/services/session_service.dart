import 'dart:async';
import 'package:flutter/widgets.dart';
import 'local_storage_service.dart';

/// Eventos posibles del estado de la sesión.
enum SessionEvent {
  /// El usuario sigue activo (actividad reciente detectada).
  active,

  /// La sesión expiró por inactividad.
  expiredByInactivity,

  /// La sesión fue cerrada por fallo en el refresh token.
  expiredByAuthError,
}

/// Servicio singleton que monitorea la inactividad del usuario
/// y emite eventos de sesión para que el router pueda reaccionar.
///
/// Usa [WidgetsBindingObserver] para detectar cuando la app vuelve
/// al frente (resume) y verificar la sesión INMEDIATAMENTE, cubriendo:
/// - App en background (minimizada) y vuelta al frente
/// - App completamente cerrada y reabierta (vía router redirect en main)
/// - Tab de navegador en background y vuelta al frente (web)
class SessionService with WidgetsBindingObserver {
  SessionService._();
  static final SessionService instance = SessionService._();

  /// Tiempo de inactividad antes de cerrar sesión (default 30 min).
  static const Duration defaultInactivityTimeout = Duration(minutes: 30);

  /// Intervalo en que el timer periódico verifica la inactividad.
  static const Duration _checkInterval = Duration(seconds: 60);

  Timer? _inactivityTimer;
  Duration _timeout = defaultInactivityTimeout;

  final StreamController<SessionEvent> _eventController =
      StreamController<SessionEvent>.broadcast();

  /// Stream que emite eventos de sesión. Escúchalo en el router o en widgets.
  Stream<SessionEvent> get events => _eventController.stream;

  // ── Control del monitor ────────────────────────────────────────────────────

  /// Inicia el monitor de sesión.
  /// Llama a esto una sola vez al arrancar la app (en `main()`).
  void startInactivityTimer([Duration? timeout]) {
    _timeout = timeout ?? defaultInactivityTimeout;
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer.periodic(_checkInterval, _checkInactivity);
    // Registrar observer de ciclo de vida para verificar al volver al frente
    WidgetsBinding.instance.addObserver(this);
    debugPrint('[SessionService] Monitor iniciado. Timeout: $_timeout');
  }

  /// Detiene el monitor (p.ej. al cerrar sesión manualmente).
  void stopTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
    WidgetsBinding.instance.removeObserver(this);
    debugPrint('[SessionService] Monitor detenido.');
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  /// Llamado automáticamente por Flutter cuando el estado del ciclo de vida
  /// de la app cambia. Cuando la app vuelve al frente ([AppLifecycleState.resumed]),
  /// se verifica la inactividad INMEDIATAMENTE sin esperar el tick del timer.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint('[SessionService] App resumida — verificando inactividad...');
      _checkInactivityNow();
    }
  }

  // ── Actividad ──────────────────────────────────────────────────────────────

  /// Registra actividad del usuario. Llamado desde el [AuthInterceptor] de Dio
  /// en cada respuesta exitosa del servidor.
  Future<void> recordActivity() async {
    await LocalStorageService.saveLastActivity();
  }

  // ── Expiración por error de auth ───────────────────────────────────────────

  /// Notifica que la sesión fue cerrada porque el refresh token falló.
  /// Lo llama el AuthInterceptor de Dio.
  void notifyAuthError() {
    debugPrint('[SessionService] Auth error: cerrando sesión.');
    _eventController.add(SessionEvent.expiredByAuthError);
  }

  // ── Lógica interna ─────────────────────────────────────────────────────────

  /// Verificación inmediata de inactividad. Se usa al volver al frente (resume).
  Future<void> _checkInactivityNow() async {
    final isAuth = await LocalStorageService.isAuthenticated();
    if (!isAuth) return;

    final expired = await LocalStorageService.isSessionExpiredByInactivity(
      _timeout,
    );

    if (expired) {
      debugPrint(
        '[SessionService] Sesión expirada al volver a la app. Cerrando.',
      );
      stopTimer();
      await LocalStorageService.clearSession();
      _eventController.add(SessionEvent.expiredByInactivity);
    } else {
      debugPrint('[SessionService] Sesión aún válida al volver al frente.');
    }
  }

  /// Verificación periódica (disparada por [Timer.periodic] cada 60 s).
  Future<void> _checkInactivity(Timer _) async {
    final isAuth = await LocalStorageService.isAuthenticated();
    if (!isAuth) return;

    final expired = await LocalStorageService.isSessionExpiredByInactivity(
      _timeout,
    );

    if (expired) {
      debugPrint('[SessionService] Sesión expirada por inactividad.');
      stopTimer();
      await LocalStorageService.clearSession();
      _eventController.add(SessionEvent.expiredByInactivity);
    }
  }

  // ── Dispose ────────────────────────────────────────────────────────────────

  void dispose() {
    stopTimer();
    _eventController.close();
  }
}
