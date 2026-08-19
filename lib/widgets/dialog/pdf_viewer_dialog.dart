import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

class PdfViewerDialog extends StatelessWidget {
  final Uint8List bytes;
  final String title;

  const PdfViewerDialog({
    super.key,
    required this.bytes,
    this.title = 'Documento',
  });

  static Future<void> show(
    BuildContext context, {
    required Uint8List bytes,
    String title = 'Documento',
  }) {
    return showDialog(
      context: context,
      builder: (_) => PdfViewerDialog(bytes: bytes, title: title),
    );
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
                allowSharing: true,
                allowPrinting: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
