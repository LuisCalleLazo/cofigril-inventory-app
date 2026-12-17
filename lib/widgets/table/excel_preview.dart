import 'dart:math' as math;

import 'package:excel_plus/excel_plus.dart' as xl;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

/// Vista previa de solo lectura de un `.xlsx`, con el aspecto de una hoja de
/// cálculo: letras y números fijos, filas congeladas y pestañas por hoja.
class ExcelPreview extends StatefulWidget {
  final Uint8List bytes;

  const ExcelPreview({super.key, required this.bytes});

  @override
  State<ExcelPreview> createState() => _ExcelPreviewState();
}

class _ExcelPreviewState extends State<ExcelPreview> {
  late Future<List<_Sheet>> _sheets;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    _sheets = compute(_readSheets, widget.bytes);
  }

  @override
  void didUpdateWidget(covariant ExcelPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.bytes, widget.bytes)) {
      _selected = 0;
      _sheets = compute(_readSheets, widget.bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return FutureBuilder<List<_Sheet>>(
      future: _sheets,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final sheets = snapshot.data ?? const [];
        if (sheets.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No se pudo mostrar la vista previa, pero puede descargar el '
                'archivo.',
                textAlign: TextAlign.center,
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              // La clave reinicia el desplazamiento al cambiar de hoja
              child: _SheetGrid(
                key: ValueKey((_sheets, _selected)),
                sheet: sheets[_selected],
              ),
            ),
            const Divider(height: 1),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  for (final (index, sheet) in sheets.indexed)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(sheet.name),
                        selected: index == _selected,
                        onSelected: (_) => setState(() => _selected = index),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SheetGrid extends StatefulWidget {
  final _Sheet sheet;

  const _SheetGrid({super.key, required this.sheet});

  @override
  State<_SheetGrid> createState() => _SheetGridState();
}

class _SheetGridState extends State<_SheetGrid> {
  static const _headerHeight = 24.0;
  static const _gridColor = Color(0xFFD9D9D9);
  static const _headerColor = Color(0xFFF0F0F0);

  final _vertical = ScrollController();
  final _horizontal = ScrollController();

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sheet = widget.sheet;
    // Espacio para el número de fila más largo
    final rowHeaderWidth = 20.0 + 8 * '${sheet.rowHeights.length}'.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        // En pantallas bajas, las filas congeladas no deben tapar los datos
        final frozenHeight = sheet.rowHeights
            .take(sheet.frozenRows)
            .fold(_headerHeight, (total, height) => total + height);
        final frozenRows = frozenHeight <= constraints.maxHeight / 2
            ? sheet.frozenRows
            : 0;

        // Una hoja de cálculo es blanca también con el tema oscuro
        return ColoredBox(
          color: Colors.white,
          child: Scrollbar(
            controller: _vertical,
            child: Scrollbar(
              controller: _horizontal,
              child: TableView.builder(
                verticalDetails: ScrollableDetails.vertical(
                  controller: _vertical,
                ),
                horizontalDetails: ScrollableDetails.horizontal(
                  controller: _horizontal,
                ),
                pinnedRowCount: frozenRows + 1,
                pinnedColumnCount: 1,
                rowCount: sheet.rowHeights.length + 1,
                columnCount: sheet.columnWidths.length + 1,
                rowBuilder: (row) => TableSpan(
                  extent: FixedTableSpanExtent(
                    row == 0 ? _headerHeight : sheet.rowHeights[row - 1],
                  ),
                ),
                columnBuilder: (column) => TableSpan(
                  extent: FixedTableSpanExtent(
                    column == 0
                        ? rowHeaderWidth
                        : sheet.columnWidths[column - 1],
                  ),
                ),
                cellBuilder: _buildCell,
              ),
            ),
          ),
        );
      },
    );
  }

  TableViewCell _buildCell(BuildContext context, TableVicinity vicinity) {
    final (row, column) = (vicinity.row - 1, vicinity.column - 1);

    if (row < 0 || column < 0) {
      return TableViewCell(
        child: _cellBox(
          color: _headerColor,
          alignment: Alignment.center,
          text: row >= 0
              ? '${row + 1}'
              : column >= 0
              ? _columnLetters(column)
              : '',
          style: const TextStyle(fontSize: 11, color: Color(0xFF5F5F5F)),
        ),
      );
    }

    final sheet = widget.sheet;
    final span = sheet.mergedRows[row];
    // Solo se usan celdas unidas a lo ancho desde la primera columna
    final merged = span != null && column < span;
    final cell = sheet.cells[(row, merged ? 0 : column)];

    return TableViewCell(
      columnMergeStart: merged ? 1 : null,
      columnMergeSpan: merged ? span : null,
      child: _cellBox(
        color: cell?.background == null ? null : Color(cell!.background!),
        alignment: cell?.alignment ?? Alignment.centerLeft,
        text: cell?.text ?? '',
        style: TextStyle(
          fontSize: cell?.fontSize ?? 12,
          color: Color(cell?.color ?? 0xFF000000),
          fontWeight: cell?.bold == true ? FontWeight.bold : null,
          fontStyle: cell?.italic == true ? FontStyle.italic : null,
        ),
      ),
    );
  }

  Widget _cellBox({
    required Color? color,
    required Alignment alignment,
    required String text,
    required TextStyle style,
  }) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        border: const Border(
          right: BorderSide(color: _gridColor, width: 0.5),
          bottom: BorderSide(color: _gridColor, width: 0.5),
        ),
      ),
      child: Text(
        text,
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  /// 0 → A, 25 → Z, 26 → AA
  static String _columnLetters(int column) {
    var letters = '';
    for (var n = column; n >= 0; n = n ~/ 26 - 1) {
      letters = String.fromCharCode(65 + n % 26) + letters;
    }
    return letters;
  }
}

// ── Lectura del archivo (en otro isolate, para no congelar la pantalla) ──────

class _Sheet {
  final String name;
  final int frozenRows;
  final List<double> rowHeights;
  final List<double> columnWidths;

  /// Fila → cuántas columnas une su primera celda.
  final Map<int, int> mergedRows;
  final Map<(int, int), _Cell> cells;

  const _Sheet({
    required this.name,
    required this.frozenRows,
    required this.rowHeights,
    required this.columnWidths,
    required this.mergedRows,
    required this.cells,
  });
}

class _Cell {
  final String text;
  final bool bold;
  final bool italic;
  final double fontSize;
  final int color;
  final int? background;
  final Alignment alignment;

  const _Cell({
    required this.text,
    required this.bold,
    required this.italic,
    required this.fontSize,
    required this.color,
    required this.background,
    required this.alignment,
  });
}

List<_Sheet> _readSheets(Uint8List bytes) {
  final excel = xl.Excel.decodeBytes(bytes);
  return [
    for (final MapEntry(key: name, value: sheet) in excel.sheets.entries)
      _readSheet(name, sheet),
  ];
}

_Sheet _readSheet(String name, xl.Sheet sheet) {
  final mergedRows = _mergedRows(sheet);
  // Un título unido puede ocupar más columnas que los datos
  final columns = mergedRows.values.fold(sheet.maxColumns, math.max);

  return _Sheet(
    name: name,
    frozenRows: math.min(sheet.frozenRows, sheet.maxRows),
    // Excel mide el alto en puntos
    rowHeights: [
      for (var row = 0; row < sheet.maxRows; row++)
        math.max(24, sheet.getRowHeight(row) * 4 / 3),
    ],
    columnWidths: _columnWidths(sheet, columns),
    mergedRows: mergedRows,
    cells: {
      for (final row in sheet.rows)
        for (final cell in row)
          if (cell != null) (cell.rowIndex, cell.columnIndex): _readCell(cell),
    },
  );
}

/// Excel guarda una sola vez el ancho de varias columnas seguidas iguales y
/// `excel_plus` se lo da solo a la primera: las demás toman el de la anterior.
List<double> _columnWidths(xl.Sheet sheet, int columns) {
  final widths = <double>[];
  var characters = sheet.getColumnWidth(0);
  for (var column = 0; column < columns; column++) {
    characters = sheet.getColumnWidths[column] ?? characters;
    widths.add(characters * 7 + 5); // De caracteres a píxeles
  }
  return widths;
}

Map<int, int> _mergedRows(xl.Sheet sheet) {
  final merged = <int, int>{};
  for (final range in sheet.spannedItems) {
    final [start, end] = range.split(':');
    final from = xl.CellIndex.indexByString(start);
    final to = xl.CellIndex.indexByString(end);
    if (from.rowIndex == to.rowIndex && from.columnIndex == 0) {
      merged[from.rowIndex] = to.columnIndex + 1;
    }
  }
  return merged;
}

_Cell _readCell(xl.Data cell) {
  final style = cell.cellStyle;
  final value = cell.value;
  final background = style?.backgroundColor.colorHex;

  return _Cell(
    text: _readText(cell),
    bold: style?.isBold ?? false,
    italic: style?.isItalic ?? false,
    fontSize: (style?.fontSize ?? 11) + 1,
    color: _opaque(style?.fontColor.colorInt ?? 0),
    background: background == null || background == 'none'
        ? null
        : _opaque(style!.backgroundColor.colorInt),
    alignment: switch (style?.horizontalAlignment) {
      xl.HorizontalAlign.Center => Alignment.center,
      xl.HorizontalAlign.Right => Alignment.centerRight,
      _ when value is xl.IntCellValue || value is xl.DoubleCellValue =>
        Alignment.centerRight,
      _ => Alignment.centerLeft,
    },
  );
}

int _opaque(int color) => color | 0xFF000000;

String _readText(xl.Data cell) {
  final value = cell.value;
  if (value is! xl.FormulaCellValue) return cell.displayText;

  // De una fórmula se muestra el resultado que trae el archivo
  final result = value.cachedValue ?? '';
  final number = num.tryParse(result);
  final format = cell.cellStyle?.numberFormat;
  return number == null || format == null ? result : format.format(number);
}
