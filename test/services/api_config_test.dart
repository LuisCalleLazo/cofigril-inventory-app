import 'package:cofigril_app/services/api_client.dart';
import 'package:cofigril_app/services/api_config.dart';
import 'package:cofigril_app/services/local_storage_service.dart';
import 'package:cofigril_app/widgets/dialog/server_config_dialog.dart';
import 'package:cofigril_app/widgets/layout/desktop_layout.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _envUrl = 'https://env.example.com/api/';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dotenv.loadFromString(envString: 'API_URL="$_envUrl"');
    await ApiConfig.load();
  });

  test('normalize completa protocolo, api y barra final', () {
    const cases = {
      'nuevo.com': 'https://nuevo.com/api/',
      ' https://nuevo.com/ ': 'https://nuevo.com/api/',
      'http://nuevo.com/api': 'http://nuevo.com/api/',
      'nuevo.com:8443/api/': 'https://nuevo.com:8443/api/',
      'localhost:5080': 'http://localhost:5080/api/',
      '192.168.0.12:5080': 'http://192.168.0.12:5080/api/',
      'https://nuevo.com/cofigril/api': 'https://nuevo.com/cofigril/api/',
    };
    cases.forEach((input, expected) {
      expect(ApiConfig.normalize(input), expected, reason: input);
    });
  });

  test('normalize rechaza direcciones no válidas', () {
    for (final input in [
      '',
      '   ',
      'mi dominio.com',
      'ftp://nuevo.com',
      'https://',
      'nuevo.com:99999',
      'nuevo.com?x=1',
      'user:pass@nuevo.com',
    ]) {
      expect(ApiConfig.normalize(input), isNull, reason: input);
    }
  });

  test('usa el .env, guarda el cambio, persiste y se restablece', () async {
    expect(ApiConfig.baseUrl, _envUrl);

    await ApiConfig.save('nuevo.com');
    await LocalStorageService.clearSession();
    await ApiConfig.load(); // como al reabrir la app
    expect(ApiConfig.baseUrl, 'https://nuevo.com/api/');

    await ApiConfig.reset();
    await ApiConfig.load();
    expect(ApiConfig.baseUrl, _envUrl);
  });

  test('guardar la dirección por defecto no crea una personalizada', () async {
    await ApiConfig.save('env.example.com');
    expect(ApiConfig.isCustom, isFalse);
    expect(await LocalStorageService.getApiUrl(), isNull);
  });

  test('ApiClient aplica el cambio sin reiniciar', () async {
    final urls = <String>[];
    final capture = InterceptorsWrapper(
      onRequest: (options, handler) {
        urls.add(options.uri.toString());
        handler.reject(DioException(requestOptions: options));
      },
    );
    ApiClient.dio.interceptors.add(capture);
    addTearDown(() => ApiClient.dio.interceptors.remove(capture));

    Future<void> request() async {
      try {
        await ApiClient.dio.get('products');
      } on DioException catch (_) {}
    }

    await request();
    await ApiConfig.save('nuevo.com');
    await request();
    expect(urls, ['${_envUrl}products', 'https://nuevo.com/api/products']);
  });

  testWidgets('se abre desde el menú de perfil y guarda', (tester) async {
    bool? changed;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => DesktopLayout(
            menuItems: const [],
            userDisplayName: 'Luis Dev',
            onSettings: () async =>
                changed = await ServerConfigDialog.show(context),
            child: const SizedBox(),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Opciones de usuario'));
    await tester.pumpAndSettle();
    expect(find.text('Sacar Backup'), findsOneWidget);

    await tester.tap(find.text('Configurar servidor'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(ServerConfigDialog),
        matching: find.byType(TextFormField),
      ),
      'nuevo.com',
    );
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(changed, isTrue);
    expect(ApiConfig.baseUrl, 'https://nuevo.com/api/');
    expect(find.text('Servidor actualizado'), findsOneWidget);
  });

  testWidgets('el diálogo valida y guarda', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<bool>(
                context: context,
                builder: (_) => const ServerConfigDialog(),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Restablecer'), findsNothing);

    await tester.enterText(find.byType(TextFormField), 'mi dominio');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Ingresa un dominio o URL válida'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'nuevo.com');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.byType(ServerConfigDialog), findsNothing);
    expect(ApiConfig.baseUrl, 'https://nuevo.com/api/');
  });
}
