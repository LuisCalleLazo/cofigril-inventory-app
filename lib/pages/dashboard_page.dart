import 'package:cofigril_app/data/mock_data.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DashboardPage extends StatelessWidget {
  static String name = 'dashboard_page';
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final fmt = NumberFormat('#,##0.00', 'es_BO');

    // Métricas calculadas de los datos mock
    final totalSales = MockData.sales.fold(0.0, (s, v) => s + v.total);
    final totalPurchases = MockData.purchases.fold(0.0, (s, v) => s + v.total);
    final activeCustomers = MockData.customers.length;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Encabezado ────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dashboard',
                        style: tt.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Resumen general del sistema',
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  avatar: Icon(
                    Icons.store_outlined,
                    size: 16,
                    color: cs.primary,
                  ),
                  label: Text('Sucursal La Paz (LPZ)', style: tt.labelMedium),
                  backgroundColor: cs.primaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── KPI Cards ─────────────────────────────────────────────
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth > 900
                    ? 4
                    : constraints.maxWidth > 600
                    ? 2
                    : 1;
                return _KpiGrid(
                  cols: cols,
                  cards: [
                    _KpiCardData(
                      icon: Icons.receipt_long_rounded,
                      label: 'Ventas del mes',
                      value: 'Bs ${fmt.format(totalSales)}',
                      sub: '${MockData.sales.length} facturas',
                      color: cs.primaryContainer,
                      iconColor: cs.primary,
                    ),
                    _KpiCardData(
                      icon: Icons.shopping_bag_rounded,
                      label: 'Compras del mes',
                      value: 'Bs ${fmt.format(totalPurchases)}',
                      sub: '${MockData.purchases.length} órdenes',
                      color: cs.secondaryContainer,
                      iconColor: cs.secondary,
                    ),
                    _KpiCardData(
                      icon: Icons.people_rounded,
                      label: 'Clientes activos',
                      value: '$activeCustomers',
                      sub: '${MockData.suppliers.length} proveedores',
                      color: cs.surfaceContainerHighest,
                      iconColor: cs.onSurfaceVariant,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // ── Fila de tablas ────────────────────────────────────────
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 900) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: _RecentSalesCard()),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: _StockAlertCard()),
                    ],
                  );
                }
                return Column(
                  children: [
                    _RecentSalesCard(),
                    const SizedBox(height: 16),
                    _StockAlertCard(),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── KPI Grid ──────────────────────────────────────────────────────────────────

class _KpiGrid extends StatelessWidget {
  final int cols;
  final List<_KpiCardData> cards;
  const _KpiGrid({required this.cols, required this.cards});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += cols) {
      final rowCards = cards.sublist(i, (i + cols).clamp(0, cards.length));
      rows.add(
        Row(
          children: rowCards
              .map(
                (c) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: rowCards.last == c ? 0 : 12,
                      bottom: 12,
                    ),
                    child: _KpiCard(data: c),
                  ),
                ),
              )
              .toList(),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _KpiCardData {
  final IconData icon;
  final String label;
  final String value;
  final String sub;
  final Color color;
  final Color iconColor;
  const _KpiCardData({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
    required this.iconColor,
  });
}

class _KpiCard extends StatelessWidget {
  final _KpiCardData data;
  const _KpiCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: data.color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(data.icon, color: data.iconColor, size: 22),
                ),
                const Spacer(),
                Icon(
                  Icons.trending_up_rounded,
                  size: 18,
                  color: Colors.green.shade600,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              data.value,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              data.label,
              style: tt.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              data.sub,
              style: tt.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Ventas recientes ──────────────────────────────────────────────────────────

class _RecentSalesCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final fmt = NumberFormat('#,##0.00', 'es_BO');
    final recent = MockData.sales.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Ventas recientes',
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                TextButton(onPressed: () {}, child: const Text('Ver todo')),
              ],
            ),
            const SizedBox(height: 12),
            ...recent.map(
              (sale) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: sale.status == 'COBRADA'
                            ? Colors.green.withValues(alpha: 0.1)
                            : cs.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        sale.status == 'COBRADA'
                            ? Icons.check_circle_outline
                            : Icons.receipt_outlined,
                        size: 18,
                        color: sale.status == 'COBRADA'
                            ? Colors.green.shade600
                            : cs.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sale.customerName,
                            style: tt.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${sale.invoiceNumber} · ${sale.date}',
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Bs ${fmt.format(sale.total)}',
                          style: tt.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        _StatusChip(status: sale.status),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stock por categoría ───────────────────────────────────────────────────────

class _StockAlertCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final fmt = NumberFormat('#,##0.0', 'es_BO');

    // Top productos por stock
    final stockMap = <String, double>{};
    for (final lot in MockData.lots) {
      stockMap[lot.productCode] =
          (stockMap[lot.productCode] ?? 0) + lot.quantity;
    }
    final topProducts = stockMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top5 = topProducts.take(5).toList();
    final maxVal = top5.isNotEmpty ? top5.first.value : 1.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stock por producto',
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            ...top5.map((e) {
              final pName = MockData.getProductName(e.key);
              final ratio = e.value / maxVal;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            pName,
                            style: tt.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${fmt.format(e.value)} kg',
                          style: tt.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 6,
                        backgroundColor: cs.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation(cs.primary),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ── Accesos rápidos ───────────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
