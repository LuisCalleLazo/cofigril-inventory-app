import 'package:flutter/material.dart';
import 'package:cofigril_app/data/mock_data.dart';
import 'package:intl/intl.dart';

class SalesPage extends StatefulWidget {
  static String name = 'sales_page';
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  String _search = '';
  MockSale? _selected;

  List<MockSale> get _filtered => MockData.sales
      .where((s) => s.documentType == 'TM' && (
          s.customerName.toLowerCase().contains(_search.toLowerCase()) ||
          s.invoiceNumber.toLowerCase().contains(_search.toLowerCase())))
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
                      Text('Ventas (Facturación)', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text('Registro y emisión de facturas', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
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
                  onPressed: () => _showNewSaleDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nueva Venta'),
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 320,
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Buscar por factura o cliente...',
              prefixIcon: Icon(Icons.search, size: 20),
              isDense: true,
            ),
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
                          _Th('N° Factura', flex: 2),
                          _Th('Cliente', flex: 4),
                          _Th('Fecha', flex: 2),
                          _Th('Importe (Bs)', flex: 2, center: true),
                          _Th('Estado', flex: 2),
                          _Th('Acciones', flex: 1, center: true),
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
                                  Expanded(flex: 2, child: Text(s.invoiceNumber, style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: cs.primary))),
                                  Expanded(flex: 4, child: Text(s.customerName, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                  Expanded(flex: 2, child: Text(s.date, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
                                  Expanded(flex: 2, child: Text(fmt.format(s.total), textAlign: TextAlign.center, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
                                  Expanded(flex: 2, child: _StatusBadge(s.status)),
                                  Expanded(flex: 1, child: Icon(Icons.chevron_right, color: cs.onSurfaceVariant)),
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
    final fmtQty = NumberFormat('#,##0.0', 'es_BO');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () => setState(() => _selected = null),
          icon: const Icon(Icons.arrow_back, size: 18),
          label: const Text('Volver a ventas'),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.receipt_long_outlined, color: cs.onPrimaryContainer, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Factura ${s.invoiceNumber}', style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                      Text('${s.customerName}  ·  ${s.date}', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _StatusBadge(s.status),
                          const SizedBox(width: 8),
                          Text('Doc: ${MockData.documentTypes[s.documentType]}', style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Total Factura', style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                    Text('Bs ${fmt.format(s.total)}', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: cs.primary)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Detalle de productos', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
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
                          _Th('Producto', flex: 4),
                          _Th('Lote / Partida', flex: 2),
                          _Th('Cantidad', flex: 2, center: true),
                          _Th('Precio Unit. (Bs)', flex: 2, center: true),
                          _Th('Subtotal (Bs)', flex: 2, center: true),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    ...s.lines.map((line) {
                      final subtotal = (line['quantity'] as double) * (line['unitPrice'] as double);
                      return Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(line['productName'], style: tt.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
                                      Text(line['productCode'], style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                                    ],
                                  ),
                                ),
                                Expanded(flex: 2, child: Text(line['lotId'] ?? '---', style: tt.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.primary))),
                                Expanded(flex: 2, child: Text(fmtQty.format(line['quantity']), textAlign: TextAlign.center, style: tt.bodySmall)),
                                Expanded(flex: 2, child: Text(fmt.format(line['unitPrice']), textAlign: TextAlign.center, style: tt.bodySmall)),
                                Expanded(flex: 2, child: Text(fmt.format(subtotal), textAlign: TextAlign.center, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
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
    );
  }

  void _showNewSaleDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva Factura (TM)'),
        content: SizedBox(
          width: 600,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Cliente'),
                      items: MockData.customers.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (_) {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: TextField(
                      decoration: const InputDecoration(labelText: 'Fecha'),
                      controller: TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now())),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              const Text('Agregar línea', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      isDense: true,
                      decoration: const InputDecoration(labelText: 'Producto (Lote disponible)'),
                      items: MockData.lots.where((l) => l.quantity > 0).map((l) => 
                        DropdownMenuItem(value: l.id, child: Text('${MockData.getProductName(l.productCode)} (L:${l.id}) - Disp: ${l.quantity}', overflow: TextOverflow.ellipsis))
                      ).toList(),
                      onChanged: (_) {},
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(flex: 1, child: TextField(decoration: const InputDecoration(labelText: 'Cant.'))),
                  const SizedBox(width: 8),
                  Expanded(flex: 1, child: TextField(decoration: const InputDecoration(labelText: 'Precio'))),
                  const SizedBox(width: 8),
                  IconButton(onPressed: () {}, icon: const Icon(Icons.add_circle), color: Theme.of(ctx).colorScheme.primary),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: 150,
                decoration: BoxDecoration(border: Border.all(color: Theme.of(ctx).colorScheme.outlineVariant), borderRadius: BorderRadius.circular(8)),
                child: const Center(child: Text('Líneas agregadas aparecerán aquí')),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Emitir Factura')),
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
      case 'COBRADA': bg = Colors.green.withValues(alpha: 0.1); fg = Colors.green.shade700; break;
      case 'PENDIENTE': bg = Colors.orange.withValues(alpha: 0.1); fg = Colors.orange.shade700; break;
      case 'EN PROCESO': bg = Colors.blue.withValues(alpha: 0.1); fg = Colors.blue.shade700; break;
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
