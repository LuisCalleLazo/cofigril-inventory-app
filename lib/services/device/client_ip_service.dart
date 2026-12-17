import 'client_ip_stub.dart' if (dart.library.io) 'client_ip_io.dart' as impl;

/// Obtiene la IPv4 local del dispositivo (ej: 192.168.0.12) para enviarla a
/// la API en cada petición (header `X-Client-Ip`).
///
/// - Escritorio / Android / iOS: se lee de las interfaces de red, no requiere
///   permisos adicionales.
/// - Web: el navegador no expone la IP local; devuelve null y la API usa la IP
///   desde la que llega la petición.
class ClientIpService {
  ClientIpService._();

  static const headerName = 'X-Client-Ip';

  static String? _cached;
  static DateTime? _cachedAt;

  /// La red puede cambiar (wifi distinto, VPN), por eso se refresca cada tanto.
  static const _ttl = Duration(minutes: 2);

  static Future<String?> getIp() async {
    final now = DateTime.now();
    if (_cachedAt != null && now.difference(_cachedAt!) < _ttl) {
      return _cached;
    }
    try {
      _cached = await impl.getLocalIpv4();
    } catch (_) {
      _cached = null;
    }
    _cachedAt = now;
    return _cached;
  }

  /// Headers listos para agregar a una petición (vacío si no hay IP).
  static Future<Map<String, String>> headers() async {
    final ip = await getIp();
    return ip == null ? {} : {headerName: ip};
  }
}
