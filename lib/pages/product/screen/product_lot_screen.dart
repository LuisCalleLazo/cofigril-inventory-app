import 'package:cofigril_app/models/inventory/product_lot_package_model.dart';
import 'package:cofigril_app/pages/product/dialogs/update_lot_dialog.dart';
import 'package:cofigril_app/pages/product/dialogs/update_package_dialog.dart';
import 'package:cofigril_app/services/inventory/product_lot_service.dart';
import 'package:flutter/material.dart';

class ProductLotScreen extends StatefulWidget {
  final int productId;
  final String productName;
  final double stock;

  const ProductLotScreen({
    super.key,
    required this.productId,
    required this.productName,
    required this.stock,
  });

  @override
  State<ProductLotScreen> createState() => _ProductLotScreenState();
}

class _ProductLotScreenState extends State<ProductLotScreen> {
  final ProductLotService _lotService = ProductLotService();

  bool _isLoading = true;
  String? _error;
  List<ProductLotPackageModel> _lots = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await _lotService.getProductLotPackages(widget.productId);
      if (mounted) setState(() => _lots = data);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ──────────────────────────────────────────────────────────────
  // Helpers de formato
  // ──────────────────────────────────────────────────────────────

  String _fmt(double v) {
    if (v == v.truncateToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(2);
  }

  // ──────────────────────────────────────────────────────────────
  // Build
  // ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.productName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Stock total: ${_fmt(widget.stock)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar',
            onPressed: _loadData,
          ),
        ],
      ),
      body: _buildBody(theme, colorScheme),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: colorScheme.error),
            const SizedBox(height: 12),
            Text(
              'Error al cargar los lotes',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              _error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_lots.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 52,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 12),
            Text(
              'Sin lotes registrados',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // ── Tarjeta de resumen ───────────────────────────────
          _SummaryCard(lots: _lots, stock: widget.stock, fmt: _fmt),
          const SizedBox(height: 16),

          // ── Acordeón de lotes ────────────────────────────────
          ..._lots.map(
            (lot) => _LotAccordion(
              lot: lot,
              fmt: _fmt,
              onEditLot: () async {
                final updated = await showDialog<bool>(
                  context: context,
                  builder: (_) =>
                      UpdateLotDialog(id: lot.id, lotNumber: lot.lotNumber),
                );
                if (updated == true) _loadData();
              },
              onEditPackage: (pkg) async {
                final updated = await showDialog<bool>(
                  context: context,
                  builder: (_) => UpdatePackageDialog(
                    id: pkg.id,
                    packageNumber: pkg.packageNumber,
                  ),
                );
                if (updated == true) _loadData();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  Tarjeta de resumen superior
// ═══════════════════════════════════════════════════════════════

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.lots,
    required this.stock,
    required this.fmt,
  });

  final List<ProductLotPackageModel> lots;
  final double stock;
  final String Function(double) fmt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalPackages = lots.fold<int>(0, (s, l) => s + l.totalPackages);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.2)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          _SummaryItem(
            icon: Icons.layers_outlined,
            label: 'Total Lotes',
            value: lots.length.toString(),
          ),
          _Divider(),
          _SummaryItem(
            icon: Icons.inventory_2_outlined,
            label: 'Bultos / Partidas',
            value: totalPackages.toString(),
          ),
          _Divider(),
          _SummaryItem(
            icon: Icons.scale_outlined,
            label: 'Stock total',
            value: fmt(stock),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: VerticalDivider(
        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.25),
        thickness: 1,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  Acordeón de cada lote
// ═══════════════════════════════════════════════════════════════

class _LotAccordion extends StatelessWidget {
  const _LotAccordion({
    required this.lot,
    required this.fmt,
    required this.onEditLot,
    required this.onEditPackage,
  });

  final ProductLotPackageModel lot;
  final String Function(double) fmt;
  final VoidCallback onEditLot;
  final void Function(ProductPackageLotModel) onEditPackage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Theme(
          // Quita el inkwell ripple extra del ExpansionTile
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            childrenPadding: EdgeInsets.zero,
            collapsedBackgroundColor: colorScheme.surfaceContainerLow,
            backgroundColor: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            collapsedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Índice del lote
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    lot.number.toString(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Ícono del lote
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            title: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lote ${lot.lotNumber}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${lot.totalPackages} bultos/partidas · ${lot.unitMeasure} · Stock: ${fmt(lot.stockQuantity)} / ${fmt(lot.quantity)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                // Botón editar lote
                _EditIconButton(tooltip: 'Editar lote', onPressed: onEditLot),
              ],
            ),
            children: [
              Divider(
                height: 1,
                color: colorScheme.outline.withValues(alpha: 0.15),
                indent: 16,
                endIndent: 16,
              ),
              // Cabecera de tabla de paquetes
              if (lot.packages.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: Row(
                    children: [
                      // Columna # (número de bulto)
                      SizedBox(
                        width: 30,
                        child: Text(
                          '#',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Ícono placeholder
                      const SizedBox(width: 36),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Bulto / Partida',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Cantidad',
                          textAlign: TextAlign.right,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Stock',
                          textAlign: TextAlign.right,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 36),
                    ],
                  ),
                ),
              if (lot.packages.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Sin bultos registrados para este lote',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              // Filas de paquetes
              ...lot.packages.asMap().entries.map((entry) {
                final isLast = entry.key == lot.packages.length - 1;
                final pkg = entry.value;
                return _PackageRow(
                  pkg: pkg,
                  fmt: fmt,
                  isLast: isLast,
                  onEdit: () => onEditPackage(pkg),
                );
              }),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  Fila de bulto/partida dentro del acordeón
// ═══════════════════════════════════════════════════════════════

class _PackageRow extends StatelessWidget {
  const _PackageRow({
    required this.pkg,
    required this.fmt,
    required this.isLast,
    required this.onEdit,
  });

  final ProductPackageLotModel pkg;
  final String Function(double) fmt;
  final bool isLast;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              // Índice del package
              SizedBox(
                width: 30,
                child: Container(
                  height: 22,
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    pkg.number.toString(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.layers_outlined,
                  size: 14,
                  color: colorScheme.secondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Text(
                  pkg.packageNumber,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  fmt(pkg.quantity),
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              Expanded(
                child: Text(
                  fmt(pkg.stockQuantity),
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _EditIconButton(tooltip: 'Editar bulto', onPressed: onEdit),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            color: colorScheme.outline.withValues(alpha: 0.1),
            indent: 52,
            endIndent: 16,
          ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  Botón de edición compacto
// ═══════════════════════════════════════════════════════════════

class _EditIconButton extends StatelessWidget {
  const _EditIconButton({required this.tooltip, required this.onPressed});
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            Icons.edit_outlined,
            size: 16,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
