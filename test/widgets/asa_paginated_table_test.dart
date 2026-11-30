import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uses server rows and requests the next server page', (
    tester,
  ) async {
    int? requestedPage;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 1000,
            height: 700,
            child: AsaPaginatedTable<int>(
              data: const [91, 92],
              idGetter: (item) => item,
              columns: [
                AsaTableColumn<int>(
                  key: 'value',
                  label: 'Value',
                  valueGetter: (item) => item.toString(),
                  sortValue: (item) => item,
                ),
              ],
              currentPage: 2,
              pageSize: 10,
              totalRecords: 25,
              totalPages: 3,
              hasPreviousPage: true,
              hasNextPage: true,
              onPageChanged: (page) => requestedPage = page,
              onPageSizeChanged: (_) {},
              onSort: (_, _) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Página 2 de 3 · 25 registros'), findsOneWidget);
    expect(find.text('91'), findsOneWidget);
    expect(find.text('92'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right));
    expect(requestedPage, 3);
  });
}
