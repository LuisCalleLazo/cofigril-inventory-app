import 'package:flutter/material.dart';
import 'package:cofigril_app/data/mock_data.dart';
import 'package:intl/intl.dart';

class CustomersPage extends StatefulWidget {
  static String name = 'customers_page';
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  String _search = '';
  MockCustomer? _selected;

  List<MockCustomer> get _filtered => MockData.customers
      .where(
        (c) =>
            c.name.toLowerCase().contains(_search.toLowerCase()) ||
            c.documentNumber.contains(_search) ||
            c.code.contains(_search),
      )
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
                      Text(
                        'Clientes',
                        style: tt.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${MockData.customers.length} clientes registrados',
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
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
                  onPressed: () => _showCustomerDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nuevo Cliente'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Expanded(
              child: _selected == null
                  ? _buildList(cs, tt)
                  : _buildDetail(cs, tt),
            ),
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
                decoration: const InputDecoration(
                  hintText: 'Buscar cliente...',
                  prefixIcon: Icon(Icons.search, size: 20),
                  isDense: true,
                ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          _Th('Código', flex: 1),
                          _Th('Nombre / Razón social', flex: 4),
                          _Th('Doc. Identidad', flex: 2),
                          _Th('Ciudad', flex: 2),
                          _Th('Teléfono', flex: 2),
                          _Th('Saldo (Bs)', flex: 2, center: true),
                          _Th('Acciones', flex: 2, center: true),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    ..._filtered.asMap().entries.map((entry) {
                      final i = entry.key;
                      final c = entry.value;
                      return Column(
                        children: [
                          InkWell(
                            onTap: () => setState(() => _selected = c),
                            child: Container(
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
                                    flex: 1,
                                    child: Text(
                                      c.code,
                                      style: tt.labelMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: cs.primary,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 4,
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 14,
                                          backgroundColor: cs.primaryContainer,
                                          child: Text(
                                            c.name.substring(0, 1),
                                            style: TextStyle(
                                              color: cs.onPrimaryContainer,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            c.name,
                                            style: tt.bodyMedium?.copyWith(
                                              fontWeight: FontWeight.w500,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      '${c.documentType}: ${c.documentNumber}',
                                      style: tt.bodySmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(c.city, style: tt.bodySmall),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      c.phone,
                                      style: tt.bodySmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Bs ${fmt.format(c.balance)}',
                                      textAlign: TextAlign.center,
                                      style: tt.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: c.balance > 0
                                            ? Colors.orange.shade700
                                            : Colors.green.shade700,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.visibility_outlined,
                                            size: 18,
                                          ),
                                          onPressed: () =>
                                              setState(() => _selected = c),
                                          tooltip: 'Ver cuenta',
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 18,
                                          ),
                                          onPressed: () {},
                                          tooltip: 'Editar',
                                        ),
                                      ],
                                    ),
                                  ),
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
    final c = _selected!;
    final fmt = NumberFormat('#,##0.00', 'es_BO');
    final customerSales = MockData.sales
        .where((s) => s.customerId == c.id)
        .toList();
    final customerPayments = MockData.payments
        .where((p) => p.customerName == c.name)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Botón volver
        TextButton.icon(
          onPressed: () => setState(() => _selected = null),
          icon: const Icon(Icons.arrow_back, size: 18),
          label: const Text('Volver a clientes'),
        ),
        const SizedBox(height: 12),
        // Cabecera cliente
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: cs.primaryContainer,
                  child: Text(
                    c.name.substring(0, 1),
                    style: TextStyle(
                      color: cs.onPrimaryContainer,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name,
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${c.documentType}: ${c.documentNumber}  ·  ${c.city}  ·  ${c.phone}',
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        c.email,
                        style: tt.bodySmall?.copyWith(color: cs.primary),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Saldo pendiente',
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'Bs ${fmt.format(c.balance)}',
                      style: tt.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.balance > 0
                            ? Colors.orange.shade700
                            : Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: const [
                    Tab(text: 'Cuenta corriente (Ventas)'),
                    Tab(text: 'Pagos / Cobranzas'),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: TabBarView(
                    children: [
                      // Tab 1: Ventas
                      Card(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SingleChildScrollView(
                            child: customerSales.isEmpty
                                ? const Padding(
                                    padding: EdgeInsets.all(32),
                                    child: Center(
                                      child: Text('Sin ventas registradas'),
                                    ),
                                  )
                                : Column(
                                    children: [
                                      Container(
                                        color: cs.surfaceContainerLow,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          children: [
                                            _Th('N° Factura', flex: 3),
                                            _Th('Fecha', flex: 2),
                                            _Th('Doc.', flex: 2),
                                            _Th(
                                              'Total (Bs)',
                                              flex: 2,
                                              center: true,
                                            ),
                                            _Th('Estado', flex: 2),
                                          ],
                                        ),
                                      ),
                                      const Divider(height: 1),
                                      ...customerSales.asMap().entries.map((e) {
                                        final sale = e.value;
                                        return Column(
                                          children: [
                                            Container(
                                              color: e.key.isOdd
                                                  ? cs.surfaceContainerLowest
                                                  : cs.surface,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 12,
                                                  ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    flex: 3,
                                                    child: Text(
                                                      sale.invoiceNumber,
                                                      style: tt.labelMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex: 2,
                                                    child: Text(
                                                      sale.date,
                                                      style: tt.bodySmall
                                                          ?.copyWith(
                                                            color: cs
                                                                .onSurfaceVariant,
                                                          ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex: 2,
                                                    child: Text(
                                                      sale.documentType,
                                                      style: tt.labelSmall,
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex: 2,
                                                    child: Text(
                                                      fmt.format(sale.total),
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: tt.bodyMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex: 2,
                                                    child: _StatusBadge(
                                                      sale.status,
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
                      // Tab 2: Pagos
                      Card(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SingleChildScrollView(
                            child: customerPayments.isEmpty
                                ? const Padding(
                                    padding: EdgeInsets.all(32),
                                    child: Center(
                                      child: Text('Sin pagos registrados'),
                                    ),
                                  )
                                : Column(
                                    children: [
                                      Container(
                                        color: cs.surfaceContainerLow,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          children: [
                                            _Th('Tipo', flex: 2),
                                            _Th('Referencia', flex: 3),
                                            _Th('Fecha', flex: 2),
                                            _Th(
                                              'Importe (Bs)',
                                              flex: 2,
                                              center: true,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Divider(height: 1),
                                      ...customerPayments.asMap().entries.map((
                                        e,
                                      ) {
                                        final pay = e.value;
                                        return Column(
                                          children: [
                                            Container(
                                              color: e.key.isOdd
                                                  ? cs.surfaceContainerLowest
                                                  : cs.surface,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 12,
                                                  ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    flex: 2,
                                                    child: Chip(
                                                      label: Text(
                                                        pay.documentType,
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                        ),
                                                      ),
                                                      padding: EdgeInsets.zero,
                                                      materialTapTargetSize:
                                                          MaterialTapTargetSize
                                                              .shrinkWrap,
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex: 3,
                                                    child: Text(
                                                      pay.reference,
                                                      style: tt.bodySmall,
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex: 2,
                                                    child: Text(
                                                      pay.date,
                                                      style: tt.bodySmall
                                                          ?.copyWith(
                                                            color: cs
                                                                .onSurfaceVariant,
                                                          ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex: 2,
                                                    child: Text(
                                                      fmt.format(pay.amount),
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: tt.bodyMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: Colors
                                                                .green
                                                                .shade700,
                                                          ),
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
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showCustomerDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Cliente'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TextField(
                decoration: InputDecoration(labelText: 'Razón social / Nombre'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Tipo doc.'),
                      items: const [
                        DropdownMenuItem(value: 'NIT', child: Text('NIT')),
                        DropdownMenuItem(value: 'CI', child: Text('CI')),
                      ],
                      onChanged: (_) {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: TextField(
                      decoration: InputDecoration(labelText: 'N° Documento'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: const [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(labelText: 'Ciudad'),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(labelText: 'Teléfono'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const TextField(decoration: InputDecoration(labelText: 'Email')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Guardar'),
          ),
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
      case 'COBRADA':
        bg = Colors.green.withValues(alpha: 0.1);
        fg = Colors.green.shade700;
        break;
      case 'PENDIENTE':
        bg = Colors.orange.withValues(alpha: 0.1);
        fg = Colors.orange.shade700;
        break;
      default:
        bg = Theme.of(context).colorScheme.surfaceContainerHighest;
        fg = Theme.of(context).colorScheme.onSurfaceVariant;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status,
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w600),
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
