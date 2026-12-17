import 'dart:convert';

import 'package:cofigril_app/models/inventory/historic_movement_model.dart';
import 'package:cofigril_app/pages/inventory/screens/historic_mov/historic_mov_screen.dart';
import 'package:cofigril_app/pages/inventory/screens/historic_mov/historic_widgets.dart';
import 'package:cofigril_app/services/api_client.dart';
import 'package:cofigril_app/services/api_config.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// API falsa con una compra de materia prima que tiene tres versiones.
class _FakeApi implements HttpClientAdapter {
  static Map<String, dynamic> _version(
    String id, {
    String? updatedAt,
    String? deletedAt,
    String? reasonUpdate,
  }) => {
    'historicId': id,
    'reason': 'COMPRA DE ALGODON PARA HILATURA',
    'reasonUpdate': reasonUpdate,
    'createdAt': '2026-12-10 08:30:00',
    'createdUser': 'MARIA LOPEZ',
    'updatedAt': updatedAt,
    'updatedUser': updatedAt == null ? '' : 'JUAN PEREZ',
    'deletedAt': deletedAt,
    'deletedUser': deletedAt == null ? '' : 'ADMIN',
    'isActive': deletedAt == null,
  };

  Object? _data(String path) {
    if (path == 'movement/historic/list/9') {
      return [
        _version('a'),
        _version(
          'b',
          updatedAt: '2026-12-11 09:15:00',
          reasonUpdate: 'SE CORRIGIO EL PESO DEL SEGUNDO FARDO',
        ),
        _version(
          'c',
          updatedAt: '2026-12-12 10:00:00',
          reasonUpdate: 'CAMBIO DE PRECIO SEGUN FACTURA',
        ),
      ];
    }
    if (path.startsWith('movement/historic/c/')) {
      return {
        'id': 9,
        'number': 15,
        'warehouseLocationId': 1,
        'paymentMethod': 'CREDITO',
        'refMovement': 'F-00123',
        'creditDays': 30,
        'voucherTypeId': 1,
        'exchangeRate': 6.96,
        'reason': 'COMPRA DE ALGODON PARA HILATURA',
        'reasonUpdate': 'CAMBIO DE PRECIO SEGUN FACTURA',
        'documentDate': '10/12/2026',
        'voucherType': 'COMPRA',
        'employee': 'MARIA LOPEZ [ENCARGADA/ALMACEN]',
        'personId': 4,
        'details': [
          for (var i = 1; i <= 3; i++)
            {
              'id': i,
              'productId': 5,
              'description': 'MP-01 - FIBRA ACRILICA - 3.3 DTEX - BRILLANTE',
              'quantity': 250.5,
              'quantityGross': 255,
              'amount': 18.5,
              'unitMeasureId': 2,
              'lotNumber': 'L-2026-01',
              'packageNumber': 'F-$i',
            },
        ],
      };
    }
    if (path.contains('voucher')) {
      if (path.contains('warehouse')) {
        return [
          {'id': 1, 'name': 'MATERIA PRIMA CENTRAL', 'category': 1},
        ];
      }
      return [
        {
          'id': 1,
          'code': 'TC',
          'name': 'COMPRA',
          'voucherCategory': 1,
          'withDetails': true,
        },
      ];
    }
    if (path.contains('warehouse')) {
      return [
        {'id': 1, 'name': 'MATERIA PRIMA CENTRAL', 'category': 1},
      ];
    }
    if (path.contains('supplier')) {
      return [
        {'id': 4, 'name': 'TEXTILES DEL SUR'},
      ];
    }
    if (path.contains('unit-measure')) {
      return [
        {'id': 2, 'name': 'KG'},
      ];
    }
    return [];
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({'success': true, 'message': '', 'data': _data(options.path)}),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  test('la eliminación queda como última versión', () {
    HistoricMovementModel version(
      String id, {
      String? updated,
      String? deleted,
    }) => HistoricMovementModel(
      historicId: id,
      reason: '',
      reasonUpdate: '',
      createdAt: '2026-12-10 08:30:00',
      createdUser: 'A',
      updatedAt: updated,
      updatedUser: 'B',
      deletedAt: deleted,
      deletedUser: 'C',
      isActive: deleted == null,
    );
    final versions = HistoricVersion.fromHistorics([
      version('creado'),
      version(
        'borrado',
        updated: '2026-12-11 09:00:00',
        deleted: '2026-12-13 09:00:00',
      ),
      version('editado', updated: '2026-12-12 09:00:00'),
    ]);

    expect(versions.map((v) => v.data.historicId), [
      'creado',
      'editado',
      'borrado',
    ]);
    expect(versions.map((v) => v.number), [1, 2, 3]);
    expect(versions.map((v) => v.event), [
      HistoricEvent.created,
      HistoricEvent.updated,
      HistoricEvent.deleted,
    ]);
    expect(versions.last.user, 'C');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dotenv.loadFromString(envString: 'API_URL="https://env.example.com/api/"');
    await ApiConfig.load();
    final original = ApiClient.dio.httpClientAdapter;
    ApiClient.dio.httpClientAdapter = _FakeApi();
    addTearDown(() => ApiClient.dio.httpClientAdapter = original);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  for (final (name, size, brightness) in [
    ('celular', const Size(360, 780), Brightness.light),
    ('tablet', const Size(820, 1100), Brightness.dark),
    ('escritorio', const Size(1600, 1000), Brightness.light),
  ]) {
    testWidgets('tabla y detalle en $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      const seed = Color(0xFFEFB810);
      final base = ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: brightness,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          // Sin AppTheme: google_fonts descargaría la fuente en los tests
          theme: base,
          home: const HistoricMovScreen(
            movementId: 9,
            number: 15,
            voucherType: 'COMPRA',
          ),
        ),
      );
      await settle(tester);

      // La tabla va de la creación a la última edición, que queda al final
      await tester.drag(
        find.byType(AsaTable<HistoricVersion>),
        const Offset(0, -2000),
      );
      await settle(tester);
      expect(
        tester.getTopLeft(find.text('11/12/2026 09:15')).dy,
        lessThan(tester.getTopLeft(find.text('12/12/2026 10:00')).dy),
      );

      await tester.tap(find.byIcon(Icons.visibility_outlined).last);
      await settle(tester);

      expect(find.text('Solo lectura'), findsOneWidget);
      expect(find.text('Bs. 13,902.75'), findsWidgets);
      expect(find.text('TEXTILES DEL SUR'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
      await settle(tester);
      expect(find.text('Fardo'), findsWidgets);
    });
  }
}
