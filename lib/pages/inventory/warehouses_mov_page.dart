import 'package:flutter/material.dart';
import 'package:cofigril_app/data/mock_data.dart';
import 'package:intl/intl.dart';

class WarehousesMovPage extends StatefulWidget {
  static String name = 'warehouses_mov_page';
  const WarehousesMovPage({super.key});

  @override
  State<WarehousesMovPage> createState() => _WarehousesMovPageState();
}

class _WarehousesMovPageState extends State<WarehousesMovPage> {
  String _search = '';
  String? _filterLocation;
  String? _filterDocType;

  List<MockLot> get _filtered {
    return MockData.lots.where((lot) {
      final name = MockData.getProductName(lot.productCode).toLowerCase();
      final matchSearch = _search.isEmpty || name.contains(_search.toLowerCase()) || lot.id.contains(_search) || lot.productCode.contains(_search);
      final matchLoc = _filterLocation == null || lot.locationCode == _filterLocation;
      final matchDoc = _filterDocType == null || lot.documentType == _filterDocType;
      return matchSearch && matchLoc && matchDoc;
    }).toList();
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
                      Text('Movimientos de Almacén', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text('Lotes, partidas y stock por ubicación', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.file_download_outlined, size: 18),
                  label: const Text('Reporte'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => _showMovDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nuevo Movimiento'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Resumen de tipos de documentos ────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: MockData.documentTypes.entries.take(6).map((e) =>
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text('${e.key}: ${e.value}', style: const TextStyle(fontSize: 11)),
                      onPressed: () => setState(() => _filterDocType = _filterDocType == e.key ? null : e.key),
                      backgroundColor: _filterDocType == e.key ? cs.primaryContainer : null,
                    ),
                  ),
                ).toList(),
              ),
            ),
            const SizedBox(height: 12),

            // ── Filtros ───────────────────────────────────────────────
            Row(
              children: [
                SizedBox(
                  width: 280,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Buscar lote o producto...',
                      prefixIcon: Icon(Icons.search, size: 20),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 260,
                  child: DropdownButtonFormField<String>(
                    isDense: true,
                    decoration: const InputDecoration(labelText: 'Filtrar por locación'),
                    value: _filterLocation,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Todas las locaciones')),
                      ...MockData.locations.map((l) => DropdownMenuItem(value: l.code, child: Text('${l.code} - ${l.name}', overflow: TextOverflow.ellipsis))),
                    ],
                    onChanged: (v) => setState(() => _filterLocation = v),
                  ),
                ),
                const Spacer(),
                Text('${_filtered.length} registros', style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 16),

            // ── Tabla ─────────────────────────────────────────────────
            Expanded(
              child: Card(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          color: cs.surfaceContainerLow,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              _Th('Lote / Partida', flex: 2),
                              _Th('Producto', flex: 4),
                              _Th('Categoría', flex: 2),
                              _Th('Locación', flex: 3),
                              _Th('Cantidad', flex: 2),
                              _Th('Costo unit.', flex: 2),
                              _Th('Tipo doc.', flex: 2),
                              _Th('Fecha ingreso', flex: 2),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        ..._filtered.asMap().entries.map((entry) {
                          final i = entry.key;
                          final lot = entry.value;
                          final product = MockData.products.firstWhere(
                            (p) => p.code == lot.productCode,
                            orElse: () => MockProduct(code: lot.productCode, name: lot.productCode, categoryCode: '', unit: 'UND', locationCode: ''),
                          );
                          final locName = MockData.getLocationName(lot.locationCode);
                          final catName = MockData.getCategoryName(product.categoryCode);

                          return Column(
                            children: [
                              Container(
                                color: i.isOdd ? cs.surfaceContainerLowest : cs.surface,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(lot.id, style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: cs.primary)),
                                          Text(lot.productCode, style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                                        ],
                                      ),
                                    ),
                                    Expanded(flex: 4, child: Text(product.name, style: tt.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis)),
                                    Expanded(flex: 2, child: Text(catName, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(lot.locationCode, style: tt.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.primary)),
                                          Text(locName, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant), maxLines: 1, overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        '${fmt.format(lot.quantity)} ${product.unit}',
                                        style: tt.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    Expanded(flex: 2, child: Text('Bs ${fmt.format(lot.unitCost)}', style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
                                    Expanded(
                                      flex: 2,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: cs.secondaryContainer,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(lot.documentType, style: tt.labelSmall?.copyWith(color: cs.onSecondaryContainer, fontWeight: FontWeight.w700)),
                                      ),
                                    ),
                                    Expanded(flex: 2, child: Text(lot.entryDate, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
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

  void _showMovDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Movimiento de Almacén'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Tipo de documento'),
                items: MockData.documentTypes.entries.map((e) =>
                  DropdownMenuItem(value: e.key, child: Text('${e.key} - ${e.value}'))).toList(),
                onChanged: (_) {},
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Producto'),
                items: MockData.products.map((p) =>
                  DropdownMenuItem(value: p.code, child: Text('${p.code} - ${p.name}'))).toList(),
                onChanged: (_) {},
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextField(decoration: const InputDecoration(labelText: 'Cantidad'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(decoration: const InputDecoration(labelText: 'Costo unitario'))),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Locación destino'),
                items: MockData.locations.map((l) =>
                  DropdownMenuItem(value: l.code, child: Text('${l.code} - ${l.name}', overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (_) {},
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Registrar')),
        ],
      ),
    );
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
