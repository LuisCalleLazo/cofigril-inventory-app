import 'package:cofigril_app/models/inventory/product_lot_model.dart';
import 'package:cofigril_app/pages/inventory/dialog/create_product_lot_dialog.dart';
import 'package:cofigril_app/pages/inventory/dialog/create_product_package_dialog.dart';
import 'package:cofigril_app/pages/inventory/screens/generate_mov_widgets.dart';
import 'package:cofigril_app/models/mov_item_model.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tabla de ítems del movimiento.
/// Gestiona su propio estado local para los diálogos de creación de
/// lotes/bultos pero delega en callbacks al padre para mutaciones en [items].
class MovItemsTable extends StatelessWidget {
  final List<MovItem> items;
  final List<CofiDropdownItem> products;
  final List<CofiDropdownItem> unitMeasures;
  final bool isInitLoading;
  final bool isIncome;
  final bool isEgress;
  final bool showCostField;
  final bool includePrices;
  final int? warehouseId;

  // Callbacks de mutación de ítems
  final VoidCallback onAddItem;
  final ValueChanged<bool> onIncludePricesChanged;
  final void Function(int idx) onRemoveItem;
  final void Function(int idx, int? value) onProductChanged;
  final void Function(int idx, int? value, String label) onLotChanged;
  final void Function(int idx, int? value) onPackageChanged;
  final void Function(int idx, int? value) onUnitMeasureChanged;
  final void Function(int idx) onLoadLots;
  final void Function(int idx) onLoadPackages;
  final void Function(int idx, MovItem item, CofiDropdownItem newLot) onLotCreated;
  final void Function(int idx, MovItem item, CofiDropdownItem newPackage) onPackageCreated;
  final VoidCallback onItemChanged;

  const MovItemsTable({
    super.key,
    required this.items,
    required this.products,
    required this.unitMeasures,
    required this.isInitLoading,
    required this.isIncome,
    required this.isEgress,
    required this.showCostField,
    required this.includePrices,
    required this.warehouseId,
    required this.onAddItem,
    required this.onIncludePricesChanged,
    required this.onRemoveItem,
    required this.onProductChanged,
    required this.onLotChanged,
    required this.onPackageChanged,
    required this.onUnitMeasureChanged,
    required this.onLoadLots,
    required this.onLoadPackages,
    required this.onLotCreated,
    required this.onPackageCreated,
    required this.onItemChanged,
  });

  bool get _showCostColumn => !(!isIncome && !isEgress);

  double get _grandTotal =>
      items.fold(0, (sum, item) => sum + item.total);

  // ── Botón de crear lote ─────────────────────────────────────────────────
  Future<void> _openCreateLotDialog(
    BuildContext context,
    int idx,
    MovItem item,
  ) async {
    if (item.productId == null || item.unitMeasureId == null || warehouseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona producto, unidad de medida y almacén primero.'),
        ),
      );
      return;
    }

    final result = await showDialog<ProductLotModel>(
      context: context,
      builder: (_) => CreateProductLotDialog(
        productId: item.productId!,
        unitMeasureId: item.unitMeasureId!,
        warehouseLocationId: warehouseId!,
      ),
    );

    if (result != null) {
      final newDropdownItem = CofiDropdownItem(
        id: result.id,
        label: result.lotNumber,
      );
      onLotCreated(idx, item, newDropdownItem);
    }
  }

  // ── Botón de crear paquete ──────────────────────────────────────────────
  Future<void> _openCreatePackageDialog(
    BuildContext context,
    int idx,
    MovItem item,
  ) async {
    if (item.lotId == null || item.lotNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un lote primero.')),
      );
      return;
    }

    final result = await showDialog<ProductPackageModel>(
      context: context,
      builder: (_) => CreateProductPackageDialog(
        productLotId: item.lotId!,
        lotNumber: item.lotNumber!,
      ),
    );

    if (result != null) {
      final newDropdownItem = CofiDropdownItem(
        id: result.id,
        label: result.packageNumber,
      );
      onPackageCreated(idx, item, newDropdownItem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SectionCard(
      title: 'Ítems del movimiento',
      icon: Icons.list_alt_outlined,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isIncome) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: includePrices,
                  onChanged: (v) => onIncludePricesChanged(v ?? false),
                ),
                Text(
                  'Incluir precios',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
          ],
          TextButton.icon(
            onPressed: onAddItem,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Agregar ítem'),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildHeader(cs, theme),
          const Divider(height: 1),
          ...List.generate(items.length, (i) {
            return Column(
              children: [
                _buildItemRow(context, i, cs, theme),
                if (i < items.length - 1)
                  Divider(height: 1, color: cs.outlineVariant),
              ],
            );
          }),
          if (_showCostColumn && showCostField) _buildTotalFooter(cs, theme),
        ],
      ),
    );
  }

  // ── Encabezado de columnas ──────────────────────────────────────────────
  Widget _buildHeader(ColorScheme cs, ThemeData theme) {
    final style = theme.textTheme.labelSmall?.copyWith(
      color: cs.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    return Container(
      color: cs.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text('Producto', style: style)),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: Text('Lote', style: style)),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: Text('Bulto / Partida', style: style)),
          const SizedBox(width: 8),
          Expanded(flex: 1, child: Text('U.M.', style: style)),
          const SizedBox(width: 8),
          Expanded(flex: 1, child: Text('Cantidad', style: style)),
          if (_showCostColumn && showCostField) ...[
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: Text(isIncome ? 'Costo' : 'Precio', style: style),
            ),
            const SizedBox(width: 8),
            Expanded(flex: 1, child: Text('Total', style: style)),
          ],
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  // ── Helpers: dropdowns de lote y bulto ────────────────────────────────
  Widget _buildLotDropdown(int idx, MovItem item) {
    return CofiDropdownInput(
      isLoading: item.lotsLoading,
      items: item.lots,
      label: 'Lote',
      enabled: item.productId != null,
      initialValue: item.lotId,
      onChanged: (v) {
        final selected = item.lots.firstWhere(
          (l) => l.id == v,
          orElse: () => CofiDropdownItem(id: v ?? 0, label: ''),
        );
        onLotChanged(idx, v, selected.label);
      },
    );
  }

  Widget _buildPackageDropdown(int idx, MovItem item) {
    return CofiDropdownInput(
      isLoading: item.packagesLoading,
      items: item.packages,
      label: 'Bulto / Partida',
      enabled: item.lotId != null,
      initialValue: item.packageId,
      onChanged: (v) => onPackageChanged(idx, v),
    );
  }

  // ── Fila de un ítem ────────────────────────────────────────────────────
  Widget _buildItemRow(
    BuildContext context,
    int idx,
    ColorScheme cs,
    ThemeData theme,
  ) {
    final item = items[idx];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Producto
          Expanded(
            flex: 3,
            child: CofiDropdownInput(
              isLoading: isInitLoading,
              items: products,
              label: 'Producto',
              onChanged: (v) => onProductChanged(idx, v),
            ),
          ),
          const SizedBox(width: 8),
          // Lote (+ crear solo en ingresos)
          Expanded(
            flex: 2,
            child: isIncome
                ? DropdownWithAction(
                    tooltip: 'Crear lote',
                    onAction: () => _openCreateLotDialog(context, idx, item),
                    enabled: item.productId != null,
                    child: _buildLotDropdown(idx, item),
                  )
                : _buildLotDropdown(idx, item),
          ),
          const SizedBox(width: 8),
          // Bulto/Partida (+ crear solo en ingresos)
          Expanded(
            flex: 2,
            child: isIncome
                ? DropdownWithAction(
                    tooltip: 'Crear bulto',
                    onAction: () =>
                        _openCreatePackageDialog(context, idx, item),
                    enabled: item.lotId != null,
                    child: _buildPackageDropdown(idx, item),
                  )
                : _buildPackageDropdown(idx, item),
          ),
          const SizedBox(width: 8),
          // Unidad de medida (se autoselecciona al elegir producto)
          Expanded(
            flex: 1,
            child: CofiDropdownInput(
              isLoading: isInitLoading,
              items: unitMeasures,
              label: 'U.M.',
              initialValue: item.unitMeasureId,
              onChanged: (v) => onUnitMeasureChanged(idx, v),
            ),
          ),
          const SizedBox(width: 8),
          // Cantidad
          Expanded(
            flex: 1,
            child: CofiTextInput(
              controller: item.quantityController,
              labelText: 'Cantidad',
              keyboardType: TextInputType.number,
              enabled: item.unitMeasureId != null,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => onItemChanged(),
              validator: (v) =>
                  item.unitMeasureId != null ? CofiValidators.required(v) : null,
            ),
          ),
          // Costo / Precio
          if (_showCostColumn && showCostField) ...[
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: CofiTextInput(
                controller: item.costController,
                labelText: isIncome ? 'Costo' : 'Precio',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                onChanged: (_) => onItemChanged(),
                validator: (v) => CofiValidators.compose(v, [
                  CofiValidators.required,
                  CofiValidators.numeric,
                ]),
              ),
            ),
            const SizedBox(width: 8),
            // Total por fila
            Expanded(
              flex: 1,
              child: item.total > 0
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: cs.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        item.total.toStringAsFixed(2),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: cs.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : Text(
                      '—',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
            ),
          ],
          // Eliminar fila
          SizedBox(
            width: 40,
            child: IconButton(
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.remove_circle_outline,
                  size: 20, color: cs.error),
              tooltip: 'Eliminar ítem',
              onPressed: items.length > 1
                  ? () => onRemoveItem(idx)
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  // ── Pie con total general ──────────────────────────────────────────────
  Widget _buildTotalFooter(ColorScheme cs, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'Total general:',
            style: theme.textTheme.titleSmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _grandTotal.toStringAsFixed(2),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.primary,
            ),
          ),
        ],
      ),
    );
  }
}
