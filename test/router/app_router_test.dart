import 'dart:convert';
import 'dart:typed_data';

import 'package:cofigril_app/menu/sidebar_menu.dart';
import 'package:cofigril_app/router/app_router.dart';
import 'package:cofigril_app/services/api_client.dart';
import 'package:cofigril_app/services/api_config.dart';
import 'package:cofigril_app/services/local_storage_service.dart';
import 'package:cofigril_app/widgets/dialog/pdf_filter_viewer_dialog.dart';
import 'package:cofigril_app/widgets/sidebar/sidebar_item.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// API falsa: datos vacíos para todo, salvo el PDF y el resumen.
class _FakeApi implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (options.path == 'dashboard/pdf') {
      return ResponseBody.fromString('', 200);
    }
    final data = options.path == 'dashboard' ? <String, dynamic>{} : [];
    return ResponseBody.fromString(
      jsonEncode({'success': true, 'message': '', 'data': data}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

List<SidebarItem> _leaves(List<SidebarItem> items) => [
  for (final item in items)
    ...item.hasChildren ? _leaves(item.children) : [item],
];

void main() {
  late _FakeApi api;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dotenv.loadFromString(envString: 'API_URL="https://env.example.com/api/"');
    await ApiConfig.load();
    api = _FakeApi();
    final original = ApiClient.dio.httpClientAdapter;
    ApiClient.dio.httpClientAdapter = api;
    addTearDown(() => ApiClient.dio.httpClientAdapter = original);
  });

  Future<void> login(String user) => LocalStorageService.saveSession(
    accessToken: 'token',
    refreshToken: 'refresh',
    userJson: user,
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  String location() => appRouter.routerDelegate.currentConfiguration.uri.path;

  test('en cada ruta solo se marca su propio ítem del menú', () {
    final leaves = _leaves(sidebarMenu);
    for (final item in leaves) {
      expect(
        leaves.where((other) => other.matches(item.route)).map((e) => e.id),
        [item.id],
      );
    }
  });

  test('la última sección es de cada usuario y sobrevive al cierre', () async {
    await login('ANA');
    await LocalStorageService.saveLastRoute('/products/list');
    await LocalStorageService.clearSession();

    await login('LUIS');
    expect(await lastMenuRoute(), '/');

    await login('ANA');
    expect(await lastMenuRoute(), '/products/list');

    // Una ruta que ya no existe en el menú no debe dejar la app en un error
    await LocalStorageService.saveLastRoute('/seccion/eliminada');
    expect(await lastMenuRoute(), '/');
  });

  testWidgets('la app vuelve a la última sección y el PDF espera los filtros', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await login('ANA');
    await LocalStorageService.saveLastRoute('/inventory/machines');
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: appRouter,
          // La fuente de los tests es mucho más ancha que la real
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(0.6)),
            child: child!,
          ),
        ),
      ),
    );
    await settle(tester);
    expect(location(), '/inventory/machines');

    // Al navegar se recuerda la sección nueva
    await tester.tap(find.text('Resumen').first);
    await settle(tester);
    expect(location(), '/');
    expect(await LocalStorageService.getLastRoute(), '/');

    await tester.tap(find.byTooltip('Generar PDF'));
    await settle(tester);
    bool isPdf(RequestOptions r) => r.path == 'dashboard/pdf';
    expect(find.text('Sin vista previa'), findsOneWidget);
    expect(api.requests.where(isPdf), isEmpty);

    await tester.tap(find.text('Últimos 7 días').last);
    await tester.pump();
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.tap(find.text('Visualizar'));
    await settle(tester);

    final query = api.requests.singleWhere(isPdf).queryParameters;
    expect(query['showPurchases'], isFalse);
    expect(
      DateTime.parse(
        query['endDate'] as String,
      ).difference(DateTime.parse(query['startDate'] as String)).inDays,
      6,
    );

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('al iniciar sesión se abre la última sección', (tester) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await login('ANA');
    await LocalStorageService.saveLastRoute('/inventory/machines');
    await LocalStorageService.clearSession();

    final server = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'accessToken': 'token',
            'refreshToken': 'refresh',
            'userName': 'ANA',
          },
        }),
        200,
      ),
    );
    await http.runWithClient(() async {
      appRouter.go('/login');
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: appRouter,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(0.6)),
              child: child!,
            ),
          ),
        ),
      );
      await settle(tester);
      expect(location(), '/login');

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ana@cofigril.bo');
      await tester.enterText(fields.at(1), 'Clave123!');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.tap(find.byType(FilledButton).first);
      await settle(tester);
    }, () => server);
    expect(location(), '/inventory/machines');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('en celular el diálogo abre los filtros y luego los cierra', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var generated = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: PdfFilterViewerDialog(
          autoGenerate: false,
          filterChild: const SizedBox(height: 260, child: Text('Periodo')),
          onGeneratePdf: () async {
            generated++;
            return null;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Periodo').hitTestable(), findsOneWidget);
    expect(generated, 0);

    await tester.tap(find.text('Visualizar'));
    await tester.pumpAndSettle();
    expect(generated, 1);
    expect(find.text('Periodo').hitTestable(), findsNothing);
  });
}
