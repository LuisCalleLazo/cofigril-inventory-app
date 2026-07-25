import 'package:flutter/material.dart';
import 'package:cofigril_app/data/mock_data.dart';

class ProductsPage extends StatefulWidget {
  static String name = 'products_page';
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  String _search = '';
  String? _filterCategory;

  List<MockProduct> get _filtered => MockData.products.where((p) {
    final matchSearch = _search.isEmpty ||
        p.name.toLowerCase().contains(_search.toLowerCase()) ||
        p.code.toLowerCase().contains(_search.toLowerCase());
    final matchCat = _filterCategory == null || p.categoryCode == _filterCategory;
    return matchSearch && matchCat;
  }).toList();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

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
                      Text('Productos', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text('${MockData.products.length} productos en catálogo', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.file_download_outlined, size: 18), label: const Text('Reporte')),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => _showProductDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nuevo Producto'),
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
                              _Th('Nombre del producto', flex: 5),
                              _Th('Categoría', flex: 3),
                              _Th('U.M.', flex: 1),
                              _Th('Locación', flex: 3),
                              _Th('Acciones', flex: 2, center: true),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        ..._filtered.asMap().entries.map((entry) {
                          final i = entry.key;
                          final prod = entry.value;
                          final catName = MockData.getCategoryName(prod.categoryCode);
                          final locName = MockData.getLocationName(prod.locationCode);

                          return Column(
                            children: [
                              Container(
                                color: i.isOdd ? cs.surfaceContainerLowest : cs.surface,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(flex: 2, child: Text(prod.code, style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: cs.primary))),
                                    Expanded(flex: 5, child: Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: Text(prod.name, style: tt.bodyMedium),
                                    )),
                                    Expanded(flex: 3, child: Text(catName, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant), maxLines: 2, overflow: TextOverflow.ellipsis)),
                                    Expanded(
                                      flex: 1,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                        decoration: BoxDecoration(color: cs.tertiaryContainer, borderRadius: BorderRadius.circular(4)),
                                        child: Text(prod.unit, style: tt.labelSmall?.copyWith(color: cs.onTertiaryContainer, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                                      ),
                                    ),
                                    Expanded(flex: 3, child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      child: Text(locName, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    )),
                                    Expanded(flex: 2, child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        IconButton(icon: const Icon(Icons.edit_outlined, size: 18), onPressed: () {}),
                                        IconButton(icon: const Icon(Icons.visibility_outlined, size: 18), onPressed: () {}),
                                      ],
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

  void _showProductDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Producto'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  SizedBox(width: 120, child: TextField(decoration: const InputDecoration(labelText: 'Código'))),
                  const SizedBox(width: 12),
                  const Expanded(child: TextField(decoration: InputDecoration(labelText: 'Nombre'))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Categoría'),
                      items: MockData.categories.map((c) => DropdownMenuItem(value: c.code, child: Text('${c.code} - ${c.name}', overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (_) {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 100,
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'U.M.'),
                      items: const [
                        DropdownMenuItem(value: 'KG', child: Text('KG')),
                        DropdownMenuItem(value: 'PZA', child: Text('PZA')),
                        DropdownMenuItem(value: 'MTR', child: Text('MTR')),
                        DropdownMenuItem(value: 'LT', child: Text('LT')),
                        DropdownMenuItem(value: 'CON', child: Text('CON')),
                      ],
                      onChanged: (_) {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Locación'),
                items: MockData.locations.map((l) => DropdownMenuItem(value: l.code, child: Text('${l.code} - ${l.name}', overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (_) {},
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
