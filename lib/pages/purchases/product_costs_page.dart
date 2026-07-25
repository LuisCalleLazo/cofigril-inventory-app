import 'package:flutter/material.dart';
import 'package:cofigril_app/data/mock_data.dart';
import 'package:intl/intl.dart';

class ProductCostsPage extends StatefulWidget {
  static String name = 'product_costs_page';
  const ProductCostsPage({super.key});

  @override
  State<ProductCostsPage> createState() => _ProductCostsPageState();
}

class _ProductCostsPageState extends State<ProductCostsPage> {
  String _search = '';
  String? _filterCategory;

  List<MockProduct> get _filtered {
    return MockData.products.where((p) {
      final matchSearch = _search.isEmpty ||
          p.name.toLowerCase().contains(_search.toLowerCase()) ||
          p.code.toLowerCase().contains(_search.toLowerCase());
      final matchCat = _filterCategory == null || p.categoryCode == _filterCategory;
      return matchSearch && matchCat;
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
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Costos de Productos', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text('Seguimiento de costos promedio y última compra', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.file_download_outlined, size: 18),
                  label: const Text('Reporte'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 280,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Buscar producto...',
                      prefixIcon: Icon(Icons.search, size: 20),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 240,
                  child: DropdownButtonFormField<String>(
                    isDense: true,
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    value: _filterCategory,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Todas las categorías')),
                      ...MockData.categories.map((c) => DropdownMenuItem(value: c.code, child: Text('${c.code} - ${c.name}', overflow: TextOverflow.ellipsis))),
                    ],
                    onChanged: (v) => setState(() => _filterCategory = v),
                  ),
                ),
                const Spacer(),
                Text('${_filtered.length} productos', style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 16),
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
                              _Th('Código', flex: 2),
                              _Th('Producto', flex: 4),
                              _Th('U.M.', flex: 1),
                              _Th('Costo Promedio', flex: 2, center: true),
                              _Th('Último Costo', flex: 2, center: true),
                              _Th('Variación', flex: 2, center: true),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        ..._filtered.asMap().entries.map((entry) {
                          final i = entry.key;
                          final prod = entry.value;
                          
                          // Mock cost calculation based on lots
                          final lots = MockData.lots.where((l) => l.productCode == prod.code).toList();
                          double totalQty = 0;
                          double totalCost = 0;
                          double lastCost = 0;
                          if (lots.isNotEmpty) {
                            for (var lot in lots) {
                              totalQty += lot.quantity;
                              totalCost += lot.quantity * lot.unitCost;
                            }
                            // Sort lots by entry date (simulated, we just take the last in list as most recent)
                            lastCost = lots.last.unitCost;
                          }
                          double avgCost = totalQty > 0 ? totalCost / totalQty : 0;
                          
                          // Variacion
                          double varPct = 0;
                          if (avgCost > 0) {
                            varPct = ((lastCost - avgCost) / avgCost) * 100;
                          }

                          return Column(
                            children: [
                              Container(
                                color: i.isOdd ? cs.surfaceContainerLowest : cs.surface,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(flex: 2, child: Text(prod.code, style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: cs.primary))),
                                    Expanded(flex: 4, child: Text(prod.name, style: tt.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis)),
                                    Expanded(flex: 1, child: Text(prod.unit, style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant))),
                                    Expanded(flex: 2, child: Text('Bs ${fmt.format(avgCost)}', textAlign: TextAlign.center, style: tt.bodyMedium)),
                                    Expanded(flex: 2, child: Text('Bs ${fmt.format(lastCost)}', textAlign: TextAlign.center, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
                                    Expanded(flex: 2, child: Center(
                                      child: lots.isEmpty ? const Text('—') : _VariationBadge(varPct),
                                    )),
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
}

class _VariationBadge extends StatelessWidget {
  final double variation;
  const _VariationBadge(this.variation);

  @override
  Widget build(BuildContext context) {
    if (variation == 0) return const Text('0%', style: TextStyle(fontSize: 12, color: Colors.grey));
    
    final isUp = variation > 0;
    final color = isUp ? Colors.red.shade700 : Colors.green.shade700;
    final bg = isUp ? Colors.red.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1);
    final icon = isUp ? Icons.arrow_upward : Icons.arrow_downward;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 2),
          Text('${variation.abs().toStringAsFixed(1)}%', style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _Th extends StatelessWidget {
  final String text;
  final int flex;
  final bool center;
  const _Th(this.text, {required this.flex, this.center = false});

  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: Text(
      text,
      textAlign: center ? TextAlign.center : TextAlign.left,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
