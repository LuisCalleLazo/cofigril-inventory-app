import 'package:cofigril_app/models/inventory/lot_package_model.dart';
import 'package:cofigril_app/models/inventory/mov_mode.dart';
import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
import 'package:cofigril_app/models/inventory/warehouse_locations_list_model.dart';
import 'package:cofigril_app/models/mov_item_model.dart';
import 'package:cofigril_app/utils/inventory_category.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/lot_package_selector_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_text_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tabla de ítems del movimiento.
/// Sus columnas y comportamientos varían dinámicamente según `MovMode`.
class MovItemsTable extends StatelessWidget {
  final MovMode movMode;
  final List<MovItem> items;
  final List<CofiDropdownItem> products;
  final List<CofiDropdownItem> machines;
  final List<String> spareParts;
  final bool isInitLoading;
  final VoucherTypeModel? voucherTypeSelection;
  final WarehouseLocationsListModel? warehouseSelection;
  final int? warehouseId;
  final Map<int, double>? restoredStockByPackage;
  final Map<int, double>? restoredStockByLot;

  /// Si es `true`, los modos de ingreso (como `rawMaterialIn`) que normalmente
  /// usan texto libre para lote/partida, pasan a usar selector (dropdown/dialog),
  /// ya que en actualización los lotes ya existen en base de datos.
  final bool isUpdateMode;

  final VoidCallback onAddItem;
  final void Function(int idx) onRemoveItem;
  final void Function(int idx, int? value) onProductChanged;
  final void Function(int idx, String? value) onSparePartChanged;
  final void Function(int idx, int? value) onMachineChanged;
  final void Function(int idx, int? value, String label) onLotChanged;
  final void Function(int idx, int? value) onPackageChanged;
  final void Function(int idx, LotPackageModel pkg) onLotPackageSelected;
  final void Function(int idx) onLoadLots;
  final void Function(int idx) onLoadPackages;
  final VoidCallback onItemChanged;

  /// Callback para abrir el dialog de inserción masiva por rango de partidas.
  /// Solo se muestra cuando [movMode.hasPackage] es true.
  final VoidCallback? onBulkInsert;

  const MovItemsTable({
    super.key,
    required this.movMode,
    required this.items,
    required this.products,
    required this.machines,
    required this.spareParts,
    required this.isInitLoading,
    required this.warehouseId,
    required this.onAddItem,
    required this.onRemoveItem,
    required this.onProductChanged,
    required this.onSparePartChanged,
    required this.onMachineChanged,
    required this.onLotChanged,
    required this.onPackageChanged,
    required this.onLotPackageSelected,
    required this.onLoadLots,
    required this.onLoadPackages,
    required this.onItemChanged,
    this.voucherTypeSelection,
    this.warehouseSelection,
    this.restoredStockByPackage,
    this.restoredStockByLot,
    this.isUpdateMode = false,
    this.onBulkInsert,
  });

  double get _grandTotal => items.fold(0, (sum, item) => sum + item.total);
  bool get _hasQuality => movMode == MovMode.wasteIn;
  bool get _showTypeProcess =>
      warehouseSelection?.category == ProductCategoryEnum.finishedProduct &&
      voucherTypeSelection?.voucherCategory == VoucherCategoryEnum.income;

  static const _qualities = ['1RA', '2DA', '3RA', 'POLVILLO', 'QUEMADO'];
  static const _typeProcesses = ['SUAVIZADO', 'TEÑIDO', 'VAPORIZADO'];

  @override
  Widget build(BuildContext context) {
    if (movMode == MovMode.unknown) {
      return const SizedBox.shrink();
    }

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 600;

                final icon = Icon(Icons.list_alt_outlined, size: 18, color: cs.primary);
                final title = Text(
                  'Ítems del movimiento',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                );

                final buttons = <Widget>[];
                if (movMode.hasPackage && onBulkInsert != null) {
                  buttons.add(
                    TextButton.icon(
                      onPressed: onBulkInsert,
                      icon: const Icon(Icons.playlist_add, size: 18),
                      label: const Text('Insertar rango'),
                    ),
                  );
                }
                buttons.add(
                  TextButton.icon(
                    onPressed: onAddItem,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Agregar ítem'),
                  ),
                );

                if (isNarrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          icon,
                          const SizedBox(width: 8),
                          Expanded(child: title),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: buttons,
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    icon,
                    const SizedBox(width: 8),
                    title,
                    const Spacer(),
                    ...buttons,
                  ],
                );
              },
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
                _buildTotalFooter(context, cs, theme),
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
    final packageLabel = movMode == MovMode.rawMaterialIn
        ? 'Fardo'
        : movMode.packageLabelIsPartida
        ? 'Partida'
        : 'Bulto / Partida';

    return Container(
      color: cs.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          const SizedBox(width: 38), // Counter width (30) + 8 spacing
          Expanded(flex: 3, child: Text('Producto / Repuesto', style: style)),
          if (_showTypeProcess) ...[
            const SizedBox(width: 8),
            Expanded(flex: 2, child: Text('Tipo proceso', style: style)),
          ],
          if (movMode.hasMachine) ...[
            const SizedBox(width: 8),
            Expanded(flex: 2, child: Text('Máquina', style: style)),
          ],
          if (movMode.hasLot) ...[
            const SizedBox(width: 8),
            Expanded(flex: 2, child: Text('Lote', style: style)),
          ],
          if (_hasQuality) ...[
            const SizedBox(width: 8),
            Expanded(flex: 2, child: Text('Calidad', style: style)),
          ],
          if (movMode.hasPackage) ...[
            const SizedBox(width: 8),
            Expanded(flex: 2, child: Text(packageLabel, style: style)),
          ],
          const SizedBox(width: 8),
          Expanded(flex: 1, child: Text('Cantidad', style: style)),
          if (movMode == MovMode.rawMaterialIn) ...[
            const SizedBox(width: 8),
            Expanded(flex: 1, child: Text('Cant. Bruta', style: style)),
          ],
          const SizedBox(width: 8),
          Expanded(flex: 1, child: Text('U.M.', style: style)),
          if (movMode.hasCost) ...[
            const SizedBox(width: 8),
            Expanded(flex: 1, child: Text(movMode.costLabel, style: style)),
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: Text(
                movMode == MovMode.wasteOut ? 'Subtotal' : 'Total',
                style: style,
              ),
            ),
          ],
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  // ── Helpers: selector de producto / repuesto ─────────────────────────────
  Widget _buildProductField(BuildContext context, int idx, MovItem item) {
    if (movMode == MovMode.spareIn && !isUpdateMode) {
      return CofiDropdownTextInput(
        suggestions: spareParts,
        label: 'Repuesto',
        initialValue: item.sparePartName,
        isLoading: isInitLoading,
        onChanged: (v) => onSparePartChanged(idx, v),
        validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
      );
    } else {
      return CofiDropdownInput(
        isLoading: isInitLoading,
        items: products,
        label: 'Producto',
        initialValue: item.productId,
        onChanged: (v) => onProductChanged(idx, v),
      );
    }
  }

  // ── Helpers: selector de lote y bulto ──────────────────────────────────
  Future<void> _showSelectorDialog(
    BuildContext context,
    int idx,
    MovItem item,
  ) async {
    if (item.productId == null) return;
    final result = await LotPackageSelectorDialog.show(
      context,
      item.productId!,
      warehouseSelection?.id,
      currentItems: items,
      currentItemIndex: idx,
      allowPackageReuse: movMode == MovMode.finishedProductSale,
      restoredStockByPackage: restoredStockByPackage,
      restoredStockByLot: restoredStockByLot,
      onlyWasteLots: movMode == MovMode.wasteOut,
      selectLotWithoutPackage: movMode == MovMode.wasteOut,
    );
    if (result != null) {
      onLotPackageSelected(idx, result);
      Future.delayed(const Duration(milliseconds: 50), () {
        item.quantityFocusNode.requestFocus();
      });
    }
  }

  Widget _buildLotField(BuildContext context, int idx, MovItem item) {
    // En modo actualización, rawMaterialIn usa dropdown en lugar de texto libre
    // porque el lote ya existe en BD y debe seleccionarse.
    final treatAsDropdown = isUpdateMode && movMode == MovMode.rawMaterialIn;

    if (movMode.isLotFreeText && !treatAsDropdown) {
      // Formato de lote para ingreso de producto terminado (TA):
      // uno o más bloques numéricos seguidos de uno o más bloques de letras,
      // separados por "/". Ejemplos válidos: 124/Y · 124/25/Y · 124/25/AB
      final isFinishedIn = movMode == MovMode.finishedProductOut;
      return CofiTextInput(
        controller: item.lotNumberController,
        focusNode: item.lotFocusNode,
        labelText: 'Lote',
        enabled: item.productId != null || movMode == MovMode.spareIn,
        textInputAction: TextInputAction.next,
        inputFormatters: isFinishedIn
            ? [
                // Solo permite dígitos, letras y '/' — sin espacios ni guiones
                FilteringTextInputFormatter.allow(RegExp(r'[0-9a-zA-Z/]')),
              ]
            : null,
        onChanged: (_) => onItemChanged(),
        validator: (v) {
          if (item.productId == null && movMode != MovMode.spareIn) return null;
          final required = CofiValidators.required(v);
          if (required != null) return required;
          if (isFinishedIn) {
            // Patrón: dígito(s)[/dígito(s)]* /letra(s)[/letra(s)]*
            final pattern = RegExp(r'^\d+(/\d+)*(/[A-Za-z]+)+$');
            if (!pattern.hasMatch(v!.trim())) {
              return 'Formato: nº/letra (ej. 124/Y, 124/25/AB)';
            }
          }
          return null;
        },
      );
    } else if (movMode.usesDialog || treatAsDropdown) {
      // usesDialog (rawMaterialOut, finishedProductSale) → dialog
      // treatAsDropdown (rawMaterialIn en update) → también usa dialog para
      // seleccionar el lote existente con su partida.
      return CofiTextInput(
        controller: TextEditingController(text: item.lotNumber ?? ''),
        labelText: 'Lote',
        enabled: item.productId != null,
        readOnly: true,
        onTap: () => _showSelectorDialog(context, idx, item),
        validator: (v) =>
            item.productId != null && item.lotId == null ? 'Requerido' : null,
      );
    } else {
      return CofiDropdownInput(
        isLoading: item.lotsLoading,
        items: item.lots,
        label: 'Lote',
        enabled: item.productId != null,
        initialValue: item.lotId,
        onChanged: (v) {
          final label = item.lots
              .firstWhere(
                (e) => e.id == v,
                orElse: () => const CofiDropdownItem(id: 0, label: ''),
              )
              .label;
          onLotChanged(idx, v, label);
        },
      );
    }
  }

  Widget _buildPackageField(BuildContext context, int idx, MovItem item) {
    final packageLabel = movMode == MovMode.rawMaterialIn
        ? 'Fardo'
        : movMode.packageLabelIsPartida
        ? 'Partida'
        : 'Bulto / Partida';
    // En modo actualización, rawMaterialIn pasa de texto libre a dialog/readonly
    final treatAsDropdown = isUpdateMode && movMode == MovMode.rawMaterialIn;

    if (movMode.isLotFreeText && !treatAsDropdown) {
      return CofiTextInput(
        controller: item.packageNumberController,
        labelText: packageLabel,
        enabled: item.productId != null || movMode == MovMode.spareIn,
        textInputAction: TextInputAction.next,
        onChanged: (_) => onItemChanged(),
        validator: (v) => (item.productId != null || movMode == MovMode.spareIn)
            ? CofiValidators.required(v)
            : null,
      );
    } else if (movMode.usesDialog || treatAsDropdown) {
      return CofiTextInput(
        controller: item.packageNumberController,
        labelText: packageLabel,
        enabled: item.productId != null,
        readOnly: true,
        onTap: () => _showSelectorDialog(context, idx, item),
      );
    } else {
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
        label: packageLabel,
        enabled: item.lotId != null,
        initialValue: item.packageId,
        onChanged: (v) => onPackageChanged(idx, v),
      );
    }
  }

  // ── Fila de un ítem ────────────────────────────────────────────────────
  Widget _buildItemRow(
    BuildContext context,
    int idx,
    ColorScheme cs,
    ThemeData theme,
  ) {
    final item = items[idx];
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 700;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: isNarrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Contador + eliminar en fila superior
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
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
                        onPressed:
                            items.length > 1 ? () => onRemoveItem(idx) : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Producto / Repuesto (ancho completo)
                SizedBox(
                  width: double.infinity,
                  child: _buildProductField(context, idx, item),
                ),
                if (_showTypeProcess) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: CofiDropdownInput(
                      items: List.generate(
                        _typeProcesses.length,
                        (index) => CofiDropdownItem(
                          id: index + 1,
                          label: _typeProcesses[index],
                        ),
                      ),
                      label: 'Tipo proceso',
                      initialValue: _typeProcesses.contains(item.typeProcess)
                          ? _typeProcesses.indexOf(item.typeProcess!) + 1
                          : null,
                      validator: isUpdateMode
                          ? null
                          : (value) => value == null ? 'Campo requerido' : null,
                      onChanged: (value) {
                        item.typeProcess = value == null
                            ? null
                            : _typeProcesses[value - 1];
                        onItemChanged();
                      },
                    ),
                  ),
                ],
                // Máquina (solo repuestos)
                if (movMode.hasMachine) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: CofiDropdownInput(
                      isLoading: isInitLoading,
                      items: machines,
                      label: 'Máquina',
                      initialValue: item.machineId,
                      onChanged: (v) => onMachineChanged(idx, v),
                    ),
                  ),
                ],
                // Lote
                if (movMode.hasLot) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: _buildLotField(context, idx, item),
                  ),
                ],
                if (_hasQuality) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: CofiDropdownInput(
                      items: List.generate(
                        _qualities.length,
                        (index) =>
                            CofiDropdownItem(id: index + 1, label: _qualities[index]),
                      ),
                      label: 'Calidad',
                      initialValue:
                          item.quality == null || !_qualities.contains(item.quality)
                          ? null
                          : _qualities.indexOf(item.quality!) + 1,
                      validator: (value) => value == null ? 'Requerido' : null,
                      onChanged: (value) {
                        item.quality = value == null ? null : _qualities[value - 1];
                        onItemChanged();
                      },
                    ),
                  ),
                ],
                // Bulto / Partida
                if (movMode.hasPackage) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: _buildPackageField(context, idx, item),
                  ),
                ],
                const SizedBox(height: 8),
                // Cantidad
                SizedBox(
                  width: double.infinity,
                  child: CofiTextInput(
                    controller: item.quantityController,
                    focusNode: item.quantityFocusNode,
                    labelText: 'Cantidad',
                    keyboardType: TextInputType.number,
                    textInputAction: movMode.hasCost
                        ? TextInputAction.next
                        : TextInputAction.done,
                    enabled: movMode == MovMode.spareIn || item.unitMeasure != null,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      if (movMode.limitStock && item.availableStock != null)
                        _MaxQuantityFormatter(item.availableStock!),
                    ],
                    onChanged: (_) => onItemChanged(),
                    onSubmitted: (_) {
                      if (!movMode.hasCost) {
                        onAddItem();
                      }
                    },
                    validator: (v) {
                      if (movMode != MovMode.spareIn && item.unitMeasure == null) {
                        return null;
                      }
                      final required = CofiValidators.required(v);
                      if (required != null) return required;
                      if (movMode.limitStock && item.availableStock != null) {
                        final entered =
                            double.tryParse(v!.replaceAll(',', '.')) ?? 0;
                        if (entered > item.availableStock!) {
                          return 'Máx: ${item.availableStock!.toStringAsFixed(2)}';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 8),
                // Cantidad Bruta (solo rawMaterialIn)
                if (movMode == MovMode.rawMaterialIn) ...[
                  SizedBox(
                    width: double.infinity,
                    child: CofiTextInput(
                      controller: item.quantityGrossController,
                      labelText: 'Cant. Bruta',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      onChanged: (_) => onItemChanged(),
                    ),
                  ),
                ],
                // U.M.
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: Align(
                    alignment: AlignmentGeometry.directional(-1, 1),
                    child: Chip(
                      avatar: Icon(
                        Icons.straighten,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      label: Text(
                        item.unitMeasure ??
                            (movMode == MovMode.spareIn ? 'U' : 'Sin unidad'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                // Costo / Precio
                if (movMode.hasCost) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: CofiTextInput(
                      controller: item.costController,
                      labelText: movMode.costLabel,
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
                        return CofiValidators.compose(v, [
                          CofiValidators.required,
                          CofiValidators.numeric,
                        ]);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Total por fila
                  SizedBox(
                    width: double.infinity,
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
              ],
            )
          : Row(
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

                // Producto / Repuesto
                Expanded(flex: 3, child: _buildProductField(context, idx, item)),

                if (_showTypeProcess) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: CofiDropdownInput(
                      items: List.generate(
                        _typeProcesses.length,
                        (index) => CofiDropdownItem(
                          id: index + 1,
                          label: _typeProcesses[index],
                        ),
                      ),
                      label: 'Tipo proceso',
                      initialValue: _typeProcesses.contains(item.typeProcess)
                          ? _typeProcesses.indexOf(item.typeProcess!) + 1
                          : null,
                      validator: isUpdateMode
                          ? null
                          : (value) => value == null ? 'Campo requerido' : null,
                      onChanged: (value) {
                        item.typeProcess = value == null
                            ? null
                            : _typeProcesses[value - 1];
                        onItemChanged();
                      },
                    ),
                  ),
                ],

                // Máquina (solo repuestos)
                if (movMode.hasMachine) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: CofiDropdownInput(
                      isLoading: isInitLoading,
                      items: machines,
                      label: 'Máquina',
                      initialValue: item.machineId,
                      onChanged: (v) => onMachineChanged(idx, v),
                    ),
                  ),
                ],

                // Lote
                if (movMode.hasLot) ...[
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: _buildLotField(context, idx, item)),
                ],

                if (_hasQuality) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: CofiDropdownInput(
                      items: List.generate(
                        _qualities.length,
                        (index) =>
                            CofiDropdownItem(id: index + 1, label: _qualities[index]),
                      ),
                      label: 'Calidad',
                      initialValue:
                          item.quality == null || !_qualities.contains(item.quality)
                          ? null
                          : _qualities.indexOf(item.quality!) + 1,
                      validator: (value) => value == null ? 'Requerido' : null,
                      onChanged: (value) {
                        item.quality = value == null ? null : _qualities[value - 1];
                        onItemChanged();
                      },
                    ),
                  ),
                ],

                // Bulto / Partida
                if (movMode.hasPackage) ...[
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: _buildPackageField(context, idx, item)),
                ],

                const SizedBox(width: 8),

                // Cantidad
                Expanded(
                  flex: 1,
                  child: CofiTextInput(
                    controller: item.quantityController,
                    focusNode: item.quantityFocusNode,
                    labelText: 'Cantidad',
                    keyboardType: TextInputType.number,
                    textInputAction: movMode.hasCost
                        ? TextInputAction.next
                        : TextInputAction.done,
                    enabled: movMode == MovMode.spareIn || item.unitMeasure != null,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      if (movMode.limitStock && item.availableStock != null)
                        _MaxQuantityFormatter(item.availableStock!),
                    ],
                    onChanged: (_) => onItemChanged(),
                    onSubmitted: (_) {
                      if (!movMode.hasCost) {
                        onAddItem();
                      }
                    },
                    validator: (v) {
                      if (movMode != MovMode.spareIn && item.unitMeasure == null) {
                        return null;
                      }
                      final required = CofiValidators.required(v);
                      if (required != null) return required;
                      if (movMode.limitStock && item.availableStock != null) {
                        final entered =
                            double.tryParse(v!.replaceAll(',', '.')) ?? 0;
                        if (entered > item.availableStock!) {
                          return 'Máx: ${item.availableStock!.toStringAsFixed(2)}';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),

                // Cantidad Bruta (solo rawMaterialIn)
                if (movMode == MovMode.rawMaterialIn) ...[
                  Expanded(
                    flex: 1,
                    child: CofiTextInput(
                      controller: item.quantityGrossController,
                      labelText: 'Cant. Bruta',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      onChanged: (_) => onItemChanged(),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],

                // U.M.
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
                        item.unitMeasure ??
                            (movMode == MovMode.spareIn ? 'U' : 'Sin unidad'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),

                // Costo / Precio
                if (movMode.hasCost) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: CofiTextInput(
                      controller: item.costController,
                      labelText: movMode.costLabel,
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
                    onPressed:
                        items.length > 1 ? () => onRemoveItem(idx) : null,
                  ),
                ),
              ],
            ),
    );
  }

  // ── Pie con total general ──────────────────────────────────────────────
  Widget _buildTotalFooter(BuildContext context, ColorScheme cs, ThemeData theme) {
    final totalQuantity = items.fold(0.0, (sum, item) => sum + item.quantity);
    final firstUM = items.isNotEmpty
        ? (items.first.unitMeasure ?? (movMode == MovMode.spareIn ? 'U' : ''))
        : '';
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 600;

    if (isNarrow) {
      return Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          border: Border(top: BorderSide(color: cs.outlineVariant)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Totales:',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${totalQuantity.toStringAsFixed(2)} $firstUM',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                  ),
                ),
              ],
            ),
            if (movMode.hasCost) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox.shrink(),
                  Text(
                    '${_grandTotal.toStringAsFixed(2)} Bs',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          const SizedBox(width: 38), // Counter padding
          Expanded(
            flex: 3,
            child: Text(
              'Totales:',
              textAlign: TextAlign.right,
              style: theme.textTheme.titleSmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          if (_showTypeProcess) ...[
            const SizedBox(width: 8),
            Expanded(flex: 2, child: const SizedBox()),
          ],
          if (movMode.hasMachine) ...[
            const SizedBox(width: 8),
            Expanded(flex: 2, child: const SizedBox()),
          ],
          if (movMode.hasLot) ...[
            const SizedBox(width: 8),
            Expanded(flex: 2, child: const SizedBox()),
          ],
          if (_hasQuality) ...[
            const SizedBox(width: 8),
            Expanded(flex: 2, child: const SizedBox()),
          ],
          if (movMode.hasPackage) ...[
            const SizedBox(width: 8),
            Expanded(flex: 2, child: const SizedBox()),
          ],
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
          if (movMode == MovMode.rawMaterialIn) ...[
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: const SizedBox(),
            ), // Cant. Bruta placeholder
          ],
          const SizedBox(width: 8),

          Expanded(flex: 1, child: const SizedBox()), // U.M.

          if (movMode.hasCost) ...[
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
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          const SizedBox(width: 40), // Delete button padding
        ],
      ),
    );
  }
}

class _MaxQuantityFormatter extends TextInputFormatter {
  final double maxStock;
  _MaxQuantityFormatter(this.maxStock);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    if (newValue.text == '.' || newValue.text.endsWith('.')) {
      return newValue;
    }

    final val = double.tryParse(newValue.text);
    if (val != null && val > maxStock) return oldValue;

    return newValue;
  }
}
