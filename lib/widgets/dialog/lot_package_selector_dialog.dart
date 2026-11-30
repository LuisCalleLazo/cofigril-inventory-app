import 'package:cofigril_app/models/inventory/lot_package_model.dart';
import 'package:cofigril_app/models/mov_item_model.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class LotPackageSelectorDialog extends StatefulWidget {
  final int productId;
  final List<MovItem>? currentItems;
  final int? currentItemIndex;
  final int? warehouseId;
  final bool allowPackageReuse;
  final Map<int, double>? restoredStockByPackage;
  final Map<int, double>? restoredStockByLot;
  final bool onlyWasteLots;
  final bool selectLotWithoutPackage;

  const LotPackageSelectorDialog({
    super.key,
    required this.productId,
    this.currentItems,
    this.currentItemIndex,
    this.warehouseId,
    this.allowPackageReuse = false,
    this.restoredStockByPackage,
    this.restoredStockByLot,
    this.onlyWasteLots = false,
    this.selectLotWithoutPackage = false,
  });

  static Future<LotPackageModel?> show(
    BuildContext context,
    int productId,
    int? warehouseId, {
    List<MovItem>? currentItems,
    int? currentItemIndex,
    bool allowPackageReuse = false,
    Map<int, double>? restoredStockByPackage,
    Map<int, double>? restoredStockByLot,
    bool onlyWasteLots = false,
    bool selectLotWithoutPackage = false,
  }) {
    return showDialog<LotPackageModel>(
      context: context,
      builder: (_) => LotPackageSelectorDialog(
        productId: productId,
        warehouseId: warehouseId,
        currentItems: currentItems,
        currentItemIndex: currentItemIndex,
        allowPackageReuse: allowPackageReuse,
        restoredStockByPackage: restoredStockByPackage,
        restoredStockByLot: restoredStockByLot,
        onlyWasteLots: onlyWasteLots,
        selectLotWithoutPackage: selectLotWithoutPackage,
      ),
    );
  }

  @override
  State<LotPackageSelectorDialog> createState() =>
      _LotPackageSelectorDialogState();
}

class _LotGroup {
  final int lotId;
  final String lotNumber;
  final int? lotCorrelative;
  final List<LotPackageModel> packages;

  _LotGroup({
    required this.lotId,
    required this.lotNumber,
    this.lotCorrelative,
    required this.packages,
  });
}

class _LotPackageSelectorDialogState extends State<LotPackageSelectorDialog> {
  final _productService = ProductService();
  bool _isLoading = true;
  List<LotPackageModel> _packages = [];
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await _productService.getLotPackages(
        widget.productId,
        widget.warehouseId,
        search: _searchQuery,
      );
      if (mounted) {
        setState(() {
          _packages = widget.onlyWasteLots
              ? data
                    .where(
                      (package) =>
                          package.lotNumber.trim().toUpperCase().endsWith('/D'),
                    )
                    .toList()
              : data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchQuery = value;
      _loadData();
    });
  }

  String _fmt(double v) {
    if (v == v.truncateToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(2);
  }

  List<_LotGroup> _getGroupedPackages() {
    final Map<int, _LotGroup> groupsMap = {};
    for (final pkg in _packages) {
      if (!groupsMap.containsKey(pkg.lotId)) {
        groupsMap[pkg.lotId] = _LotGroup(
          lotId: pkg.lotId,
          lotNumber: pkg.lotNumber,
          lotCorrelative: pkg.lotCorrelative,
          packages: [],
        );
      }
      groupsMap[pkg.lotId]!.packages.add(pkg);
    }
    return groupsMap.values.toList();
  }

  bool _hasValidPackages(_LotGroup group) {
    return group.packages.any(
      (p) => p.packageId > 0 && p.packageNumber.trim().isNotEmpty,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final lotGroups = _getGroupedPackages();
    final totalStock = _packages.fold(0.0, (sum, p) => sum + p.stock);
    final totalValidPackages = _packages
        .where((p) => p.packageId > 0 && p.packageNumber.trim().isNotEmpty)
        .length;

    return CofiDialog(
      title: widget.selectLotWithoutPackage
          ? 'Seleccionar lote de desperdicio'
          : 'Seleccionar Lote y Bulto',
      icon: Icons.inventory_2_outlined,
      showActions: false,
      showCloseButton: true,
      maxWidth: 580,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CofiTextInput(
            controller: _searchController,
            labelText: 'Buscar lote o bulto',
            prefixIcon: Icons.search,
            onChanged: _onSearchChanged,
          ),
          const SizedBox(height: 12),

          // Tarjeta de resumen de lotes, bultos y stock total
          if (!_isLoading && _packages.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: cs.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.layers_outlined,
                          size: 16,
                          color: cs.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Lotes: ',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '${lotGroups.length}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(height: 20, width: 1, color: cs.outlineVariant),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 16,
                          color: cs.secondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Bultos: ',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '$totalValidPackages',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(height: 20, width: 1, color: cs.outlineVariant),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.scale_outlined,
                          size: 16,
                          color: cs.tertiary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Stock Total: ',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            _fmt(totalStock),
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: cs.tertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_packages.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: Text('No hay lotes o bultos disponibles')),
            )
          else
            SizedBox(
              height: 380,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: lotGroups.length,
                itemBuilder: (context, groupIdx) {
                  final group = lotGroups[groupIdx];
                  final hasPackages = _hasValidPackages(group);

                  final lotCorrStr = group.lotCorrelative != null
                      ? ' (N° ${group.lotCorrelative})'
                      : '';

                  // Si el lote NO tiene bultos/partidas, la tarjeta del Lote es el elemento seleccionable directamente
                  if (!hasPackages || widget.selectLotWithoutPackage) {
                    double usedInOtherRows = 0.0;
                    bool isUsedInOtherRow = false;

                    if (widget.currentItems != null) {
                      for (int i = 0; i < widget.currentItems!.length; i++) {
                        final item = widget.currentItems![i];
                        if (item.lotId == group.lotId &&
                            (item.packageId == null || item.packageId == 0)) {
                          final qty =
                              double.tryParse(
                                item.quantityController.text.replaceAll(
                                  ',',
                                  '.',
                                ),
                              ) ??
                              item.quantity;
                          if (i != widget.currentItemIndex) {
                            usedInOtherRows += qty;
                            isUsedInOtherRow = true;
                          }
                        }
                      }
                    }

                    final double groupStockSum = group.packages.fold(
                      0.0,
                      (sum, p) => sum + p.stock,
                    );
                    final restoredStock =
                        widget.restoredStockByLot?[group.lotId] ?? 0.0;
                    final double liveStock =
                        (groupStockSum + restoredStock - usedInOtherRows).clamp(
                          0.0,
                          double.infinity,
                        );
                    final bool isEnabled = liveStock > 0;

                    return Container(
                      margin: const EdgeInsets.only(top: 8, bottom: 4),
                      decoration: BoxDecoration(
                        color: isEnabled
                            ? cs.primaryContainer.withValues(alpha: 0.35)
                            : cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isEnabled
                              ? cs.primary.withValues(alpha: 0.3)
                              : cs.outlineVariant,
                        ),
                      ),
                      child: ListTile(
                        enabled: isEnabled,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        leading: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isEnabled
                                ? cs.primary.withValues(alpha: 0.15)
                                : cs.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.inventory_2_outlined,
                            size: 18,
                            color: isEnabled
                                ? cs.primary
                                : cs.onSurface.withValues(alpha: 0.3),
                          ),
                        ),
                        title: Text(
                          'Lote: ${group.lotNumber}$lotCorrStr',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isEnabled
                                ? cs.onSurface
                                : cs.onSurface.withValues(alpha: 0.4),
                          ),
                        ),
                        subtitle: widget.selectLotWithoutPackage
                            ? Text(
                                'Seleccionar lote completo',
                                style: TextStyle(
                                  color: cs.onSurfaceVariant.withValues(
                                    alpha: 0.7,
                                  ),
                                  fontSize: 11,
                                ),
                              )
                            : isUsedInOtherRow
                            ? Text(
                                'En uso en otra fila',
                                style: TextStyle(
                                  color: cs.error.withValues(alpha: 0.7),
                                  fontSize: 11,
                                ),
                              )
                            : Text(
                                'Sin bultos / partidas',
                                style: TextStyle(
                                  color: cs.onSurfaceVariant.withValues(
                                    alpha: 0.7,
                                  ),
                                  fontSize: 11,
                                ),
                              ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isEnabled
                                ? cs.primaryContainer
                                : cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'Stock: ${_fmt(liveStock)}',
                            style: TextStyle(
                              color: isEnabled
                                  ? cs.onPrimaryContainer
                                  : cs.onSurfaceVariant.withValues(alpha: 0.5),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        onTap: isEnabled
                            ? () {
                                final selectedPkg = LotPackageModel(
                                  lotId: group.lotId,
                                  lotNumber: group.lotNumber,
                                  lotCorrelative: group.lotCorrelative,
                                  packageId: 0,
                                  packageNumber: '',
                                  stock: liveStock,
                                );
                                Navigator.of(context).pop(selectedPkg);
                              }
                            : null,
                      ),
                    );
                  }

                  // Si el lote TIENE bultos/partidas, se muestra el encabezado de Lote y la lista de bultos
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Encabezado de grupo de Lote
                      Container(
                        margin: const EdgeInsets.only(top: 8, bottom: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: cs.primary.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 16,
                              color: cs.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Lote: ${group.lotNumber}$lotCorrStr',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: cs.outlineVariant),
                              ),
                              child: Text(
                                '${group.packages.length} ${group.packages.length == 1 ? 'bulto/partida' : 'bultos/partidas'}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Lista de bultos pertenecientes a este lote
                      ...group.packages.map((pkg) {
                        // Calcular stock usado en otras filas del formulario
                        double usedInOtherRows = 0.0;
                        bool isUsedInOtherRow = false;

                        if (widget.currentItems != null) {
                          for (
                            int i = 0;
                            i < widget.currentItems!.length;
                            i++
                          ) {
                            final item = widget.currentItems![i];
                            if (item.lotId == pkg.lotId &&
                                item.packageId == pkg.packageId) {
                              final qty =
                                  double.tryParse(
                                    item.quantityController.text.replaceAll(
                                      ',',
                                      '.',
                                    ),
                                  ) ??
                                  item.quantity;
                              if (i != widget.currentItemIndex) {
                                usedInOtherRows += qty;
                                isUsedInOtherRow = true;
                              }
                            }
                          }
                        }

                        final restoredStock =
                            widget.restoredStockByPackage?[pkg.packageId] ??
                            0.0;
                        final double liveStock =
                            (pkg.stock + restoredStock - usedInOtherRows).clamp(
                              0.0,
                              double.infinity,
                            );
                        final bool isEnabled =
                            (widget.allowPackageReuse || !isUsedInOtherRow) &&
                            liveStock > 0;

                        return Container(
                          margin: const EdgeInsets.only(left: 8, bottom: 4),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: cs.outlineVariant.withValues(alpha: 0.5),
                                width: 0.5,
                              ),
                            ),
                          ),
                          child: ListTile(
                            enabled: isEnabled,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            leading: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: isEnabled
                                    ? cs.secondaryContainer.withValues(
                                        alpha: 0.5,
                                      )
                                    : cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.layers_outlined,
                                size: 14,
                                color: isEnabled
                                    ? cs.secondary
                                    : cs.onSurface.withValues(alpha: 0.3),
                              ),
                            ),
                            title: Text(
                              'Bulto / Partida: ${pkg.packageNumber}',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: isEnabled
                                    ? null
                                    : cs.onSurface.withValues(alpha: 0.4),
                              ),
                            ),
                            subtitle:
                                isUsedInOtherRow && !widget.allowPackageReuse
                                ? Text(
                                    'En uso en otra fila',
                                    style: TextStyle(
                                      color: cs.error.withValues(alpha: 0.7),
                                      fontSize: 11,
                                    ),
                                  )
                                : isUsedInOtherRow
                                ? Text(
                                    'Usado en otras filas · disponible: '
                                    '${_fmt(liveStock)}',
                                    style: TextStyle(
                                      color: cs.onSurfaceVariant,
                                      fontSize: 11,
                                    ),
                                  )
                                : null,
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isEnabled
                                    ? cs.primaryContainer
                                    : cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                'Stock: ${_fmt(liveStock)}',
                                style: TextStyle(
                                  color: isEnabled
                                      ? cs.onPrimaryContainer
                                      : cs.onSurfaceVariant.withValues(
                                          alpha: 0.5,
                                        ),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            onTap: isEnabled
                                ? () {
                                    final selectedPkg = LotPackageModel(
                                      lotId: pkg.lotId,
                                      lotNumber: pkg.lotNumber,
                                      lotCorrelative: pkg.lotCorrelative,
                                      packageId: pkg.packageId,
                                      packageNumber: pkg.packageNumber,
                                      packageCorrelative:
                                          pkg.packageCorrelative,
                                      stock: liveStock,
                                    );
                                    Navigator.of(context).pop(selectedPkg);
                                  }
                                : null,
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
