import 'package:flutter/material.dart';
import 'package:cofigril_app/data/mock_data.dart';
import 'package:intl/intl.dart';

class SuppliersPage extends StatefulWidget {
  static String name = 'suppliers_page';
  const SuppliersPage({super.key});

  @override
  State<SuppliersPage> createState() => _SuppliersPageState();
}

class _SuppliersPageState extends State<SuppliersPage> {
  String _search = '';
  MockSupplier? _selected;

  List<MockSupplier> get _filtered => MockData.suppliers
      .where((s) =>
          s.name.toLowerCase().contains(_search.toLowerCase()) ||
          s.documentNumber.contains(_search) ||
          s.code.contains(_search))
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
                      Text('Proveedores', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text('${MockData.suppliers.length} proveedores registrados', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.file_download_outlined, size: 18), label: const Text('Reporte')),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => _showSupplierDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nuevo Proveedor'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(child: _selected == null ? _buildList(cs, tt) : _buildDetail(cs, tt)),
          ],
        ),
      ),
    );
  }

  Widget _buildList(ColorScheme cs, TextTheme tt) {
    final fmt = NumberFormat('#,##0.00', 'es_BO');
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 300,
              child: TextField(
                decoration: const InputDecoration(hintText: 'Buscar proveedor...', prefixIcon: Icon(Icons.search, size: 20), isDense: true),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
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
                          _Th('Código', flex: 1),
                          _Th('Nombre / Razón social', flex: 4),
                          _Th('NIT / RUC', flex: 2),
                          _Th('Ciudad', flex: 2),
                          _Th('Teléfono', flex: 2),
                          _Th('Por pagar (Bs)', flex: 2, center: true),
                          _Th('Acciones', flex: 2, center: true),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    ..._filtered.asMap().entries.map((entry) {
                      final i = entry.key;
                      final s = entry.value;
                      return Column(
                        children: [
                          InkWell(
                            onTap: () => setState(() => _selected = s),
                            child: Container(
                              color: i.isOdd ? cs.surfaceContainerLowest : cs.surface,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  Expanded(flex: 1, child: Text(s.code, style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: cs.primary))),
                                  Expanded(flex: 4, child: Row(
                                    children: [
                                      CircleAvatar(radius: 14, backgroundColor: cs.secondaryContainer, child: Icon(Icons.local_shipping_outlined, size: 14, color: cs.onSecondaryContainer)),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(s.name, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                    ],
                                  )),
                                  Expanded(flex: 2, child: Text(s.documentNumber, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
                                  Expanded(flex: 2, child: Text(s.city, style: tt.bodySmall)),
                                  Expanded(flex: 2, child: Text(s.phone, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Bs ${fmt.format(s.payable)}',
                                      textAlign: TextAlign.center,
                                      style: tt.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: s.payable > 0 ? Colors.orange.shade700 : Colors.green.shade700,
                                      ),
                                    ),
                                  ),
                                  Expanded(flex: 2, child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconButton(icon: const Icon(Icons.visibility_outlined, size: 18), onPressed: () => setState(() => _selected = s)),
                                      IconButton(icon: const Icon(Icons.edit_outlined, size: 18), onPressed: () {}),
                                    ],
                                  )),
                                ],
                              ),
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
    );
  }

  Widget _buildDetail(ColorScheme cs, TextTheme tt) {
    final s = _selected!;
    final fmt = NumberFormat('#,##0.00', 'es_BO');
    final supplierPurchases = MockData.purchases.where((p) => p.supplierId == s.id).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () => setState(() => _selected = null),
          icon: const Icon(Icons.arrow_back, size: 18),
          label: const Text('Volver a proveedores'),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: cs.secondaryContainer,
                  child: Icon(Icons.local_shipping_outlined, color: cs.onSecondaryContainer, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.name, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      Text('NIT: ${s.documentNumber}  ·  ${s.city}  ·  ${s.phone}', style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Cuentas por pagar', style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                    Text('Bs ${fmt.format(s.payable)}', style: tt.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: s.payable > 0 ? Colors.orange.shade700 : Colors.green.shade700,
                    )),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Compras / Cuentas por pagar', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Expanded(
          child: Card(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SingleChildScrollView(
                child: supplierPurchases.isEmpty
                    ? const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('Sin compras registradas')))
                    : Column(
                        children: [
                          Container(
                            color: cs.surfaceContainerLow,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(children: [_Th('N° Documento', flex: 3), _Th('Fecha', flex: 2), _Th('Tipo doc.', flex: 2), _Th('Total (Bs)', flex: 2, center: true), _Th('Estado', flex: 2)]),
                          ),
                          const Divider(height: 1),
                          ...supplierPurchases.asMap().entries.map((e) {
                            final purchase = e.value;
                            return Column(children: [
                              Container(
                                color: e.key.isOdd ? cs.surfaceContainerLowest : cs.surface,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(children: [
                                  Expanded(flex: 3, child: Text(purchase.docNumber, style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w600))),
                                  Expanded(flex: 2, child: Text(purchase.date, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
                                  Expanded(flex: 2, child: Text(purchase.documentType, style: tt.labelSmall)),
                                  Expanded(flex: 2, child: Text(fmt.format(purchase.total), textAlign: TextAlign.center, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
                                  Expanded(flex: 2, child: _StatusBadge(purchase.status)),
                                ]),
                              ),
                              const Divider(height: 1),
                            ]);
                          }),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showSupplierDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Proveedor'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              TextField(decoration: InputDecoration(labelText: 'Razón social / Nombre')),
              SizedBox(height: 12),
              TextField(decoration: InputDecoration(labelText: 'NIT / RUC')),
              SizedBox(height: 12),
              Row(children: [
                Expanded(child: TextField(decoration: InputDecoration(labelText: 'Ciudad'))),
                SizedBox(width: 12),
                Expanded(child: TextField(decoration: InputDecoration(labelText: 'Teléfono'))),
              ]),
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

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge(this.status);

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case 'PAGADA': bg = Colors.green.withValues(alpha: 0.1); fg = Colors.green.shade700; break;
      case 'PENDIENTE': bg = Colors.orange.withValues(alpha: 0.1); fg = Colors.orange.shade700; break;
      default: bg = Theme.of(context).colorScheme.surfaceContainerHighest; fg = Theme.of(context).colorScheme.onSurfaceVariant;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(status, style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w600)),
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
