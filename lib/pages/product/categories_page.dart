import 'package:flutter/material.dart';
import 'package:cofigril_app/data/mock_data.dart';

class CategoriesPage extends StatefulWidget {
  static String name = 'categories_page';
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  String _search = '';

  List<MockCategory> get _filtered => MockData.categories
      .where((c) =>
          c.name.toLowerCase().contains(_search.toLowerCase()) ||
          c.code.toLowerCase().contains(_search.toLowerCase()))
      .toList();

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
                      Text('Categorías de Productos', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text('${MockData.categories.length} categorías registradas', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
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
                  onPressed: () => _showCategoryDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nueva Categoría'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 320,
              child: TextField(
                decoration: const InputDecoration(hintText: 'Buscar categoría...', prefixIcon: Icon(Icons.search, size: 20), isDense: true),
                onChanged: (v) => setState(() => _search = v),
              ),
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
                              _Th('Código', flex: 1),
                              _Th('Nombre', flex: 4),
                              _Th('Locación asignada', flex: 4),
                              _Th('Productos', flex: 2, center: true),
                              _Th('Acciones', flex: 2, center: true),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        ..._filtered.asMap().entries.map((entry) {
                          final i = entry.key;
                          final cat = entry.value;
                          final locName = cat.locationCode != null
                              ? '${cat.locationCode} - ${MockData.getLocationName(cat.locationCode!)}'
                              : '—';
                          final prodCount = MockData.products.where((p) => p.categoryCode == cat.code).length;

                          return Column(
                            children: [
                              Container(
                                color: i.isOdd ? cs.surfaceContainerLowest : cs.surface,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 1,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(color: cs.secondaryContainer, borderRadius: BorderRadius.circular(6)),
                                        child: Text(cat.code, style: tt.labelMedium?.copyWith(color: cs.onSecondaryContainer, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                                      ),
                                    ),
                                    Expanded(flex: 4, child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: Text(cat.name, style: tt.bodyMedium),
                                    )),
                                    Expanded(flex: 4, child: cat.locationCode != null
                                        ? Row(
                                            children: [
                                              Icon(Icons.warehouse_outlined, size: 14, color: cs.onSurfaceVariant),
                                              const SizedBox(width: 6),
                                              Expanded(child: Text(locName, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                            ],
                                          )
                                        : Text('Sin asignar', style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: prodCount > 0 ? cs.primaryContainer : cs.surfaceContainerHighest,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text('$prodCount', style: tt.labelMedium?.copyWith(color: prodCount > 0 ? cs.onPrimaryContainer : cs.onSurfaceVariant, fontWeight: FontWeight.w600)),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          IconButton(icon: const Icon(Icons.edit_outlined, size: 18), onPressed: () {}),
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

  void _showCategoryDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva Categoría'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  SizedBox(width: 100, child: TextField(decoration: const InputDecoration(labelText: 'Código'))),
                  const SizedBox(width: 12),
                  const Expanded(child: TextField(decoration: InputDecoration(labelText: 'Nombre'))),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Locación asignada'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('— Sin asignar —')),
                  ...MockData.locations.map((l) => DropdownMenuItem(value: l.code, child: Text('${l.code} - ${l.name}', overflow: TextOverflow.ellipsis))),
                ],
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
