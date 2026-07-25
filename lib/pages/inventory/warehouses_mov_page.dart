// lib/pages/warehouses_mov_page.dart
import 'package:cofigril_app/services/notes_service.dart';
import 'package:flutter/material.dart';
import 'package:cofigril_app/models/note_model.dart';
import 'package:intl/intl.dart';
import 'dart:typed_data';
import 'package:printing/printing.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:share_plus/share_plus.dart';

class WarehousesMovPage extends StatefulWidget {
  static String name = 'warehouses_mov_page';
  const WarehousesMovPage({super.key});

  @override
  State<WarehousesMovPage> createState() => _WarehousesMovPageState();
}

class _WarehousesMovPageState extends State<WarehousesMovPage> {
  List<NoteModel> _notes = [];
  bool _isLoading = true;
  String _search = '';
  bool _isLoadingPdf = false;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() => _isLoading = true);
    try {
      setState(() {
        _notes = MockNoteData.getNotes();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al cargar notas: $e')));
      }
    }
  }

  List<NoteModel> get _filteredNotes {
    if (_search.isEmpty) return _notes;
    return _notes.where((note) {
      final searchLower = _search.toLowerCase();
      return note.numero.toLowerCase().contains(searchLower) ||
          note.cliente.toLowerCase().contains(searchLower) ||
          note.tipo.toLowerCase().contains(searchLower);
    }).toList();
  }

  Color _getTipoColor(String tipo, ColorScheme cs) {
    switch (tipo) {
      case 'Venta':
        return Colors.green;
      case 'Compra':
        return Colors.blue;
      case 'Ingreso':
        return Colors.orange;
      case 'Salida':
        return Colors.red;
      case 'Traspaso':
        return Colors.purple;
      default:
        return cs.primary;
    }
  }

  IconData _getTipoIcon(String tipo) {
    switch (tipo) {
      case 'Venta':
        return Icons.sell_outlined;
      case 'Compra':
        return Icons.shopping_cart_outlined;
      case 'Ingreso':
        return Icons.arrow_downward;
      case 'Salida':
        return Icons.arrow_upward;
      case 'Traspaso':
        return Icons.swap_horiz;
      default:
        return Icons.note;
    }
  }

  // Obtener PDF del servicio según tipo
  Future<Uint8List> _getPdfBytes(NoteModel note) async {
    switch (note.tipo) {
      case 'Venta':
        return await NoteService.getNotaVenta();
      case 'Compra':
        return await NoteService.getNotaCompra();
      case 'Ingreso':
        return await NoteService.getNotaIngreso();
      case 'Salida':
        return await NoteService.getNotaSalida();
      case 'Traspaso':
        return await NoteService.getNotaTraspaso();
      default:
        throw Exception('Tipo de nota no soportado');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final fmt = NumberFormat('#,##0.00', 'es_BO');

    return Scaffold(
      backgroundColor: cs.surface,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notas de Almacén',
                        style: tt.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Listado de movimientos de almacén',
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _loadNotes(),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Actualizar'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Filtro de búsqueda ───────────────────────────────────
            Row(
              children: [
                SizedBox(
                  width: 400,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Buscar por número, cliente o tipo...',
                      prefixIcon: Icon(Icons.search, size: 20),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ),
                const Spacer(),
                Text(
                  '${_filteredNotes.length} notas',
                  style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Tabla ─────────────────────────────────────────────────
            Expanded(
              child: Card(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(
                          child: Column(
                            children: [
                              Container(
                                color: cs.surfaceContainerLow,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    const _Th('N° Nota', flex: 2),
                                    const _Th('Tipo', flex: 2),
                                    const _Th('Cliente / Referencia', flex: 4),
                                    const _Th('Fecha', flex: 2),
                                    const _Th('Total', flex: 2),
                                    const _Th('Artículos', flex: 2),
                                    const _Th('Acciones', flex: 2),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),
                              ..._filteredNotes.asMap().entries.map((entry) {
                                final i = entry.key;
                                final note = entry.value;
                                final tipoColor = _getTipoColor(note.tipo, cs);

                                return Column(
                                  children: [
                                    Container(
                                      color: i.isOdd
                                          ? cs.surfaceContainerLowest
                                          : cs.surface,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 2,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  note.numero,
                                                  style: tt.labelMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: cs.primary,
                                                      ),
                                                ),
                                                Text(
                                                  '${note.items.length} items',
                                                  style: tt.labelSmall
                                                      ?.copyWith(
                                                        color:
                                                            cs.onSurfaceVariant,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: tipoColor.withOpacity(
                                                  0.15,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                  color: tipoColor.withOpacity(
                                                    0.3,
                                                  ),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    _getTipoIcon(note.tipo),
                                                    size: 14,
                                                    color: tipoColor,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    note.tipo,
                                                    style: tt.labelSmall
                                                        ?.copyWith(
                                                          color: tipoColor,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 4,
                                            child: Text(
                                              note.cliente,
                                              style: tt.bodySmall,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              note.fecha,
                                              style: tt.bodySmall?.copyWith(
                                                color: cs.onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              'Bs ${fmt.format(note.total)}',
                                              style: tt.bodySmall?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: tipoColor,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              '${note.items.length}',
                                              style: tt.bodySmall?.copyWith(
                                                color: cs.onSurfaceVariant,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                IconButton(
                                                  onPressed: () => _verNotaPdf(
                                                    context,
                                                    note,
                                                  ),
                                                  icon: Icon(
                                                    Icons.visibility,
                                                    size: 20,
                                                    color: cs.primary,
                                                  ),
                                                  tooltip: 'Ver PDF',
                                                ),
                                                IconButton(
                                                  onPressed: () =>
                                                      _imprimirNota(
                                                        context,
                                                        note,
                                                      ),
                                                  icon: Icon(
                                                    Icons.print,
                                                    size: 20,
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                  tooltip: 'Imprimir',
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Divider(height: 1),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Ver PDF en diálogo ──────────────────────────────────────────
  void _verNotaPdf(BuildContext context, NoteModel note) async {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Row(
              children: [
                Icon(
                  _getTipoIcon(note.tipo),
                  color: _getTipoColor(
                    note.tipo,
                    Theme.of(context).colorScheme,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${note.tipo} - ${note.numero}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            content: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              height: MediaQuery.of(context).size.height * 0.7,
              child: FutureBuilder<Uint8List>(
                future: _getPdfBytes(note),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Cargando PDF...'),
                        ],
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text('Error al cargar el PDF'),
                          Text(
                            snapshot.error.toString(),
                            style: const TextStyle(fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(
                      child: Text('No se pudo cargar el PDF'),
                    );
                  }

                  // Mostrar el PDF real con SfPdfViewer
                  return SfPdfViewer.memory(
                    snapshot.data!,
                    enableTextSelection: true,
                    canShowScrollHead: true,
                    canShowScrollStatus: true,
                    pageLayoutMode: PdfPageLayoutMode.single,
                  );
                },
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                label: const Text('Cerrar'),
              ),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _imprimirNota(context, note);
                },
                icon: const Icon(Icons.print),
                label: const Text('Imprimir'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _imprimirNota(BuildContext context, NoteModel note) async {
    try {
      final pdfBytes = await _getPdfBytes(note);

      await Printing.layoutPdf(
        onLayout: (format) async => pdfBytes,
        name: 'Nota ${note.tipo} ${note.numero}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al imprimir: $e')));
      }
    }
  }

  void _compartirNota(BuildContext context, NoteModel note) async {
    try {
      final pdfBytes = await _getPdfBytes(note);

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/nota_${note.numero}.pdf');
      await file.writeAsBytes(pdfBytes);

      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'Nota ${note.tipo} - ${note.numero}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al compartir: $e')));
      }
    }
  }
}

class _Th extends StatelessWidget {
  final String text;
  final int flex;
  const _Th(this.text, {required this.flex});

  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
