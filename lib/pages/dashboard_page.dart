import 'package:cofigril_app/models/dashboard_model.dart';
import 'package:cofigril_app/services/dashboard_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DashboardPage extends StatefulWidget {
  static String name = 'dashboard_page';
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _dashboardService = DashboardService();

  DashboardMetricsModel? _metrics;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final metrics = await _dashboardService.getDashboard();
      if (mounted) {
        setState(() {
          _metrics = metrics;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'No se pudo cargar la información del dashboard: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: _buildBody(context, cs, tt),
    );
  }

  Widget _buildBody(BuildContext context, ColorScheme cs, TextTheme tt) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: cs.error),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _loadDashboard,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final metrics = _metrics ??
        DashboardMetricsModel(
          totalCustomers: 0,
          totalProducts: 0,
          totalSalesAmount: 0,
          totalPurchasesAmount: 0,
          lastWeekSales: [],
          stockProducts: [],
        );

    final fmt = NumberFormat('#,##0.00', 'es_BO');

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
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
                        'Resumen',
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
                IconButton(
                  tooltip: 'Actualizar',
                  onPressed: _loadDashboard,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── KPI Cards ─────────────────────────────────────────────
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth > 1100
                    ? 4
                    : constraints.maxWidth > 650
                        ? 2
                        : 1;
                return _KpiGrid(
                  cols: cols,
                  cards: [
                    _KpiCardData(
                      icon: Icons.receipt_long_rounded,
                      label: 'Ventas acumuladas',
                      value: 'Bs ${fmt.format(metrics.totalSalesAmount)}',
                      color: cs.primaryContainer,
                      iconColor: cs.primary,
                    ),
                    _KpiCardData(
                      icon: Icons.shopping_bag_rounded,
                      label: 'Compras acumuladas',
                      value: 'Bs ${fmt.format(metrics.totalPurchasesAmount)}',
                      color: cs.secondaryContainer,
                      iconColor: cs.secondary,
                    ),
                    _KpiCardData(
                      icon: Icons.people_rounded,
                      label: 'Total Clientes',
                      value: '${metrics.totalCustomers}',
                      color: cs.tertiaryContainer,
                      iconColor: cs.tertiary,
                    ),
                    _KpiCardData(
                      icon: Icons.inventory_2_rounded,
                      label: 'Total Productos',
                      value: '${metrics.totalProducts}',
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
                      Expanded(
                        flex: 3,
                        child: _RecentSalesCard(sales: metrics.lastWeekSales),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: _StockAlertCard(products: metrics.stockProducts),
                      ),
                    ],
                  );
                }
                return Column(
                  children: [
                    _RecentSalesCard(sales: metrics.lastWeekSales),
                    const SizedBox(height: 16),
                    _StockAlertCard(products: metrics.stockProducts),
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
  final Color color;
  final Color iconColor;
  const _KpiCardData({
    required this.icon,
    required this.label,
    required this.value,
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
          ],
        ),
      ),
    );
  }
}

// ── Ventas recientes ──────────────────────────────────────────────────────────

class _RecentSalesCard extends StatelessWidget {
  final List<LastWeekSalesModel> sales;
  const _RecentSalesCard({required this.sales});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final fmt = NumberFormat('#,##0.00', 'es_BO');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ventas recientes',
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            if (sales.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Sin ventas registradas en la última semana.',
                    style: tt.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              ...sales.map(
                (sale) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: !sale.isPending
                              ? Colors.green.withValues(alpha: 0.1)
                              : cs.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          !sale.isPending
                              ? Icons.check_circle_outline
                              : Icons.receipt_outlined,
                          size: 18,
                          color: !sale.isPending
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
                            if (sale.product.isNotEmpty)
                              Text(
                                sale.product,
                                style: tt.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Bs ${fmt.format(sale.saleAmount)}',
                            style: tt.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          _StatusChip(isPending: sale.isPending),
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

// ── Stock por producto ───────────────────────────────────────────────────────

class _StockAlertCard extends StatelessWidget {
  final List<StockProductModel> products;
  const _StockAlertCard({required this.products});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final fmt = NumberFormat('#,##0.0', 'es_BO');

    final maxVal = products.fold(
      0.0,
      (max, p) => p.stock > max ? p.stock : max,
    );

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
            if (products.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Sin productos en stock.',
                    style: tt.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              ...products.map((p) {
                final ratio = maxVal > 0 ? (p.stock / maxVal).clamp(0.0, 1.0) : 0.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.product,
                              style: tt.bodySmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${fmt.format(p.stock)} ${p.unitMeasure}',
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

// ── Chip de Estado ────────────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  final bool isPending;
  const _StatusChip({required this.isPending});

  @override
  Widget build(BuildContext context) {
    final status = isPending ? 'PENDIENTE' : 'COBRADA';
    final Color bg = isPending
        ? Colors.orange.withValues(alpha: 0.1)
        : Colors.green.withValues(alpha: 0.1);
    final Color fg = isPending ? Colors.orange.shade700 : Colors.green.shade700;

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
