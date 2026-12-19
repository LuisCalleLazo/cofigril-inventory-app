import 'dart:convert';
import 'dart:typed_data';

import 'package:cofigril_app/pages/organizations/screens/supplier_account_screen.dart';
import 'package:cofigril_app/services/api_client.dart';
import 'package:cofigril_app/services/api_config.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:dio/dio.dart';
import 'package:excel_plus/excel_plus.dart'
    show CellIndex, Excel, TextCellValue;
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _excel() {
  final excel = Excel.createExcel();
  excel['Sheet1'].updateCell(
    CellIndex.indexByString('A1'),
    TextCellValue('COMPRA EN EXCEL'),
  );
  return Uint8List.fromList(excel.encode()!);
}

/// API falsa: responde por ruta y guarda las peticiones recibidas.
class _FakeApi implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  static const _document = {
    'id': 5,
    'number': 3,
    'supplierAccountId': 70,
    'documentDate': '2026-01-11T00:00:00Z',
    'paymentMethod': 1,
    'typeTransaction': 5,
    'employeeId': 2,
    'total': 400,
    'currency': 'BOB',
    'exchangeRate': 6.96,
    'items': [
      {'id': 1, 'movementId': 9, 'movement': '1 - COMPRA', 'amount': 400},
    ],
  };

  Object? _data(RequestOptions o) {
    if (o.method != 'GET') return true;
    final path = o.path;
    if (path == 'supplier-account/7') {
      return {'id': 70, 'currentBalance': 1100, 'status': 1, 'supplierId': 7};
    }
    if (path == 'supplier-account/transactions/70') {
      // 23 transacciones; sin página se devuelve la última, como en la API
      const total = 23;
      final size = o.queryParameters['pageSize'] as int;
      final pages = (total / size).ceil();
      final page = o.queryParameters['page'] as int? ?? pages;
      return {
        'items': [
          for (
            var i = (page - 1) * size + 1;
            i <= total && i <= page * size;
            i++
          )
            {
              'id': i,
              'transactionDate': '2026-01-${'$i'.padLeft(2, '0')}T00:00:00Z',
              'transactionType': 3,
              'description': 'COMPRA $i',
              'assetAmount': 10,
              'balanceAfter': 10 * i,
            },
        ],
        'page': page,
        'pageSize': size,
        'totalRecords': total,
        'totalPages': pages,
        'hasPreviousPage': page > 1,
        'hasNextPage': page < pages,
      };
    }
    if (path == 'supplier-account/payment-document/70') return [_document];
    if (path == 'supplier-account/payment-document/detail/5') return _document;
    if (path == 'movement/with-debt/supplier/list/7') {
      return [
        {'id': 9, 'name': '1 - COMPRA', 'debt': 1100},
      ];
    }
    if (path.contains('exchange-rate')) return 6.96;
    return [];
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (options.path == 'supplier-account/transactions/excel') {
      return ResponseBody.fromBytes(_excel(), 200);
    }
    return ResponseBody.fromString(
      jsonEncode({'success': true, 'message': '', 'data': _data(options)}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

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

  // La IP local se lee del sistema operativo, por eso hace falta runAsync
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openScreen(WidgetTester tester, {double width = 1600}) async {
    tester.view.physicalSize = Size(width, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        // La fuente de los tests es mucho más ancha que la real
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(0.6)),
          child: child!,
        ),
        home: const SupplierAccountScreen(supplierId: 7, supplierName: 'PROV'),
      ),
    );
    await settle(tester);
  }

  testWidgets('"Generar Documento" carga las compras del proveedor', (
    tester,
  ) async {
    await openScreen(tester);
    await tester.tap(find.text('Generar Documento'));
    await settle(tester);

    expect(find.text('Generar Documento de pago'), findsOneWidget);
    expect(
      api.requests.map((r) => r.path),
      contains('movement/with-debt/supplier/list/7'),
    );
  });

  testWidgets('las transacciones abren en la última página', (tester) async {
    await openScreen(tester);
    expect(find.text('Página 3 de 3 · 23 registros'), findsOneWidget);
    expect(find.text('COMPRA 23'), findsOneWidget);
    // De la más antigua a la más reciente
    expect(
      tester.getTopLeft(find.text('COMPRA 21')).dy,
      lessThan(tester.getTopLeft(find.text('COMPRA 23')).dy),
    );

    await tester.ensureVisible(find.byIcon(Icons.chevron_left));
    await tester.tap(find.byIcon(Icons.chevron_left));
    await settle(tester);
    expect(find.text('Página 2 de 3 · 23 registros'), findsOneWidget);
    expect(find.text('COMPRA 11'), findsOneWidget);

    // Al cambiar el tamaño vuelve a la última página
    await tester.ensureVisible(find.byType(DropdownButton<int>).last);
    await tester.tap(find.byType(DropdownButton<int>).last);
    await settle(tester);
    await tester.tap(find.text('25').last);
    await settle(tester);
    expect(find.text('Página 1 de 1 · 23 registros'), findsOneWidget);
  });

  testWidgets('exporta el debe y haber después de elegir los filtros', (
    tester,
  ) async {
    const path = 'supplier-account/transactions/excel';
    await openScreen(tester);
    await tester.tap(find.byTooltip('Exportar debe y haber a Excel'));
    await settle(tester);

    // Primero los filtros: no pide nada ni deja descargar
    expect(api.requests.map((r) => r.path), isNot(contains(path)));
    IconButton download() => tester.widget(
      find.ancestor(
        of: find.byIcon(Icons.download_outlined),
        matching: find.byType(IconButton),
      ),
    );
    expect(download().onPressed, isNull);

    await tester.tap(find.text('Visualizar'));
    await settle(tester);
    final request = api.requests.singleWhere((r) => r.path == path);
    expect(request.queryParameters, {
      'suppliersId': [7],
    });
    expect(find.text('COMPRA EN EXCEL'), findsOneWidget);
    expect(download().onPressed, isNotNull);
  });

  testWidgets('editar un pago lo guarda en la cuenta del proveedor', (
    tester,
  ) async {
    await openScreen(tester);
    await tester.tap(find.text('Documentos'));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await settle(tester);
    await tester.tap(find.text('Editar documento'));
    await settle(tester);

    expect(find.text('Editar Documento de pago N° 3'), findsOneWidget);
    // Tope = deuda actual (1100) + lo pagado en este documento (400)
    expect(find.text('Bs. 1500.00'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is CofiTextInput && w.labelText == 'Monto a pagar',
        ),
        matching: find.byType(TextFormField),
      ),
      '600',
    );
    await tester.tap(find.text('Aceptar'));
    await settle(tester);

    final put = api.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.path, 'supplier-account/payment-document/5');
    expect(put.data['supplierAccountId'], 70);
    expect(put.data['typeTransaction'], 5);
    expect(put.data['transactions'], [
      {'movementId': 9, 'amount': 600.0},
    ]);
  });

  // Un desborde (RenderFlex overflowed) hace fallar el test por sí solo
  for (final width in [320.0, 360.0, 600.0, 768.0, 1024.0, 1100.0]) {
    testWidgets('la cuenta del proveedor entra en $width px', (tester) async {
      await openScreen(tester, width: width);
      final button = find.text('Generar Documento');
      expect(tester.getRect(button).right, lessThanOrEqualTo(width));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await settle(tester);
      expect(find.text('Generar Documento de pago'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await settle(tester);

      await tester.ensureVisible(find.text('Documentos'));
      await tester.tap(find.text('Documentos'));
      await settle(tester);
      expect(find.text('Documentos de Pago'), findsOneWidget);
    });
  }
}
