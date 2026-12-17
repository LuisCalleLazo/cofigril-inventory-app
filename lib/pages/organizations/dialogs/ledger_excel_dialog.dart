import 'dart:typed_data';

import 'package:cofigril_app/widgets/dialog/excel_filter_viewer_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_multi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/date_range_field.dart';
import 'package:flutter/material.dart';

/// Exporta a Excel el debe y haber de clientes o proveedores: se eligen los
/// filtros, se visualiza y se descarga.
///
/// Con [holders] permite elegir de quiénes; sin ellos, [onGenerate] recibe null
/// y quien llama ya sabe de qué cuenta se trata.
Future<void> showLedgerExcelDialog(
  BuildContext context, {
  required String title,
  required String fileName,
  List<CofiDropdownItem>? holders,
  String holdersLabel = '',
  DateTimeRange? initialDateRange,
  required Future<Uint8List> Function(
    List<int>? holdersId, {
    DateTime? startDate,
    DateTime? endDate,
  })
  onGenerate,
}) {
  var selected = <int>{};
  var dateRange = initialDateRange;

  return showDialog(
    context: context,
    builder: (_) => ExcelFilterViewerDialog(
      title: title,
      fileName: fileName,
      filterChild: StatefulBuilder(
        builder: (context, setFilterState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (holders != null) ...[
              CofiMultiDropdownInput(
                items: holders,
                label: holdersLabel,
                hint: 'Todos los ${holdersLabel.toLowerCase()}',
                prefixIcon: Icons.people_outline,
                initialValue: selected,
                onChanged: (value) =>
                    setFilterState(() => selected = value ?? {}),
              ),
              const SizedBox(height: 16),
            ],
            DateRangeField(
              dateRange: dateRange,
              onChanged: (value) => setFilterState(() => dateRange = value),
            ),
          ],
        ),
      ),
      onGenerateExcel: () => onGenerate(
        selected.isEmpty ? null : selected.toList(),
        startDate: dateRange?.start,
        endDate: dateRange?.end,
      ),
    ),
  );
}
