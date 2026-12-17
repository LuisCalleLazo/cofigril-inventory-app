import 'dart:typed_data';

import 'package:cofigril_app/utils/file_saver.dart';
import 'package:cofigril_app/widgets/dialog/filter_viewer_dialog.dart';
import 'package:cofigril_app/widgets/table/excel_preview.dart';
import 'package:flutter/material.dart';

/// Diálogo de reportes en Excel: se configuran los filtros, se visualiza el
/// archivo `.xlsx` y se descarga ese mismo archivo.
class ExcelFilterViewerDialog extends StatelessWidget {
  final String title;
  final String fileName;
  final Widget filterChild;
  final Future<Uint8List?> Function() onGenerateExcel;

  const ExcelFilterViewerDialog({
    super.key,
    required this.title,
    required this.fileName,
    required this.filterChild,
    required this.onGenerateExcel,
  });

  static const _mimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  @override
  Widget build(BuildContext context) {
    return FilterViewerDialog(
      title: title,
      formatName: 'Excel',
      icon: Icons.table_view_outlined,
      filterChild: filterChild,
      onGenerate: onGenerateExcel,
      autoGenerate: false,
      actions: [
        FilterViewerAction(
          tooltip: 'Descargar',
          icon: Icons.download_outlined,
          onPressed: _download,
        ),
      ],
      previewBuilder: (bytes) => ExcelPreview(bytes: bytes),
    );
  }

  Future<void> _download(BuildContext context, Uint8List bytes) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final message = await saveFile(
        bytes: bytes,
        fileName: fileName,
        mimeType: _mimeType,
      );
      if (message == null) return;
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error al descargar: $e')));
    }
  }
}
