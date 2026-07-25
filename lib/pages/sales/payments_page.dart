import 'package:flutter/material.dart';
import 'package:cofigril_app/data/mock_data.dart';
import 'package:intl/intl.dart';

class PaymentsPage extends StatefulWidget {
  static String name = 'payments_page';
  const PaymentsPage({super.key});

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  String _search = '';
  String? _filterType;

  List<MockPayment> get _filtered => MockData.payments
      .where((p) =>
          (p.customerName.toLowerCase().contains(_search.toLowerCase()) ||
          p.reference.toLowerCase().contains(_search.toLowerCase())) &&
          (_filterType == null || p.documentType == _filterType))
      .toList();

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
                      Text('Cobranzas y Pagos', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text('Registro de pagos de clientes', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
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
                  onPressed: () => _showNewPaymentDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Registrar Cobro'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 320,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Buscar por referencia o cliente...',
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
                    decoration: const InputDecoration(labelText: 'Tipo de documento'),
                    value: _filterType,
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Todos')),
                      DropdownMenuItem(value: 'PA', child: Text('Pago Anticipado (PA)')),
                      DropdownMenuItem(value: 'DP', child: Text('Depósito (DP)')),
                    ],
                    onChanged: (v) => setState(() => _filterType = v),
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
                              _Th('Tipo', flex: 1),
                              _Th('Referencia', flex: 2),
                              _Th('Cliente', flex: 4),
                              _Th('Fecha', flex: 2),
                              _Th('Importe (Bs)', flex: 2, center: true),
                              _Th('Acciones', flex: 1, center: true),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        ..._filtered.asMap().entries.map((entry) {
                          final i = entry.key;
                          final p = entry.value;
                          return Column(
                            children: [
                              Container(
                                color: i.isOdd ? cs.surfaceContainerLowest : cs.surface,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(flex: 1, child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      decoration: BoxDecoration(color: cs.tertiaryContainer, borderRadius: BorderRadius.circular(6)),
                                      child: Text(p.documentType, style: tt.labelSmall?.copyWith(color: cs.onTertiaryContainer, fontWeight: FontWeight.w700)),
                                    )),
                                    Expanded(flex: 2, child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      child: Text(p.reference, style: tt.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                                    )),
                                    Expanded(flex: 4, child: Text(p.customerName, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                    Expanded(flex: 2, child: Text(p.date, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
                                    Expanded(flex: 2, child: Text(fmt.format(p.amount), textAlign: TextAlign.center, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: Colors.green.shade700))),
                                    Expanded(flex: 1, child: Center(child: IconButton(icon: const Icon(Icons.print_outlined, size: 18), onPressed: () {}))),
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

  void _showNewPaymentDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Registrar Cobro'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Cliente'),
                items: MockData.customers.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (_) {},
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Tipo Doc.'),
                      items: const [
                        DropdownMenuItem(value: 'PA', child: Text('PA - Pago Anticipado')),
                        DropdownMenuItem(value: 'DP', child: Text('DP - Depósito')),
                      ],
                      onChanged: (_) {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: TextField(decoration: InputDecoration(labelText: 'Importe (Bs)'))),
                ],
              ),
              const SizedBox(height: 12),
              const TextField(decoration: InputDecoration(labelText: 'Referencia / N° Recibo')),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(labelText: 'Fecha'),
                controller: TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now())),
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