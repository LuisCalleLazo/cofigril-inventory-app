import 'package:cofigril_app/models/inventory/lot_package_model.dart';
import 'package:cofigril_app/models/mov_item_model.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/lot_package_selector_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tabla de ítems del movimiento.
/// En Ingresos: Lote y Bulto/Partida son campos de texto (CofiTextInput).
/// En Egresos/Traspasos: Lote y Bulto/Partida son seleccionables (CofiDropdownInput),
/// y el dropdown de bultos filtra automáticamente los bultos seleccionados en otras filas.
class MovItemsTable extends StatelessWidget {
  final List<MovItem> items;
  final List<CofiDropdownItem> products;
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
  final void Function(int idx, LotPackageModel pkg) onLotPackageSelected;
  final void Function(int idx) onLoadLots;
  final void Function(int idx) onLoadPackages;
  final VoidCallback onItemChanged;

  const MovItemsTable({
    super.key,
    required this.items,
    required this.products,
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
    required this.onLotPackageSelected,
    required this.onLoadLots,
    required this.onLoadPackages,
    required this.onItemChanged,
  });

  bool get _showCostColumn => !(!isIncome && !isEgress);

  double get _grandTotal => items.fold(0, (sum, item) => sum + item.total);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header de sección
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: cs.outlineVariant)),
            ),
            child: Row(
              children: [
                Icon(Icons.list_alt_outlined, size: 18, color: cs.primary),
                const SizedBox(width: 8),
                Text(
                  'Ítems del movimiento',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
                const Spacer(),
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
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildHeader(cs, theme),
                const Divider(height: 1),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.45,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: List.generate(items.length, (i) {
                        return Column(
                          children: [
                            _buildItemRow(context, i, cs, theme),
                            if (i < items.length - 1)
                              Divider(height: 1, color: cs.outlineVariant),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
                _buildTotalFooter(cs, theme),
              ],
            ),
          ),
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
          const SizedBox(width: 38), // Counter width (30) + 8 spacing
          Expanded(flex: 3, child: Text('Producto', style: style)),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: Text('Lote', style: style)),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: Text('Bulto / Partida', style: style)),
          const SizedBox(width: 8),
          Expanded(flex: 1, child: Text('Cantidad', style: style)),
          const SizedBox(width: 8),
          Expanded(flex: 1, child: Text('U.M.', style: style)),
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

  // ── Helpers: selector de lote y bulto (Egreso/Traspaso) ─────────────
  Future<void> _showSelectorDialog(
    BuildContext context,
    int idx,
    MovItem item,
  ) async {
    if (item.productId == null) return;
    final result = await LotPackageSelectorDialog.show(
      context,
      item.productId!,
      currentItems: items,
      currentItemIndex: idx,
    );
    if (result != null) {
      onLotPackageSelected(idx, result);
      // Wait for the UI to update, then focus the quantity field
      Future.delayed(const Duration(milliseconds: 50), () {
        item.quantityFocusNode.requestFocus();
      });
    }
  }

  Widget _buildLotSelector(BuildContext context, int idx, MovItem item) {
    return CofiTextInput(
      controller: TextEditingController(text: item.lotNumber ?? ''),
      labelText: 'Lote',
      enabled: item.productId != null,
      readOnly: true,
      onTap: () => _showSelectorDialog(context, idx, item),
      validator: (v) =>
          item.productId != null && item.lotId == null ? 'Requerido' : null,
    );
  }

  Widget _buildPackageDropdown(int idx, MovItem item) {
    // Excluir bultos que ya están seleccionados en otra fila con el MISMO lote.
    // Un package en otro lote puede tener el mismo ID (son entidades distintas)
    // por eso la clave es (lotId + packageId).
    final availablePackages = item.packages.where((p) {
      for (int i = 0; i < items.length; i++) {
        if (i != idx &&
            items[i].lotId == item.lotId &&
            items[i].packageId == p.id) {
          return false;
        }
      }
      return true;
    }).toList();

    return CofiDropdownInput(
      isLoading: item.packagesLoading,
      items: availablePackages,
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
    final hasCostField = _showCostColumn && showCostField;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Contador
          SizedBox(
            width: 30,
            child: Text(
              '${idx + 1}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Producto
          Expanded(
            flex: 3,
            child: CofiDropdownInput(
              isLoading: isInitLoading,
              items: products,
              label: 'Producto',
              initialValue: item.productId,
              onChanged: (v) => onProductChanged(idx, v),
            ),
          ),
          const SizedBox(width: 8),

          // Lote (Input de texto en ingreso, selector en egreso/traspaso)
          Expanded(
            flex: 2,
            child: isIncome
                ? CofiTextInput(
                    controller: item.lotNumberController,
                    labelText: 'Lote',
                    enabled: item.productId != null,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => onItemChanged(),
                    validator: (v) => item.productId != null
                        ? CofiValidators.required(v)
                        : null,
                  )
                : _buildLotSelector(context, idx, item),
          ),
          const SizedBox(width: 8),

          // Bulto / Partida (Input de texto en ingreso, dropdown en egreso/traspaso)
          Expanded(
            flex: 2,
            child: isIncome
                ? CofiTextInput(
                    controller: item.packageNumberController,
                    labelText: 'Bulto / Partida',
                    enabled: item.productId != null,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => onItemChanged(),
                    validator: (v) => item.productId != null
                        ? CofiValidators.required(v)
                        : null,
                  )
                : _buildPackageDropdown(idx, item),
          ),
          const SizedBox(width: 8),

          // Cantidad
          Expanded(
            flex: 1,
            child: CofiTextInput(
              controller: item.quantityController,
              focusNode: item.quantityFocusNode,
              labelText: 'Cantidad',
              keyboardType: TextInputType.number,
              textInputAction: hasCostField
                  ? TextInputAction.next
                  : TextInputAction.done,
              enabled: item.unitMeasure != null,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                if (!isIncome && item.packageStock != null)
                  _MaxQuantityFormatter(item.packageStock!),
              ],
              onChanged: (_) => onItemChanged(),
              onSubmitted: (_) {
                if (!hasCostField) {
                  onAddItem();
                }
              },
              validator: (v) {
                if (item.unitMeasure == null) return null;
                final required = CofiValidators.required(v);
                if (required != null) return required;
                // En egreso/traspaso: validar contra el stock del bulto
                if (!isIncome && item.packageStock != null) {
                  final entered = double.tryParse(v!.replaceAll(',', '.')) ?? 0;
                  if (entered > item.packageStock!) {
                    return 'Máx: ${item.packageStock!.toStringAsFixed(2)}';
                  }
                }
                return null;
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: Align(
              alignment: AlignmentGeometry.directional(-1, 1),
              child: Chip(
                avatar: Icon(
                  Icons.straighten,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                label: Text(
                  item.unitMeasure ?? 'Sin unidad',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),

          // Costo / Precio
          if (hasCostField) ...[
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: CofiTextInput(
                controller: item.costController,
                labelText: isIncome ? 'Costo' : 'Precio',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                onChanged: (_) => onItemChanged(),
                onSubmitted: (_) => onAddItem(),
                validator: (v) {
                  if (isIncome && !includePrices) return null;
                  return CofiValidators.compose(v, [
                    CofiValidators.required,
                    CofiValidators.numeric,
                  ]);
                },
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
              icon: Icon(
                Icons.remove_circle_outline,
                size: 20,
                color: cs.error,
              ),
              tooltip: 'Eliminar ítem',
              onPressed: items.length > 1 ? () => onRemoveItem(idx) : null,
            ),
          ),
        ],
      ),
    );
  }

  // ── Pie con total general ──────────────────────────────────────────────
  Widget _buildTotalFooter(ColorScheme cs, ThemeData theme) {
    final totalQuantity = items.fold(0.0, (sum, item) => sum + item.quantity);
    final firstUM = items.isNotEmpty ? items.first.unitMeasure ?? '' : '';
    final hasCostField = _showCostColumn && showCostField;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          const SizedBox(width: 38), // Counter padding
          Expanded(flex: 3, child: const SizedBox()), // Producto
          const SizedBox(width: 8),
          Expanded(flex: 2, child: const SizedBox()), // Lote
          const SizedBox(width: 8),
          // Bulto / Partida space (used for 'Totales:' label)
          Expanded(
            flex: 2,
            child: Text(
              'Totales:',
              textAlign: TextAlign.right,
              style: theme.textTheme.titleSmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Cantidad Total
          Expanded(
            flex: 1,
            child: Text(
              '${totalQuantity.toStringAsFixed(2)} $firstUM',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),

          Expanded(flex: 1, child: const SizedBox()), // U.M.

          if (hasCostField) ...[
            const SizedBox(width: 8),
            Expanded(flex: 1, child: const SizedBox()), // Costo
            const SizedBox(width: 8),
            // Total General
            Expanded(
              flex: 1,
              child: Text(
                '${_grandTotal.toStringAsFixed(2)} Bs',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                ),
              ),
            ),
          ],
          const SizedBox(width: 40), // Delete button padding
        ],
      ),
    );
  }
}

/// Formateador que impide ingresar una cantidad mayor al stock disponible del bulto.
class _MaxQuantityFormatter extends TextInputFormatter {
  final double maxStock;
  _MaxQuantityFormatter(this.maxStock);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    // Permitir tipado intermedio como "." o "1."
    if (newValue.text == '.' || newValue.text.endsWith('.')) {
      return newValue;
    }

    final val = double.tryParse(newValue.text);
    if (val != null && val > maxStock) return oldValue;

    return newValue;
  }
}
