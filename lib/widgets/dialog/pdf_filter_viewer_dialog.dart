import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

/// Diálogo profesional y responsivo para visualizar PDF con filtros integrados.
/// - **Izquierda (o principal)**: Previsualización interactiva del PDF con botones de impresión y descarga.
/// - **Derecha (Panel reducido)**: Espacio personalizable para los filtros del reporte + botón "Visualizar".
class PdfFilterViewerDialog extends StatefulWidget {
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
  State<PdfFilterViewerDialog> createState() => _PdfFilterViewerDialogState();
}

class _PdfFilterViewerDialogState extends State<PdfFilterViewerDialog> {
  /// Panel de filtros en pantallas angostas
  final _filterTileController = ExpansibleController();

  Uint8List? _bytes;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _bytes = widget.initialBytes;
    if (_bytes == null && widget.autoGenerate) {
      _generatePdf();
    }
  }

  @override
  void dispose() {
    _filterTileController.dispose();
    super.dispose();
  }

  Future<void> _generatePdf() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final pdfBytes = await widget.onGeneratePdf();
      if (mounted) {
        setState(() {
          _bytes = pdfBytes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al generar el PDF: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _print(BuildContext context) async {
    if (_bytes == null || _bytes!.isEmpty) return;
    try {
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
    if (_bytes == null || _bytes!.isEmpty) return;
    try {
      final cleanBytes = Uint8List.fromList(_bytes!);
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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final size = MediaQuery.of(context).size;

    final dialogWidth = (size.width * 0.9).clamp(340.0, 1300.0);
    final dialogHeight = (size.height * 0.88).clamp(480.0, 900.0);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: SizedBox(
        width: dialogWidth,
        height: dialogHeight,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 800;

              if (isNarrow) {
                return _buildNarrowLayout(cs, theme);
              }
              return _buildWideLayout(cs, theme);
            },
          ),
        ),
      ),
    );
  }

  // ── Layout de Pantalla Ancha (PDF a la Izquierda, Filtros a la Derecha) ───

  Widget _buildWideLayout(ColorScheme cs, ThemeData theme) {
    return Row(
      children: [
        // ── Izquierda: Previsualización del PDF y Toolbar superior ───────
        Expanded(
          child: Column(
            children: [
              _buildHeaderBar(cs, theme, showCloseInHeader: false),
              const Divider(height: 1),
              Expanded(child: _buildPdfPreviewArea(cs, theme)),
            ],
          ),
        ),

        // Divisor vertical
        VerticalDivider(width: 1, color: cs.outlineVariant),

        // ── Derecha: Panel de Filtros Reducido ─────────────────────────────
        SizedBox(
          width: widget.filterPanelWidth.clamp(260.0, 400.0),
          child: Column(
            children: [
              _buildFilterHeader(cs, theme),
              const Divider(height: 1),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: widget.filterChild,
                ),
              ),
              const Divider(height: 1),
              _buildFilterActions(cs, theme),
            ],
          ),
        ),
      ],
    );
  }

  // ── Layout Estrecho / Móvil (Acordeón o Secciones en Columna) ──────────────

  Widget _buildNarrowLayout(ColorScheme cs, ThemeData theme) {
    return Column(
      children: [
        _buildHeaderBar(cs, theme, showCloseInHeader: true),
        const Divider(height: 1),

        // Acordeón de Filtros en la parte superior para móviles
        ExpansionTile(
          controller: _filterTileController,
          initiallyExpanded: !widget.autoGenerate,
          shape: const Border(),
          leading: Icon(Icons.filter_alt_outlined, color: cs.primary),
          title: Text(
            'Filtros del reporte',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            widget.filterChild,
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: _buildVisualizeButton(
                cs,
                // Cierra los filtros para dejarle el espacio al PDF
                beforeGenerate: _filterTileController.collapse,
              ),
            ),
          ],
        ),
        const Divider(height: 1),

        // Previsualización del PDF abajo
        Expanded(child: _buildPdfPreviewArea(cs, theme)),
      ],
    );
  }

  // ── Componentes de la Interfaz ─────────────────────────────────────────────

  Widget _buildHeaderBar(
    ColorScheme cs,
    ThemeData theme, {
    required bool showCloseInHeader,
  }) {
    final hasPdf = _bytes != null && _bytes!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: cs.surfaceContainerHigh.withValues(alpha: 0.6),
      child: Row(
        children: [
          Icon(Icons.picture_as_pdf, size: 22, color: cs.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Imprimir',
            child: IconButton(
              icon: const Icon(Icons.print_outlined, size: 20),
              onPressed: hasPdf && !_isLoading ? () => _print(context) : null,
            ),
          ),
          Tooltip(
            message: 'Descargar',
            child: IconButton(
              icon: const Icon(Icons.download_outlined, size: 20),
              onPressed: hasPdf && !_isLoading
                  ? () => _download(context)
                  : null,
            ),
          ),
          if (showCloseInHeader) ...[
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterHeader(ColorScheme cs, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: cs.surfaceContainerHigh.withValues(alpha: 0.3),
      child: Row(
        children: [
          Icon(Icons.tune_outlined, size: 18, color: cs.primary),
          const SizedBox(width: 8),
          Text(
            'Filtros',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            tooltip: 'Cerrar',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterActions(ColorScheme cs, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(width: double.infinity, child: _buildVisualizeButton(cs)),
    );
  }

  Widget _buildVisualizeButton(ColorScheme cs, {VoidCallback? beforeGenerate}) {
    return FilledButton.icon(
      onPressed: _isLoading
          ? null
          : () {
              beforeGenerate?.call();
              _generatePdf();
            },
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: _isLoading
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: cs.onPrimary,
              ),
            )
          : const Icon(Icons.visibility_outlined, size: 18),
      label: Text(
        _isLoading ? 'Generando...' : widget.visualizeButtonText,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildPdfPreviewArea(ColorScheme cs, ThemeData theme) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Generando vista previa del PDF...',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: cs.error),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: cs.error),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _generatePdf,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (_bytes == null || _bytes!.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.picture_as_pdf_outlined,
                size: 56,
                color: cs.onSurfaceVariant.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 16),
              Text(
                'Sin vista previa',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Configure los filtros y presione "${widget.visualizeButtonText}" para generar el reporte.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return PdfPreview(
      build: (format) => _bytes!,
      canChangeOrientation: false,
      canChangePageFormat: false,
      canDebug: false,
      useActions: false, // Usamos los botones superiores de la app bar
    );
  }
}
