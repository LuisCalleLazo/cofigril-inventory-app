import 'dart:typed_data';

import 'package:cofigril_app/widgets/dialog/filter_viewer_dialog.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

/// Diálogo profesional y responsivo para visualizar PDF con filtros integrados.
/// - **Izquierda (o principal)**: Previsualización interactiva del PDF con botones de impresión y descarga.
/// - **Derecha (Panel reducido)**: Espacio personalizable para los filtros del reporte + botón "Visualizar".
class PdfFilterViewerDialog extends StatelessWidget {
  final String title;
  final String fileName;
  final Widget filterChild;
  final Future<Uint8List?> Function() onGeneratePdf;
  final Uint8List? initialBytes;
  final String visualizeButtonText;
  final double filterPanelWidth;

  /// Si genera el PDF al abrirse. En false espera a que el usuario configure
  /// los filtros y presione el botón.
  final bool autoGenerate;

  const PdfFilterViewerDialog({
    super.key,
    this.title = 'Reporte PDF',
    this.fileName = 'reporte.pdf',
    required this.filterChild,
    required this.onGeneratePdf,
    this.initialBytes,
    this.visualizeButtonText = 'Visualizar',
    this.filterPanelWidth = 320,
    this.autoGenerate = true,
  });

  /// Helper estático para mostrar el diálogo fácilmente.
  static Future<void> show(
    BuildContext context, {
    String title = 'Reporte PDF',
    String fileName = 'reporte.pdf',
    required Widget filterChild,
    required Future<Uint8List?> Function() onGeneratePdf,
    Uint8List? initialBytes,
    String visualizeButtonText = 'Visualizar',
    double filterPanelWidth = 320,
    bool autoGenerate = true,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => PdfFilterViewerDialog(
        title: title,
        fileName: fileName,
        filterChild: filterChild,
        onGeneratePdf: onGeneratePdf,
        initialBytes: initialBytes,
        visualizeButtonText: visualizeButtonText,
        filterPanelWidth: filterPanelWidth,
        autoGenerate: autoGenerate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FilterViewerDialog(
      title: title,
      formatName: 'PDF',
      icon: Icons.picture_as_pdf_outlined,
      filterChild: filterChild,
      onGenerate: onGeneratePdf,
      initialBytes: initialBytes,
      visualizeButtonText: visualizeButtonText,
      filterPanelWidth: filterPanelWidth,
      autoGenerate: autoGenerate,
      actions: [
        FilterViewerAction(
          tooltip: 'Imprimir',
          icon: Icons.print_outlined,
          onPressed: _print,
        ),
        FilterViewerAction(
          tooltip: 'Descargar',
          icon: Icons.download_outlined,
          onPressed: _download,
        ),
      ],
      previewBuilder: (bytes) => PdfPreview(
        // Una copia: en web, pdf.js se queda con los bytes que recibe y los
        // deja vacíos para la descarga y para volver a dibujar
        build: (format) => Uint8List.fromList(bytes),
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        useActions: false, // Usamos los botones de la barra superior
      ),
    );
  }

  Future<void> _print(BuildContext context, Uint8List bytes) async {
    try {
      await Printing.layoutPdf(
        onLayout: (format) async => bytes,
        name: fileName,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('No se pudo imprimir: $e')));
      }
    }
  }

  Future<void> _download(BuildContext context, Uint8List bytes) async {
    try {
      final cleanBytes = Uint8List.fromList(bytes);
      await Printing.sharePdf(bytes: cleanBytes, filename: fileName);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al descargar: $e')));
      }
    }
  }
}
