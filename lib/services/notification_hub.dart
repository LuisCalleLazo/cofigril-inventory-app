import 'dart:async';

import 'package:cofigril_app/services/api_client.dart';
import 'package:cofigril_app/services/local_storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';

/// Conexión SignalR con `api/hubs/notifications` (NotificationHub en la API).
///
/// El servidor solo manda la señal `NotificationsChanged`, sin datos: al
/// recibirla se llama a [onChanged] para que se vuelva a pedir la bandeja por
/// HTTP (allí se filtra por permisos).
///
/// - Reconexión automática; si se agota, se vuelve a intentar cada
///   [retryDelay] mientras no se llame a [dispose].
/// - Tras reconectar, o cuando falla la conexión, también se llama a
///   [onChanged]: se recupera lo que llegó mientras estaba caída y, si el
///   token venció, la petición HTTP lo refresca para el siguiente intento.
class NotificationHub {
  NotificationHub({required this.onChanged});

  static const String changedEvent = 'NotificationsChanged';
  static const Duration retryDelay = Duration(seconds: 30);

  final VoidCallback onChanged;

  HubConnection? _connection;
  Timer? _retryTimer;
  bool _disposed = false;

  Future<void> connect() async {
    if (_disposed || _connection != null) return;

    final connection = HubConnectionBuilder()
        .withUrl(
          '${ApiClient.baseUrl}hubs/notifications',
          options: HttpConnectionOptions(
            // Directo por WebSocket: sin negociación ni otros transportes
            transport: HttpTransportType.WebSockets,
            skipNegotiation: true,
            // Se lee en cada (re)conexión: así usa el token refrescado
            accessTokenFactory: () async =>
                await LocalStorageService.getAccessToken() ?? '',
          ),
        )
        .withAutomaticReconnect(retryDelays: [0, 2000, 5000, 10000, 30000])
        .build();

    connection.on(changedEvent, (_) => onChanged());
    connection.onreconnected(({connectionId}) => onChanged());
    connection.onclose(({error}) {
      // Se agotaron los reintentos automáticos (o se cerró por error)
      if (!_disposed) _scheduleRetry();
    });

    _connection = connection;
    await _start(isRetry: false);
  }

  Future<void> _start({required bool isRetry}) async {
    final connection = _connection;
    if (_disposed || connection == null) return;
    if (connection.state != HubConnectionState.Disconnected) return;

    try {
      await connection.start();
      if (isRetry) onChanged();
    } catch (e) {
      debugPrint('[NotificationHub] No se pudo conectar: $e');
      if (_disposed) return;
      onChanged();
      _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    _retryTimer = Timer(retryDelay, () => _start(isRetry: true));
  }

  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    final connection = _connection;
    _connection = null;
    try {
      await connection?.stop();
    } catch (e) {
      debugPrint('[NotificationHub] Error al cerrar: $e');
    }
  }
}
