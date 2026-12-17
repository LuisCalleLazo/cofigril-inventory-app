import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

class PdfViewerDialog extends StatefulWidget {
  final Uint8List? bytes;
  final Future<Uint8List> Function()? loadPdf;
  final String title;
  final String fileName;

  const PdfViewerDialog({
    super.key,
    this.bytes,
    this.loadPdf,
    this.title = 'Documento',
    this.fileName = 'documento.pdf',
  }) : assert(bytes != null || loadPdf != null);

  static Future<void> show(
    BuildContext context, {
    Uint8List? bytes,
    Future<Uint8List> Function()? loadPdf,
    String title = 'Documento',
    String fileName = 'documento.pdf',
  }) {
    return showDialog(
      context: context,
      builder: (_) => PdfViewerDialog(
        bytes: bytes,
        loadPdf: loadPdf,
        title: title,
        fileName: fileName,
      ),
    );
  }

  @override
  State<PdfViewerDialog> createState() => _PdfViewerDialogState();
}

class _PdfViewerDialogState extends State<PdfViewerDialog> {
  Uint8List? _bytes;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _bytes = widget.bytes;
    if (_bytes == null) _loadPdf();
  }

  Future<void> _loadPdf() async {
    final loadPdf = widget.loadPdf;
    if (loadPdf == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final bytes = await loadPdf();
      if (!mounted) return;
      if (bytes.isEmpty) {
        throw StateError('La respuesta del servidor no contiene el PDF.');
      }
      setState(() {
        _bytes = bytes;
        _isLoading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'No se pudo cargar el PDF: $error';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _print(BuildContext context) async {
    try {
      // Printing.layoutPdf abre el diálogo nativo de impresión
      // (o el del navegador en web) sin necesidad de rutas de archivo.
      await Printing.layoutPdf(
        onLayout: (format) async => _bytes!,
        name: widget.fileName,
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
        _bytes!,
      ); // fuerza buffer propio, offset 0
      debugPrint(
        'PDF bytes a descargar: ${cleanBytes.length}',
      ); // verifica que no sea 0 aquí

      await Printing.sharePdf(bytes: cleanBytes, filename: widget.fileName);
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
    final hasPdf = _bytes != null && _bytes!.isNotEmpty;
    return Dialog(
      child: SizedBox(
        width: size.width * 0.8,
        height: size.height * 0.85,
        child: Column(
          children: [
            AppBar(
              title: Text(widget.title),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  tooltip: 'Imprimir',
                  icon: const Icon(Icons.print),
                  onPressed: hasPdf && !_isLoading
                      ? () => _print(context)
                      : null,
                ),
                IconButton(
                  tooltip: 'Descargar',
                  icon: const Icon(Icons.download),
                  onPressed: hasPdf && !_isLoading
                      ? () => _download(context)
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Cargando PDF...'),
                        ],
                      ),
                    )
                  : _errorMessage != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline, size: 40),
                            const SizedBox(height: 12),
                            Text(_errorMessage!, textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: _loadPdf,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : PdfPreview(
                      // Una copia: en web, pdf.js se queda con los bytes que recibe
                      // y los deja vacíos para la descarga y para volver a dibujar
                      build: (format) async => Uint8List.fromList(_bytes!),
                      canChangeOrientation: false,
                      canChangePageFormat: false,
                      canDebug: false,
                      useActions: false,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
