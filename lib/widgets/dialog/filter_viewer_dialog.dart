import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Botón de la barra superior; se habilita cuando ya hay un archivo generado.
class FilterViewerAction {
  final String tooltip;
  final IconData icon;
  final Future<void> Function(BuildContext context, Uint8List bytes) onPressed;

  const FilterViewerAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });
}

/// Base de los diálogos de reportes: primero los filtros, luego la vista previa
/// del archivo generado. No conoce el formato; eso lo define cada diálogo
/// (`FilterViewerDialog`, `ExcelFilterViewerDialog`).
/// - **Izquierda (o principal)**: vista previa y acciones.
/// - **Derecha (panel reducido)**: filtros + botón "Visualizar".
class FilterViewerDialog extends StatefulWidget {
  final String title;

  /// Nombre del formato en los mensajes: "PDF", "Excel".
  final String formatName;
  final IconData icon;
  final List<FilterViewerAction> actions;
  final Widget filterChild;
  final Future<Uint8List?> Function() onGenerate;
  final Widget Function(Uint8List bytes) previewBuilder;
  final Uint8List? initialBytes;
  final String visualizeButtonText;
  final double filterPanelWidth;

  /// Si genera el archivo al abrirse. En false espera a que el usuario
  /// configure los filtros y presione el botón.
  final bool autoGenerate;

  const FilterViewerDialog({
    super.key,
    required this.title,
    required this.formatName,
    required this.icon,
    required this.actions,
    required this.filterChild,
    required this.onGenerate,
    required this.previewBuilder,
    this.initialBytes,
    this.visualizeButtonText = 'Visualizar',
    this.filterPanelWidth = 320,
    this.autoGenerate = true,
  });

  @override
  State<FilterViewerDialog> createState() => _FilterViewerDialogState();
}

class _FilterViewerDialogState extends State<FilterViewerDialog> {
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
      _generate();
    }
  }

  @override
  void dispose() {
    _filterTileController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final bytes = await widget.onGenerate();
      if (mounted) {
        setState(() {
          _bytes = bytes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al generar el ${widget.formatName}: $e';
          _isLoading = false;
        });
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

  // ── Layout de Pantalla Ancha (Vista previa a la Izquierda, Filtros a la Derecha) ───

  Widget _buildWideLayout(ColorScheme cs, ThemeData theme) {
    return Row(
      children: [
        // ── Izquierda: Vista previa y Toolbar superior ───────
        Expanded(
          child: Column(
            children: [
              _buildHeaderBar(cs, theme, showCloseInHeader: false),
              const Divider(height: 1),
              Expanded(child: _buildPreviewArea(cs, theme)),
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
                // Cierra los filtros para dejarle el espacio a la vista previa
                beforeGenerate: _filterTileController.collapse,
              ),
            ),
          ],
        ),
        const Divider(height: 1),

        // Vista previa abajo
        Expanded(child: _buildPreviewArea(cs, theme)),
      ],
    );
  }

  // ── Componentes de la Interfaz ─────────────────────────────────────────────

  Widget _buildHeaderBar(
    ColorScheme cs,
    ThemeData theme, {
    required bool showCloseInHeader,
  }) {
    final hasFile = _bytes != null && _bytes!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: cs.surfaceContainerHigh.withValues(alpha: 0.6),
      child: Row(
        children: [
          Icon(widget.icon, size: 22, color: cs.primary),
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
          for (final action in widget.actions)
            IconButton(
              tooltip: action.tooltip,
              icon: Icon(action.icon, size: 20),
              onPressed: hasFile && !_isLoading
                  ? () => action.onPressed(context, _bytes!)
                  : null,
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
              _generate();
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

  Widget _buildPreviewArea(ColorScheme cs, ThemeData theme) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Generando vista previa del ${widget.formatName}...',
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
                onPressed: _generate,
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
                widget.icon,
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

    return widget.previewBuilder(_bytes!);
  }
}
