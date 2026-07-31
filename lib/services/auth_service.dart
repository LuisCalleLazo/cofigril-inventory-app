import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'local_storage_service.dart';

class AuthService {
  static String get _baseUrl {
    if (kIsWeb) {
      return const String.fromEnvironment(
        'API_URL',
        defaultValue: 'https://cofigril.duckdns.org/api/',
      );
    }

    return dotenv.env['API_URL']!;
  }

  /// Login con la API real
  static Future<AuthResult> login({
    required String email,
    required String password,
    required String userIp,
  }) async {
    try {
      final url = Uri.parse('${_baseUrl}auth/login');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Verificar si la respuesta tiene el formato esperado
        if (data['success'] == true && data['data'] != null) {
          final authData = data['data'];

          // Guardar la sesión con los tokens reales
          await LocalStorageService.saveSession(
            accessToken: authData['accessToken'] ?? '',
            refreshToken: authData['refreshToken'] ?? '',
            userJson: jsonEncode({'email': email, 'name': 'Usuario'}),
          );

          // Obtener el nombre del usuario desde el localStorage
          final userName = await LocalStorageService.getUserDisplayName();
          final userEmail = await LocalStorageService.getUserEmail();

          return AuthResult.success(userName: userName, userEmail: userEmail);
        } else {
          // Si la respuesta tiene error en el campo success
          return AuthResult.failure(
            data['message'] ?? 'Error en la autenticación.',
          );
        }
      } else {
        // Manejar errores HTTP
        String errorMessage = 'Error en el servidor';
        try {
          final errorData = jsonDecode(response.body);
          errorMessage =
              errorData['message'] ??
              errorData['error'] ??
              'Error en la autenticación.';
        } catch (e) {
          errorMessage =
              'Error en la autenticación. Código: ${response.statusCode}';
        }
        return AuthResult.failure(errorMessage);
      }
    } catch (e) {
      debugPrint(e.toString());
      return AuthResult.failure('Error de conexión. Verifica tu internet.');
    }
  }

  /// Registrar nuevo usuario
  static Future<AuthResult> register({
    required String name,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/auth/register');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'lastName': lastName,
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['data'] != null) {
          final authData = data['data'];

          // Guardar la sesión automáticamente después del registro
          await LocalStorageService.saveSession(
            accessToken: authData['accessToken'] ?? '',
            refreshToken: authData['refreshToken'] ?? '',
            userJson: jsonEncode({'email': email, 'name': '$name $lastName'}),
          );

          // Obtener el nombre del usuario desde el localStorage
          final userName = await LocalStorageService.getUserDisplayName();
          final userEmail = await LocalStorageService.getUserEmail();

          return AuthResult.success(userName: userName, userEmail: userEmail);
        } else {
          return AuthResult.failure(data['message'] ?? 'Error en el registro.');
        }
      } else {
        String errorMessage = 'Error en el registro';
        try {
          final errorData = jsonDecode(response.body);
          errorMessage =
              errorData['message'] ??
              errorData['error'] ??
              'Error en el registro.';
        } catch (e) {
          errorMessage = 'Error en el registro. Código: ${response.statusCode}';
        }
        return AuthResult.failure(errorMessage);
      }
    } catch (e) {
      return AuthResult.failure('Error de conexión. Verifica tu internet.');
    }
  }

  /// Refrescar token
  static Future<bool> refreshToken() async {
    try {
      final accessToken = await LocalStorageService.getAccessToken();
      final refreshToken = await LocalStorageService.getRefreshToken();

      if (accessToken == null || refreshToken == null) return false;

      final url = Uri.parse('${_baseUrl}auth/refresh');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'accessToken': accessToken,
          'refreshToken': refreshToken,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['data'] != null) {
          final authData = data['data'];

          // Actualizar los tokens
          final userJson = await LocalStorageService.getUser();
          if (userJson != null) {
            await LocalStorageService.saveSession(
              accessToken: authData['accessToken'] ?? '',
              refreshToken: authData['refreshToken'] ?? '',
              userJson: jsonEncode(userJson),
            );
          }

          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Cerrar sesión
  static Future<void> logout() async {
    try {
      final accessToken = await LocalStorageService.getAccessToken();

      if (accessToken != null) {
        // Intentar cerrar sesión en el servidor
        final url = Uri.parse('${_baseUrl}auth/logout');
        await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
        );
      }
    } catch (e) {
      // Ignorar errores en logout, solo limpiar local
    } finally {
      await LocalStorageService.clearSession();
    }
  }

  /// Verificar si el usuario está autenticado
  static Future<bool> isAuthenticated() async {
    return await LocalStorageService.isAuthenticated();
  }

  /// Obtener usuario actual
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    return await LocalStorageService.getUser();
  }

  /// Obtener nombre de usuario
  static Future<String> getUserName() async {
    return await LocalStorageService.getUserDisplayName();
  }

  /// Obtener email de usuario
  static Future<String> getUserEmail() async {
    return await LocalStorageService.getUserEmail();
  }
}

class AuthResult {
  final bool success;
  final String? errorMessage;
  final String? userName;
  final String? userEmail;

  AuthResult._({
    required this.success,
    this.errorMessage,
    this.userName,
    this.userEmail,
  });

  factory AuthResult.success({
    required String userName,
    required String userEmail,
  }) => AuthResult._(success: true, userName: userName, userEmail: userEmail);

  factory AuthResult.failure(String message) =>
      AuthResult._(success: false, errorMessage: message);
}
