import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'local_storage_service.dart';

/// Dirección de la API. Única fuente de la URL base para toda la app.
///
/// Por defecto usa `API_URL` del `.env` (en web, la de `--dart-define`). Si el
/// usuario guarda otra dirección en este dispositivo, esa tiene prioridad.
class ApiConfig {
  ApiConfig._();

  static String? _customUrl;

  /// URL base en uso (termina en `/`).
  static String get baseUrl => _customUrl ?? defaultUrl;

  /// URL con la que se compiló la app.
  static String get defaultUrl {
    if (kIsWeb) {
      return const String.fromEnvironment(
        'API_URL',
        defaultValue: 'https://cofigril.duckdns.org/api/',
      );
    }
    return dotenv.env['API_URL']!;
  }

  static bool get isCustom => _customUrl != null;

  /// Lee la dirección guardada. Llamar en `main()` después de cargar el `.env`.
  static Future<void> load() async {
    final saved = await LocalStorageService.getApiUrl();
    _customUrl = saved == null ? null : normalize(saved);
  }

  /// Guarda [input] como dirección de la API y la aplica de inmediato.
  /// Lanza [FormatException] si no es válida.
  static Future<void> save(String input) async {
    final url = normalize(input);
    if (url == null) throw const FormatException('Dirección no válida');

    // Si es la de por defecto no se guarda: así se sigue usando la del .env
    if (url == normalize(defaultUrl)) return reset();

    await LocalStorageService.saveApiUrl(url);
    _customUrl = url;
  }

  /// Olvida la dirección guardada y vuelve a la de por defecto.
  static Future<void> reset() async {
    await LocalStorageService.clearApiUrl();
    _customUrl = null;
  }

  /// Completa lo que escribió el usuario: `midominio.com` →
  /// `https://midominio.com/api/`. Retorna `null` si no es válida.
  ///
  /// Sin protocolo se asume `https`, salvo `localhost` e IPs (red local), que
  /// usan `http`.
  static String? normalize(String input) {
    var text = input.trim();
    if (text.isEmpty) return null;

    if (!text.contains('://')) {
      final isLocal = RegExp(
        r'^(localhost|\d{1,3}(\.\d{1,3}){3})(:\d+)?(/|$)',
        caseSensitive: false,
      ).hasMatch(text);
      text = '${isLocal ? 'http' : 'https'}://$text';
    }

    final uri = Uri.tryParse(text);
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        !RegExp(
          r'^[A-Za-z0-9]([A-Za-z0-9._-]*[A-Za-z0-9])?$',
        ).hasMatch(uri.host) ||
        uri.port < 1 ||
        uri.port > 65535 ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return null;
    }

    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) segments.add('api');
    return uri.replace(pathSegments: [...segments, '']).toString();
  }
}
