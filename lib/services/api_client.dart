import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'device/client_ip_service.dart';
import 'local_storage_service.dart';
import 'session_service.dart';

class ApiClient {
  ApiClient._();

  /// Clave de `Options.extra`: si es `true` la respuesta no cuenta como
  /// actividad del usuario (no reinicia el timer de inactividad).
  static const String skipActivityKey = 'skipActivity';

  /// URL base de la API (termina en `api/`). La usa también SignalR.
  static String get baseUrl => _baseUrl;

  static String get _baseUrl {
    if (kIsWeb) {
      return const String.fromEnvironment(
        'API_URL',
        defaultValue: 'https://cofigril.duckdns.org/api/',
      );
    }
    return dotenv.env['API_URL']!;
  }

  static final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: _baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        )
        ..interceptors.add(AuthInterceptor(baseUrl: _baseUrl))
        ..interceptors.add(
          LogInterceptor(requestBody: true, responseBody: true),
        );
}

/// Interceptor que maneja:
/// - Adjuntar Bearer token a cada request
/// - Registrar actividad del usuario en cada respuesta exitosa
/// - Refrescar automáticamente el access token cuando el servidor retorna 401
/// - Cerrar sesión y notificar al SessionService si el refresh falla
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.baseUrl});

  final String baseUrl;

  /// Indica si ya hay un refresh en curso para evitar refreshes simultáneos.
  bool _isRefreshing = false;

  /// Cola de requests pendientes mientras se está haciendo el refresh.
  final List<_PendingRequest> _pendingRequests = [];

  /// Dio interno sin interceptors para hacer el refresh sin entrar en loop infinito.
  late final Dio _refreshDio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // ── onRequest ──────────────────────────────────────────────────────────────

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await LocalStorageService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    // IPv4 local del dispositivo para auditoría (IpAction en la API)
    options.headers.addAll(await ClientIpService.headers());
    handler.next(options);
  }

  // ── onResponse ─────────────────────────────────────────────────────────────

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    // Registrar actividad en cada respuesta exitosa del servidor, salvo las
    // peticiones automáticas (p. ej. el sondeo de notificaciones), que no son
    // actividad del usuario y no deben evitar el cierre por inactividad.
    if (response.requestOptions.extra[ApiClient.skipActivityKey] != true) {
      await SessionService.instance.recordActivity();
    }
    handler.next(response);
  }

  // ── onError ────────────────────────────────────────────────────────────────

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Solo intentamos refresh en respuestas 401
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    // Evitar intentar refresh en los propios endpoints de auth
    final path = err.requestOptions.path;
    if (path.contains('auth/refresh') || path.contains('auth/login')) {
      handler.next(err);
      return;
    }

    if (_isRefreshing) {
      // Ya hay un refresh en curso: encolar este request y esperar
      final completer = Completer<Response>();
      _pendingRequests.add(_PendingRequest(err.requestOptions, completer));
      try {
        final response = await completer.future;
        handler.resolve(response);
      } catch (e) {
        handler.next(err);
      }
      return;
    }

    // ── Iniciar refresh ──────────────────────────────────────────────────────
    _isRefreshing = true;

    final refreshed = await _attemptRefresh();

    if (refreshed) {
      // Reintentar el request original con el nuevo token
      try {
        final response = await _retry(err.requestOptions);
        await _resolveQueue();
        handler.resolve(response);
      } on DioException catch (retryErr) {
        _rejectQueue(retryErr);
        handler.next(retryErr);
      }
    } else {
      // Refresh falló → cerrar sesión
      _rejectQueue(err);
      await _handleSessionExpired();
      handler.next(err);
    }

    _isRefreshing = false;
  }

  // ── Helpers privados ───────────────────────────────────────────────────────

  /// Llama a `POST auth/refresh` y actualiza los tokens en local storage.
  /// Retorna `true` si el refresh fue exitoso.
  Future<bool> _attemptRefresh() async {
    try {
      final accessToken = await LocalStorageService.getAccessToken();
      final refreshToken = await LocalStorageService.getRefreshToken();

      if (accessToken == null || refreshToken == null) return false;

      final response = await _refreshDio.post(
        'auth/refresh',
        data: {'accessToken': accessToken, 'refreshToken': refreshToken},
        options: Options(headers: await ClientIpService.headers()),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        if (data['success'] == true && data['data'] != null) {
          final authData = data['data'] as Map<String, dynamic>;
          final userName = await LocalStorageService.getUserDisplayName();
          await LocalStorageService.saveSession(
            accessToken: authData['accessToken']?.toString() ?? '',
            refreshToken: authData['refreshToken']?.toString() ?? '',
            userJson: userName,
          );
          debugPrint('[AuthInterceptor] ✅ Token refrescado correctamente.');
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint('[AuthInterceptor] ❌ Error al refrescar token: $e');
      return false;
    }
  }

  /// Reintenta un request adjuntando el nuevo token almacenado.
  Future<Response> _retry(RequestOptions options) async {
    final newToken = await LocalStorageService.getAccessToken();
    final newOptions = options.copyWith(
      headers: {...options.headers, 'Authorization': 'Bearer $newToken'},
    );
    return ApiClient.dio.fetch(newOptions);
  }

  /// Resuelve todos los requests encolados con el nuevo token.
  Future<void> _resolveQueue() async {
    final requests = List.of(_pendingRequests);
    _pendingRequests.clear();
    for (final pending in requests) {
      try {
        final response = await _retry(pending.options);
        pending.completer.complete(response);
      } catch (e) {
        pending.completer.completeError(e);
      }
    }
  }

  /// Rechaza todos los requests encolados.
  void _rejectQueue(DioException err) {
    final requests = List.of(_pendingRequests);
    _pendingRequests.clear();
    for (final pending in requests) {
      pending.completer.completeError(err);
    }
  }

  /// Limpia la sesión local y notifica al [SessionService] para redirigir.
  Future<void> _handleSessionExpired() async {
    debugPrint('[AuthInterceptor] 🔒 Refresh falló. Cerrando sesión.');
    await LocalStorageService.clearSession();
    SessionService.instance.notifyAuthError();
  }
}

/// Wrapper de un request pendiente durante el proceso de refresh.
class _PendingRequest {
  const _PendingRequest(this.options, this.completer);
  final RequestOptions options;
  final Completer<Response> completer;
}
