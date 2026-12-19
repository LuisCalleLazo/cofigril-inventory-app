import 'dart:convert';
import 'dart:typed_data';

import 'package:cofigril_app/pages/organizations/screens/customer_account_screen.dart';
import 'package:cofigril_app/services/api_client.dart';
import 'package:cofigril_app/services/api_config.dart';
import 'package:cofigril_app/widgets/business/account_filters_bar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _name = 'COMERCIALIZADORA DE TEXTILES DEL ALTIPLANO';

class _FakeApi implements HttpClientAdapter {
  Object? _data(RequestOptions o) {
    final path = o.path;
    if (path == 'customer-account/7') {
      return {
        'id': 70,
        'currentBalance': 1234567.89,
        'creditLimit': 0,
        'lastMovementDate': '2026-01-23T00:00:00Z',
        'status': 1,
        'customerName': _name,
      };
    }
    if (path == 'customer-account/transactions/70') {
      return {
        'items': [
          for (var i = 1; i <= 10; i++)
            {
              'id': i,
              'transactionDate': '2026-01-${'$i'.padLeft(2, '0')}T00:00:00Z',
              'transactionType': i.isEven ? 2 : 4,
              'description': 'NOTA DE ENTREGA N° $i - VENTA DE HILADO ACRILICO',
              'debitAmount': i.isEven ? 1115729.5 : 0,
              'assetAmount': i.isEven ? 0 : 10440,
              'balanceAfter': 1234567.89,
              'documentId': i,
              'movementId': i,
            },
        ],
        'page': 12,
        'pageSize': 10,
        'totalRecords': 1234,
        'totalPages': 124,
        'hasPreviousPage': true,
        'hasNextPage': true,
      };
    }
    if (path == 'customer-account/payment-document/70') {
      return [
        {
          'id': 5,
          'number': 3,
          'customerAccountId': 70,
          'documentDate': '2026-01-11T00:00:00Z',
          'paymentMethod': 1,
          'typeTransaction': 4,
          'employeeId': 2,
          'total': 400,
          'currency': 'BOB',
          'exchangeRate': 6.96,
          'items': [],
        },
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
  ) async => ResponseBody.fromString(
    jsonEncode({'success': true, 'message': '', 'data': _data(options)}),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dotenv.loadFromString(envString: 'API_URL="https://env.example.com/api/"');
    await ApiConfig.load();
    final original = ApiClient.dio.httpClientAdapter;
    ApiClient.dio.httpClientAdapter = _FakeApi();
    addTearDown(() => ApiClient.dio.httpClientAdapter = original);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openScreen(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 800);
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
        home: const CustomerAccountScreen(customerId: 7, customerName: _name),
      ),
    );
    await settle(tester);
  }

  // Un desborde (RenderFlex overflowed) hace fallar el test por sí solo
  for (final width in [320.0, 360.0, 600.0, 768.0, 1024.0, 1100.0, 1440.0]) {
    testWidgets('la cuenta del cliente entra en $width px', (tester) async {
      await openScreen(tester, width);
      expect(find.text('Historial de Movimientos'), findsOneWidget);
      // Tabla solo cuando entran todas las columnas
      expect(
        find.text('Descripción'),
        width >= 1100 ? findsOneWidget : findsNothing,
      );

      // Nada queda fuera de la pantalla por la derecha
      for (final finder in [
        find.byType(AccountFiltersBar),
        find.text('Generar Documento'),
        find.byTooltip('Ver movimiento').first,
      ]) {
        expect(tester.getRect(finder).right, lessThanOrEqualTo(width));
      }

      await tester.ensureVisible(find.text('Documentos'));
      await tester.tap(find.text('Documentos'));
      await settle(tester);
      expect(find.text('Documentos de Pago'), findsOneWidget);
    });

    testWidgets('"Generar Documento" entra en $width px', (tester) async {
      await openScreen(tester, width);
      await tester.ensureVisible(find.text('Generar Documento'));
      await tester.tap(find.text('Generar Documento'));
      await settle(tester);
      expect(find.text('Generar Documento de pago'), findsOneWidget);
    });
  }
}
