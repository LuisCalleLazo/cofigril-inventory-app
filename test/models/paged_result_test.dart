import 'package:cofigril_app/models/paged_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses item list and pagination metadata', () {
    final result = PagedResult<int>.fromJson({
      'items': [
        {'value': 12},
      ],
      'page': 2,
      'pageSize': 10,
      'totalRecords': 15,
      'totalPages': 2,
      'hasPreviousPage': true,
      'hasNextPage': false,
    }, (item) => item['value'] as int);

    expect(result.items, [12]);
    expect(result.page, 2);
    expect(result.pageSize, 10);
    expect(result.totalRecords, 15);
    expect(result.totalPages, 2);
    expect(result.hasPreviousPage, isTrue);
    expect(result.hasNextPage, isFalse);
  });
}
