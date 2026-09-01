import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

class PdfViewerDialog extends StatelessWidget {
  final Uint8List bytes;
  final String title;
  final String fileName;

  const PdfViewerDialog({
    super.key,
    required this.bytes,
    this.title = 'Documento',
    this.fileName = 'documento.pdf',
  });

  static Future<void> show(
    BuildContext context, {
    required Uint8List bytes,
    String title = 'Documento',
    String fileName = 'documento.pdf',
  }) {
    return showDialog(
      context: context,
      builder: (_) =>
          PdfViewerDialog(bytes: bytes, title: title, fileName: fileName),
    );
  }

  Future<void> _print(BuildContext context) async {
    try {
      // Printing.layoutPdf abre el diálogo nativo de impresión
      // (o el del navegador en web) sin necesidad de rutas de archivo.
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

  Future<void> _download(BuildContext context) async {
    try {
      final cleanBytes = Uint8List.fromList(
        bytes,
      ); // fuerza buffer propio, offset 0
      debugPrint(
        'PDF bytes a descargar: ${cleanBytes.length}',
      ); // verifica que no sea 0 aquí

      await Printing.sharePdf(bytes: cleanBytes, filename: fileName);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al descargar: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Dialog(
      child: SizedBox(
        width: size.width * 0.8,
        height: size.height * 0.85,
        child: Column(
          children: [
            AppBar(
              title: Text(title),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  tooltip: 'Imprimir',
                  icon: const Icon(Icons.print),
                  onPressed: () => _print(context),
                ),
                IconButton(
                  tooltip: 'Descargar',
                  icon: const Icon(Icons.download),
                  onPressed: () => _download(context),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Expanded(
              child: PdfPreview(
                build: (format) => bytes,
                canChangeOrientation: false,
                canChangePageFormat: false,
                canDebug: false,
                useActions: false, // ocultamos la barra propia del preview
              ),
            ),
          ],
        ),
      ),
    );
  }
}
