import 'package:cofigril_app/models/dashboard_model.dart';
import 'package:cofigril_app/widgets/dashboard/dashboard_charts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ShareModel share(String label, {String? color}) =>
      ShareModel(label: label, amount: 10, share: 0.25, color: color);

  testWidgets('el pastel usa el color de cada producto', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SharePieChart(
              data: [
                share('BLANCO', color: '#FFFFFF'),
                share('ROJO', color: '#C62828'),
                share('SIN COLOR'),
                share('OTROS'),
              ],
            ),
          ),
        ),
      ),
    );
    final context = tester.element(find.byType(SharePieChart));
    final sections = tester
        .widget<PieChart>(find.byType(PieChart))
        .data
        .sections;

    expect(sections.map((s) => s.color), [
      const Color(0xFFFFFFFF),
      const Color(0xFFC62828),
      ChartPalette.series(context, 2),
      ChartPalette.other(context),
    ]);
    // El porcentaje se tiene que leer también sobre un producto blanco
    expect(sections[0].titleStyle!.color, Colors.black87);
    expect(sections[1].titleStyle!.color, Colors.white);
  });

  testWidgets('la barra usa el color del producto o el de respaldo', (
    tester,
  ) async {
    Future<BoxDecoration> bar(String? color) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ProductBar(ratio: 0.5, color: color, fallback: Colors.blue),
        ),
      );
      final fill = find.descendant(
        of: find.byType(FractionallySizedBox),
        matching: find.byType(Container),
      );
      return tester.widget<Container>(fill).decoration! as BoxDecoration;
    }

    expect((await bar('#C62828')).color, const Color(0xFFC62828));
    expect((await bar(null)).color, Colors.blue);
  });
}
