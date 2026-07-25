import 'package:flutter/material.dart';
import 'package:cofigril_app/data/mock_data.dart';
import 'package:intl/intl.dart';

class PriceProductPage extends StatefulWidget {
  static String name = 'price_product_page';
  const PriceProductPage({super.key});

  @override
  State<PriceProductPage> createState() => _PriceProductPageState();
}

class _PriceProductPageState extends State<PriceProductPage> {
  String _search = '';
  String? _filterCategory;

  List<MockPrice> get _filtered {
    return MockData.prices.where((price) {
      final product = MockData.products.firstWhere(
        (p) => p.code == price.productCode,
        orElse: () => MockProduct(code: '', name: '', categoryCode: '', unit: '', locationCode: ''),
      );
      final matchSearch = _search.isEmpty ||
          product.name.toLowerCase().contains(_search.toLowerCase()) ||
          price.productCode.toLowerCase().contains(_search.toLowerCase());
      final matchCat = _filterCategory == null || product.categoryCode == _filterCategory;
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
                      Text('Lista de Precios', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text('Precios de venta por producto', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.file_download_outlined, size: 18), label: const Text('Reporte')),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => _showPriceDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nuevo Precio'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 280,
                  child: TextField(
                    decoration: const InputDecoration(hintText: 'Buscar producto...', prefixIcon: Icon(Icons.search, size: 20), isDense: true),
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
                      const DropdownMenuItem(value: null, child: Text('Todas')),
                      ...MockData.categories.map((c) => DropdownMenuItem(value: c.code, child: Text('${c.code} - ${c.name}', overflow: TextOverflow.ellipsis))),
                    ],
                    onChanged: (v) => setState(() => _filterCategory = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Indicador de niveles
            Row(
              children: [
                _PriceLevelBadge(label: 'Precio 1', sub: 'Precio mayor', cs: cs, color: cs.primaryContainer, textColor: cs.onPrimaryContainer),
                const SizedBox(width: 8),
                _PriceLevelBadge(label: 'Precio 2', sub: 'Precio intermedio', cs: cs, color: cs.secondaryContainer, textColor: cs.onSecondaryContainer),
                const SizedBox(width: 8),
                _PriceLevelBadge(label: 'Precio 3', sub: 'Precio menor', cs: cs, color: cs.tertiaryContainer, textColor: cs.onTertiaryContainer),
              ],
            ),
            const SizedBox(height: 12),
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
                              _Th('Precio 1 (Bs)', flex: 2, center: true),
                              _Th('Precio 2 (Bs)', flex: 2, center: true),
                              _Th('Precio 3 (Bs)', flex: 2, center: true),
                              _Th('Moneda', flex: 1, center: true),
                              _Th('Vigencia', flex: 2),
                              _Th('Acción', flex: 1, center: true),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        ..._filtered.asMap().entries.map((entry) {
                          final i = entry.key;
                          final price = entry.value;
                          final product = MockData.products.firstWhere(
                            (p) => p.code == price.productCode,
                            orElse: () => MockProduct(code: price.productCode, name: price.productCode, categoryCode: '', unit: '', locationCode: ''),
                          );

                          return Column(
                            children: [
                              Container(
                                color: i.isOdd ? cs.surfaceContainerLowest : cs.surface,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(flex: 2, child: Text(product.code, style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: cs.primary))),
                                    Expanded(flex: 4, child: Text(product.name, style: tt.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis)),
                                    Expanded(flex: 2, child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(8)),
                                      child: Text(fmt.format(price.price1), style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700, color: cs.onPrimaryContainer), textAlign: TextAlign.center),
                                    )),
                                    Expanded(flex: 2, child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(color: cs.secondaryContainer, borderRadius: BorderRadius.circular(8)),
                                      child: Text(fmt.format(price.price2), style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600, color: cs.onSecondaryContainer), textAlign: TextAlign.center),
                                    )),
                                    Expanded(flex: 2, child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(color: cs.tertiaryContainer, borderRadius: BorderRadius.circular(8)),
                                      child: Text(fmt.format(price.price3), style: tt.labelMedium?.copyWith(color: cs.onTertiaryContainer), textAlign: TextAlign.center),
                                    )),
                                    Expanded(flex: 1, child: Text(price.currency, textAlign: TextAlign.center, style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant))),
                                    Expanded(flex: 2, child: Text(price.since, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
                                    Expanded(flex: 1, child: Center(child: IconButton(icon: const Icon(Icons.edit_outlined, size: 18), onPressed: () {}))),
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

  void _showPriceDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Precio'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Producto'),
                items: MockData.products.map((p) => DropdownMenuItem(value: p.code, child: Text('${p.code} - ${p.name}', overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (_) {},
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextField(decoration: const InputDecoration(labelText: 'Precio 1'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(decoration: const InputDecoration(labelText: 'Precio 2'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(decoration: const InputDecoration(labelText: 'Precio 3'))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(width: 120, child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Moneda'),
                    items: const [DropdownMenuItem(value: 'BOB', child: Text('BOB')), DropdownMenuItem(value: 'USD', child: Text('USD'))],
                    onChanged: (_) {},
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(decoration: const InputDecoration(labelText: 'Vigencia desde'), controller: TextEditingController(text: '2026-01-01'))),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Guardar')),
        ],
      ),
    );
  }
}

class _PriceLevelBadge extends StatelessWidget {
  final String label;
  final String sub;
  final ColorScheme cs;
  final Color color;
  final Color textColor;
  const _PriceLevelBadge({required this.label, required this.sub, required this.cs, required this.color, required this.textColor});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textColor)),
      Text(sub, style: TextStyle(fontSize: 10, color: textColor.withValues(alpha: 0.8))),
    ]),
  );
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
