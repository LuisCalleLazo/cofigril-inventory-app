import 'package:cofigril_app/models/inventory/lot_package_model.dart';
import 'package:cofigril_app/models/inventory/mov_mode.dart';
import 'package:cofigril_app/models/mov_item_model.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Resultado devuelto por [BulkPackageInsertDialog.show].
class BulkInsertResult {
  final List<MovItem> items;
  BulkInsertResult(this.items);
}

/// Dialog de inserción masiva de ítems por rango de partidas.
///
/// - Modo **texto libre** (`rawMaterialIn`, `finishedProductOut`):
///   selecciona producto, escribe lote y rango numérico (desde/hasta) y cantidad.
/// - Modo **dropdown** (`rawMaterialOut`, `finishedProductSale` TK):
///   selecciona producto, lote (dropdown) y rango de partidas (dropdowns DB).
class BulkPackageInsertDialog extends StatefulWidget {
  final MovMode movMode;
  final List<CofiDropdownItem> products;
  final ProductService productService;
  final int? warehouseId;
  final bool showTypeProcess;

  const BulkPackageInsertDialog({
    super.key,
    required this.movMode,
    required this.products,
    required this.productService,
    this.warehouseId,
    this.showTypeProcess = false,
  });

  /// Abre el dialog y devuelve [BulkInsertResult] o `null` si se cancela.
  static Future<BulkInsertResult?> show(
    BuildContext context, {
    required MovMode movMode,
    required List<CofiDropdownItem> products,
    required ProductService productService,
    int? warehouseId,
    bool showTypeProcess = false,
  }) {
    return showDialog<BulkInsertResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BulkPackageInsertDialog(
        movMode: movMode,
        products: products,
        productService: productService,
        warehouseId: warehouseId,
        showTypeProcess: showTypeProcess,
      ),
    );
  }

  @override
  State<BulkPackageInsertDialog> createState() =>
      _BulkPackageInsertDialogState();
}

class _BulkPackageInsertDialogState extends State<BulkPackageInsertDialog> {
  final _formKey = GlobalKey<FormState>();

  // ── Estado compartido ───────────────────────────────────────────────
  int? _productId;
  String? _typeProcess;
  String? _errorMessage;
  bool _isLoading = false;

  static const _typeProcesses = ['SUAVIZADO', 'TEÑIDO', 'VAPORIZADO'];

  // ── Estado modo free-text ───────────────────────────────────────────
  final _lotCtrl = TextEditingController();
  final _fromCtrl = TextEditingController();
  final _toCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _costCtrl = TextEditingController();

  // ── Estado modo dropdown ────────────────────────────────────────────
  List<LotPackageModel> _flatPackages = [];
  int? _selectedLotId;
  int? _fromPackageId;
  int? _toPackageId;
  bool _packagesLoaded = false;

  bool get _isFreeText => widget.movMode.isLotFreeText;
  bool get _hasCost => widget.movMode.hasCost;

  List<CofiDropdownItem> get _lotItems {
    final Map<int, CofiDropdownItem> unique = {};
    for (final p in _flatPackages) {
      if (!unique.containsKey(p.lotId)) {
        unique[p.lotId] = CofiDropdownItem(id: p.lotId, label: p.lotNumber);
      }
    }
    return unique.values.toList();
  }

  List<LotPackageModel> get _packagesForLot =>
      _flatPackages.where((p) => p.lotId == _selectedLotId).toList();

  List<CofiDropdownItem> get _fromPackageItems => _packagesForLot
      .map((p) => CofiDropdownItem(id: p.packageId, label: p.packageNumber))
      .toList();

  List<CofiDropdownItem> get _toPackageItems {
    final from = _fromPackageId;
    if (from == null) return _fromPackageItems;
    final fromIdx = _packagesForLot.indexWhere((p) => p.packageId == from);
    if (fromIdx < 0) return _fromPackageItems;
    return _packagesForLot
        .sublist(fromIdx)
        .map((p) => CofiDropdownItem(id: p.packageId, label: p.packageNumber))
        .toList();
  }

  @override
  void dispose() {
    _lotCtrl.dispose();
    _fromCtrl.dispose();
    _toCtrl.dispose();
    _qtyCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  Future<void> _onProductChanged(int? productId) async {
    setState(() {
      _productId = productId;
      _selectedLotId = null;
      _fromPackageId = null;
      _toPackageId = null;
      _flatPackages = [];
      _packagesLoaded = false;
      _errorMessage = null;
    });

    if (productId == null || _isFreeText) return;

    setState(() => _isLoading = true);
    try {
      final list = await widget.productService.getLotPackages(
        productId,
        widget.warehouseId,
      );
      if (mounted) {
        setState(() {
          _flatPackages = list;
          _packagesLoaded = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Error al cargar lotes: $e';
        });
      }
    }
  }

  /// Construye los [MovItem] y devuelve el resultado.
  BulkInsertResult? _buildResult() {
    if (!(_formKey.currentState?.validate() ?? false)) return null;

    final items = <MovItem>[];

    if (_isFreeText) {
      // ── Modo texto libre ────────────────────────────────────────────
      final lot = _lotCtrl.text.trim();
      final from = int.tryParse(_fromCtrl.text.trim());
      final to = int.tryParse(_toCtrl.text.trim());
      final qty = _qtyCtrl.text.trim();
      final cost = _costCtrl.text.trim();

      if (from == null || to == null || from > to) {
        setState(() => _errorMessage = 'Rango de partidas inválido.');
        return null;
      }
      if (to - from > 999) {
        setState(
          () => _errorMessage = 'El rango no puede superar 1 000 partidas.',
        );
        return null;
      }

      for (int pkg = from; pkg <= to; pkg++) {
        final item = MovItem();
        item.productId = _productId;
        item.typeProcess = _typeProcess;
        item.lotNumberController.text = lot;
        item.packageNumberController.text = '$pkg';
        item.quantityController.text = qty;
        if (_hasCost && cost.isNotEmpty) item.costController.text = cost;
        items.add(item);
      }
    } else {
      // ── Modo dropdown ───────────────────────────────────────────────
      if (_selectedLotId == null ||
          _fromPackageId == null ||
          _toPackageId == null) {
        setState(() => _errorMessage = 'Selecciona lote y rango de partidas.');
        return null;
      }

      final lotPkgs = _packagesForLot;
      final fromIdx = lotPkgs.indexWhere((p) => p.packageId == _fromPackageId);
      final toIdx = lotPkgs.indexWhere((p) => p.packageId == _toPackageId);

      if (fromIdx < 0 || toIdx < 0 || fromIdx > toIdx) {
        setState(() => _errorMessage = 'Rango de partidas inválido.');
        return null;
      }

      final qty = _qtyCtrl.text.trim();
      final cost = _costCtrl.text.trim();

      for (int i = fromIdx; i <= toIdx; i++) {
        final pkg = lotPkgs[i];
        final item = MovItem();
        item.productId = _productId;
        item.typeProcess = _typeProcess;
        item.lotId = pkg.lotId;
        item.lotNumber = pkg.lotNumber;
        item.packageId = pkg.packageId;
        item.packageNumberController.text = pkg.packageNumber;
        item.availableStock = pkg.stock;
        // Cantidad: usa el campo si se escribió, de lo contrario el stock del bulto
        if (qty.isNotEmpty) {
          item.quantityController.text = qty;
        } else {
          final stockStr = pkg.stock == pkg.stock.truncateToDouble()
              ? pkg.stock.toInt().toString()
              : pkg.stock.toString();
          item.quantityController.text = stockStr;
        }
        if (_hasCost && cost.isNotEmpty) item.costController.text = cost;
        items.add(item);
      }
    }

    if (items.isEmpty) {
      setState(() => _errorMessage = 'No se generaron ítems.');
      return null;
    }

    return BulkInsertResult(items);
  }

  bool _isInserting = false;

  Future<void> _handleInsert() async {
    setState(() {
      _errorMessage = null;
      _isInserting = true;
    });

    // Breve pausa para asegurar que Flutter renderice el spinner de carga
    await Future.delayed(const Duration(milliseconds: 100));

    final result = _buildResult();
    if (result == null) {
      if (mounted) {
        setState(() => _isInserting = false);
      }
      return;
    }

    if (mounted) {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final title = _isFreeText
        ? 'Insertar rango de partidas (ingreso)'
        : 'Insertar rango de partidas (egreso)';

    return PopScope(
      canPop: !_isInserting && !_isLoading,
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Título ────────────────────────────────────────────
                  Row(
                    children: [
                      Icon(Icons.playlist_add, color: cs.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: (_isInserting || _isLoading)
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                        tooltip: 'Cancelar',
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isFreeText
                        ? 'Se generarán ítems desde la partida inicial hasta la final (inclusive).'
                        : 'Se generarán ítems para las partidas del rango seleccionado.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Producto ──────────────────────────────────────────
                  CofiDropdownInput(
                    items: widget.products,
                    label: 'Producto',
                    initialValue: _productId,
                    isLoading: _isInserting || _isLoading,
                    onChanged: (_isInserting || _isLoading)
                        ? null
                        : _onProductChanged,
                    validator: (_) =>
                        _productId == null ? 'Selecciona un producto' : null,
                  ),
                  const SizedBox(height: 12),

                  // ── Tipo proceso (si aplica) ────────────────────────────
                  if (widget.showTypeProcess) ...[
                    const SizedBox(height: 8),
                    CofiDropdownInput(
                      items: List.generate(
                        _typeProcesses.length,
                        (index) => CofiDropdownItem(
                          id: index + 1,
                          label: _typeProcesses[index],
                        ),
                      ),
                      label: 'Tipo proceso',
                      initialValue: _typeProcess == null
                          ? null
                          : _typeProcesses.indexOf(_typeProcess!) + 1,
                      isLoading: _isInserting || _isLoading,
                      onChanged: (_isInserting || _isLoading)
                          ? null
                          : (v) {
                              setState(() {
                                _typeProcess = v == null
                                    ? null
                                    : _typeProcesses[v - 1];
                              });
                            },
                      validator: widget.showTypeProcess
                          ? (v) =>
                                v == null ? 'Selecciona el tipo proceso' : null
                          : null,
                    ),
                  ],

                  // ── Campos según modo ─────────────────────────────────
                  if (_isFreeText) ..._buildFreeTextFields(cs, theme),
                  if (!_isFreeText) ..._buildDropdownFields(cs, theme),

                  // ── Cantidad ──────────────────────────────────────────
                  const SizedBox(height: 12),
                  CofiTextInput(
                    controller: _qtyCtrl,
                    labelText: !_isFreeText
                        ? 'Cantidad (vacío = usar stock de cada partida)'
                        : 'Cantidad',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    enabled: !_isInserting,
                    validator: _isFreeText
                        ? (v) => (v == null || v.trim().isEmpty)
                              ? 'Ingresa la cantidad'
                              : null
                        : null,
                  ),

                  // ── Costo (si aplica) ─────────────────────────────────
                  if (_hasCost) ...[
                    const SizedBox(height: 12),
                    CofiTextInput(
                      controller: _costCtrl,
                      labelText: '${widget.movMode.costLabel} (opcional)',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      enabled: !_isInserting,
                    ),
                  ],

                  // ── Error ─────────────────────────────────────────────
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cs.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: cs.onErrorContainer),
                      ),
                    ),
                  ],

                  // ── Acciones ──────────────────────────────────────────
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: (_isInserting || _isLoading)
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Cancelar'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: (_isInserting || _isLoading)
                            ? null
                            : _handleInsert,
                        icon: _isInserting
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: cs.onPrimary,
                                ),
                              )
                            : const Icon(Icons.playlist_add, size: 18),
                        label: Text(
                          _isInserting ? 'Insertando...' : 'Insertar ítems',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Campos modo texto libre ────────────────────────────────────────────────
  List<Widget> _buildFreeTextFields(ColorScheme cs, ThemeData theme) {
    return [
      const SizedBox(height: 12),
      CofiTextInput(
        controller: _lotCtrl,
        labelText: 'Número de lote',
        textInputAction: TextInputAction.next,
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Ingresa el lote' : null,
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: CofiTextInput(
              controller: _fromCtrl,
              labelText: 'Desde partida',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Requerido';
                if (int.tryParse(v) == null) return 'Número entero';
                return null;
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CofiTextInput(
              controller: _toCtrl,
              labelText: 'Hasta partida',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Requerido';
                final to = int.tryParse(v);
                if (to == null) return 'Número entero';
                final from = int.tryParse(_fromCtrl.text.trim());
                if (from != null && to < from) return '≥ Desde';
                return null;
              },
            ),
          ),
        ],
      ),
    ];
  }

  // ── Campos modo dropdown ───────────────────────────────────────────────────
  List<Widget> _buildDropdownFields(ColorScheme cs, ThemeData theme) {
    return [
      if (_isLoading)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: LinearProgressIndicator(),
        ),
      if (_packagesLoaded) ...[
        CofiDropdownInput(
          items: _lotItems,
          label: 'Lote',
          initialValue: _selectedLotId,
          isLoading: _isLoading,
          onChanged: (v) {
            setState(() {
              _selectedLotId = v;
              _fromPackageId = null;
              _toPackageId = null;
            });
          },
          validator: (_) =>
              _selectedLotId == null ? 'Selecciona el lote' : null,
        ),
        const SizedBox(height: 12),
        if (_selectedLotId != null) ...[
          Row(
            children: [
              Expanded(
                child: CofiDropdownInput(
                  items: _fromPackageItems,
                  label: 'Desde partida',
                  initialValue: _fromPackageId,
                  isLoading: false,
                  onChanged: (v) {
                    setState(() {
                      _fromPackageId = v;
                      // Reset "hasta" si ya no es válido
                      if (_toPackageId != null) {
                        final fromIdx = _packagesForLot.indexWhere(
                          (p) => p.packageId == v,
                        );
                        final toIdx = _packagesForLot.indexWhere(
                          (p) => p.packageId == _toPackageId,
                        );
                        if (toIdx < fromIdx) _toPackageId = null;
                      }
                    });
                  },
                  validator: (_) =>
                      _fromPackageId == null ? 'Selecciona partida' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CofiDropdownInput(
                  items: _toPackageItems,
                  label: 'Hasta partida',
                  initialValue: _toPackageId,
                  isLoading: false,
                  onChanged: (v) => setState(() => _toPackageId = v),
                  validator: (_) =>
                      _toPackageId == null ? 'Selecciona partida' : null,
                ),
              ),
            ],
          ),
          // Contador de ítems a generar
          if (_fromPackageId != null && _toPackageId != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _buildCountBadge(cs, theme),
            ),
        ],
      ],
    ];
  }

  Widget _buildCountBadge(ColorScheme cs, ThemeData theme) {
    final fromIdx = _packagesForLot.indexWhere(
      (p) => p.packageId == _fromPackageId,
    );
    final toIdx = _packagesForLot.indexWhere(
      (p) => p.packageId == _toPackageId,
    );
    final count = (toIdx >= fromIdx && fromIdx >= 0) ? toIdx - fromIdx + 1 : 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Se generarán $count ítem${count == 1 ? '' : 's'}',
        style: theme.textTheme.bodySmall?.copyWith(
          color: cs.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
