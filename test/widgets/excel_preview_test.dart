import 'dart:typed_data';

import 'package:cofigril_app/widgets/table/excel_preview.dart';
import 'package:excel_plus/excel_plus.dart' hide Border;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _workbook() {
  final excel = Excel.createExcel();
  final sheet = excel['Detalle'];
  void set(String cell, CellValue value, [CellStyle? style]) =>
      sheet.updateCell(CellIndex.indexByString(cell), value, cellStyle: style);

  final money = CellStyle(numberFormat: NumFormat.standard_4);
  set('A1', TextCellValue('TITULO'));
  sheet.merge(CellIndex.indexByString('A1'), CellIndex.indexByString('C1'));
  set('A2', TextCellValue('Debe'));
  for (var row = 3; row <= 60; row++) {
    set('A$row', DoubleCellValue(1000.0 + row), money);
  }
  set(
    'A61',
    const FormulaCellValue('SUM(A3:A60)', cachedValue: '59827'),
    money,
  );
  excel['Resumen'].updateCell(
    CellIndex.indexByString('AB1'),
    TextCellValue('OTRA HOJA'),
  );
  excel.delete('Sheet1');
  return Uint8List.fromList(excel.encode()!);
}

void main() {
  Future<void> pump(WidgetTester tester, Uint8List bytes) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ExcelPreview(bytes: bytes)),
      ),
    );
    // El archivo se lee en otro isolate
    for (var i = 0; i < 300 && _loading; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  testWidgets('muestra valores con formato, fórmulas y hojas', (tester) async {
    await pump(tester, _workbook());

    expect(find.text('TITULO'), findsOneWidget);
    expect(find.text('1,003.00'), findsOneWidget);
    expect(find.text('59,827.00'), findsNothing);

    await tester.drag(find.text('1,010.00'), const Offset(0, -3000));
    await tester.pump();
    expect(find.text('59,827.00'), findsOneWidget);

    await tester.tap(find.text('Resumen'));
    await tester.pump();
    expect(find.text('59,827.00'), findsNothing);
    await tester.drag(find.byType(Scrollbar).first, const Offset(-3000, 0));
    await tester.pump();
    expect(find.text('OTRA HOJA'), findsOneWidget);
    expect(find.text('AB'), findsOneWidget);
  });

  testWidgets('un archivo ilegible no rompe la pantalla', (tester) async {
    await pump(tester, Uint8List.fromList([1, 2, 3]));
    expect(find.textContaining('No se pudo mostrar'), findsOneWidget);
  });
}

bool get _loading =>
    find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
