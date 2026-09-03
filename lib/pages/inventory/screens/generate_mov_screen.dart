import 'package:cofigril_app/models/dropdown_option_model.dart';
import 'package:cofigril_app/models/inventory/lot_package_model.dart';
import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
import 'package:cofigril_app/pages/inventory/screens/generate_mov_header.dart';
import 'package:cofigril_app/pages/inventory/screens/generate_mov_items_table.dart';
import 'package:cofigril_app/pages/inventory/screens/generate_mov_widgets.dart';
import 'package:cofigril_app/models/mov_item_model.dart';
import 'package:cofigril_app/services/business/customer_service.dart';
import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/services/business/supplier_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/services/inventory/product_lot_service.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/voucher_type_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/services/local_storage_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class GenerateMovScreen extends StatefulWidget {
  const GenerateMovScreen({super.key});

  @override
  State<GenerateMovScreen> createState() => _GenerateMovScreenState();
}

class _GenerateMovScreenState extends State<GenerateMovScreen> {
  // ── Servicios ──────────────────────────────────────────────────────────
  final _movService = MovementService();
  final _voucherTypeService = VoucherTypeService();
  final _warehouseService = WarehouseLocationService();
  final _supplierService = SupplierService();
  final _customerService = CustomerService();
  final _productService = ProductService();
  final _lotService = ProductLotService();
  final _employeeService = EmployeeService();

  // ── Controllers cabecera ──────────────────────────────────────────────
  final _numberController = TextEditingController();
  final _exchangeRateController = TextEditingController();
  final _refMovController = TextEditingController();
  final _folderController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _creditDaysController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // ── Estado cabecera ────────────────────────────────────────────────────
  DateTime _date = DateTime.now();
  int? _voucherTypeId;
  int? _warehouseId;
  int? _supplierId;
  int? _customerId;
  int? _employeeId;
  int? _paymentTypeId;
  VoucherTypeModel? _selectedVoucherType;
  bool _includePrices = false;
  bool _isSubmitting = false;
  String _currentUserEmail = '';

  // ── Listas para dropdowns ──────────────────────────────────────────────
  bool _isInitLoading = true;
  List<CofiDropdownItem> _voucherTypesList = [];
  List<VoucherTypeModel> _voucherTypes = [];
  List<CofiDropdownItem> _warehouses = [];
  List<CofiDropdownItem> _suppliers = [];
  List<CofiDropdownItem> _customers = [];
  List<CofiDropdownItem> _products = [];
  List<CofiDropdownItem> _employees = [];

  // ── Ítems ──────────────────────────────────────────────────────────────
  final List<MovItem> _items = [];

  static final _paymentOptions = [
    const CofiDropdownItem(id: 1, label: 'Al contado'),
    const CofiDropdownItem(id: 2, label: 'A crédito'),
  ];

  // ── Helpers de tipo de comprobante ─────────────────────────────────────
  bool get _isIncome =>
      _selectedVoucherType?.voucherCategory == VoucherCategoryEnum.income;
  bool get _isEgress =>
      _selectedVoucherType?.voucherCategory == VoucherCategoryEnum.egress;
  bool get _withDetails => _selectedVoucherType?.withDetails ?? false;
  bool get _showCostField => _isEgress || (_isIncome && _includePrices);

  // ── Ciclo de vida ──────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _getInitData();
    _items.add(MovItem());
  }

  @override
  void dispose() {
    _numberController.dispose();
    _exchangeRateController.dispose();
    _refMovController.dispose();
    _folderController.dispose();
    _descriptionController.dispose();
    _creditDaysController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  // ── Carga inicial ──────────────────────────────────────────────────────
  Future<void> _getInitData() async {
    try {
      final results = await Future.wait([
        _movService.getExchangeRate(),
        _voucherTypeService.getAll(),
        _warehouseService.getList(),
        _supplierService.getList(),
        _customerService.getList(),
        _employeeService.getList(null),
        LocalStorageService.getUserEmail(),
      ]);

      if (!mounted) return;
      setState(() {
        _exchangeRateController.text = (results[0] as double).toString();
        _voucherTypes = results[1] as List<VoucherTypeModel>;
        _voucherTypesList = _voucherTypes
            .map(
              (v) => CofiDropdownItem(id: v.id, label: '${v.code} - ${v.name}'),
            )
            .toList();
        _warehouses = results[2] as List<CofiDropdownItem>;

        final supplierList = results[3] as List<DropdownOptionModel>;
        _suppliers = supplierList
            .map((s) => CofiDropdownItem(id: s.id, label: s.name))
            .toList();

        final customerList = results[4] as List<DropdownOptionModel>;
        _customers = customerList
            .map((c) => CofiDropdownItem(id: c.id, label: c.name))
            .toList();

        _employees = results[5] as List<CofiDropdownItem>;
        _currentUserEmail = results[6] as String;
        _isInitLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isInitLoading = false);
      debugPrint('Error cargando datos: $e');
    }
  }

  Future<void> _getProductsWarehouse() async {
    try {
      final products = await _productService.getList(_warehouseId);

      if (!mounted) return;
      setState(() {
        _products = products;
      });
    } catch (e) {
      if (mounted) setState(() => _isInitLoading = false);
      debugPrint('Error cargando datos: $e');
    }
  }

  Future<void> _getNextNumber() async {
    if (_voucherTypeId == null) {
      _numberController.clear();
      return;
    }
    try {
      final next = await _movService.getNextNumber(_voucherTypeId!);
      if (mounted) setState(() => _numberController.text = next.toString());
    } catch (_) {}
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _date && mounted) {
      setState(() => _date = picked);
    }
  }

  // Cache de la estructura plana de lotes y bultos por producto (en egreso/salida)
  final Map<int, List<LotPackageModel>> _flatLotPackagesCache = {};

  Future<List<LotPackageModel>> _getFlatLotPackagesForProduct(int productId) async {
    if (_flatLotPackagesCache.containsKey(productId)) {
      return _flatLotPackagesCache[productId]!;
    }
    try {
      final list = await _productService.getLotPackages(productId);
      _flatLotPackagesCache[productId] = list;
      return list;
    } catch (_) {
      return [];
    }
  }

  // ── Carga dinámica de lotes/paquetes ───────────────────────────────────
  Future<void> _loadLots(int idx) async {
    final item = _items[idx];
    if (item.productId == null) return;
    setState(() => item.lotsLoading = true);
    try {
      if (!_isIncome) {
        final flatList = await _getFlatLotPackagesForProduct(item.productId!);
        if (mounted) {
          setState(() {
            final Map<int, CofiDropdownItem> uniqueLots = {};
            for (final p in flatList) {
              if (!uniqueLots.containsKey(p.lotId)) {
                uniqueLots[p.lotId] = CofiDropdownItem(id: p.lotId, label: p.lotNumber);
              }
            }
            item.lots = uniqueLots.values.toList();
            item.lotsLoading = false;
          });
        }
      } else {
        final lots = await _lotService.getListByProduct(item.productId!);
        if (mounted) {
          setState(() {
            item.lots = lots;
            item.lotsLoading = false;
          });
        }
      }
    } catch (_) {
      if (mounted) setState(() => item.lotsLoading = false);
    }
  }

  Future<void> _loadPackages(int idx) async {
    final item = _items[idx];
    if (item.lotId == null) return;
    setState(() => item.packagesLoading = true);
    try {
      if (!_isIncome && item.productId != null) {
        final flatList = await _getFlatLotPackagesForProduct(item.productId!);
        final lotPackages = flatList.where((p) => p.lotId == item.lotId).toList();
        if (mounted) {
          setState(() {
            item.packages = lotPackages
                .map((p) => CofiDropdownItem(id: p.packageId, label: p.packageNumber))
                .toList();
            item.packagesLoading = false;
          });
        }
      } else {
        final packages = await _lotService.getPackageListByLot(item.lotId!);
        if (mounted) {
          setState(() {
            item.packages = packages;
            item.packagesLoading = false;
          });
        }
      }
    } catch (_) {
      if (mounted) setState(() => item.packagesLoading = false);
    }
  }

  /// Carga el stock disponible del bulto/partida seleccionado (egreso/traspaso)
  /// y pre-llena la cantidad con el máximo si el campo está vacío.
  Future<void> _loadPackageStock(int idx) async {
    final item = _items[idx];
    if (item.packageId == null) return;
    try {
      final stock = await _lotService.getProductPackageStock(item.packageId!);
      if (mounted) {
        setState(() {
          item.packageStock = stock;
          final stockStr = stock == stock.truncateToDouble()
              ? stock.toInt().toString()
              : stock.toString();
          if (item.quantityController.text.trim().isEmpty) {
            // Campo vacío: pre-llenar con el máximo disponible
            item.quantityController.text = stockStr;
          } else if (item.quantity > stock) {
            // Cantidad existente mayor que el stock: recortar al máximo
            item.quantityController.text = stockStr;
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => item.packageStock = null);
    }
  }

  Future<void> _loadUnitMeasureForItem(int idx) async {
    final item = _items[idx];
    if (item.productId == null) return;
    try {
      final unitMeasureId = await _productService.getUnitMeasureByProduct(
        item.productId!,
      );
      if (mounted) setState(() => item.unitMeasure = unitMeasureId);
    } catch (_) {}
  }

  /// Auto-avanza al siguiente bulto del mismo lote, o al siguiente lote si ya no quedan bultos,
  /// utilizando la lista plana que respeta el orden del API.
  void _autoAdvancePackageAndLot(
    MovItem lastItem,
    MovItem newItem,
    List<LotPackageModel> flatPackages,
  ) {
    if (flatPackages.isEmpty) return;

    if (lastItem.packageId == null) {
      final first = flatPackages.first;
      newItem.lotId = first.lotId;
      newItem.lotNumber = first.lotNumber;
      newItem.packageId = first.packageId;
      return;
    }

    final currentIndex =
        flatPackages.indexWhere((p) => p.packageId == lastItem.packageId);

    if (currentIndex != -1 && currentIndex + 1 < flatPackages.length) {
      final next = flatPackages[currentIndex + 1];
      newItem.lotId = next.lotId;
      newItem.lotNumber = next.lotNumber;
      newItem.packageId = next.packageId;
    } else if (currentIndex == -1) {
      final first = flatPackages.first;
      newItem.lotId = first.lotId;
      newItem.lotNumber = first.lotNumber;
      newItem.packageId = first.packageId;
    } else {
      // Si no hay más elementos, mantiene el lote actual para que el usuario elija
      newItem.lotId = lastItem.lotId;
      newItem.lotNumber = lastItem.lotNumber;
    }
  }

  // ── Agregar ítem con auto-incremento y herencia de valores ─────────────────
  Future<void> _onAddItem() async {
    final newItem = MovItem();
    if (_items.isNotEmpty) {
      final lastItem = _items.last;

      // 1) Siempre heredar el producto de la fila anterior
      if (lastItem.productId != null) {
        newItem.productId = lastItem.productId;
      }

      // 2) Repetir el costo/precio anterior en ingreso y salida
      final lastCostStr = lastItem.costController.text.trim();
      if (lastCostStr.isNotEmpty) {
        newItem.costController.text = lastCostStr;
      }

      if (_isIncome) {
        // Ingreso: copiar lote de texto y auto-incrementar bulto/partida
        newItem.lotNumberController.text = lastItem.lotNumberController.text;
        final lastPackageStr = lastItem.packageNumberController.text.trim();
        if (lastPackageStr.isNotEmpty) {
          final nextPackageStr = _incrementPackageString(lastPackageStr);
          if (nextPackageStr.isNotEmpty) {
            newItem.packageNumberController.text = nextPackageStr;
          }
        }
      } else {
        // Egreso / Traspaso (Salida): auto-avanzar al siguiente bulto/lote
        if (lastItem.productId != null) {
          final flatPackages =
              await _getFlatLotPackagesForProduct(lastItem.productId!);
          if (flatPackages.isNotEmpty) {
            _autoAdvancePackageAndLot(lastItem, newItem, flatPackages);
          }
        }
      }
    }

    setState(() {
      _items.add(newItem);
    });

    final idx = _items.length - 1;

    // Si el nuevo ítem ya tiene producto (heredado), cargar lotes y unidad
    if (_items[idx].productId != null) {
      await _loadLots(idx);
      if (!_isIncome && _items[idx].lotId != null) {
        await _loadPackages(idx);
        if (_items[idx].packageId != null) {
          await _loadPackageStock(idx);
        }
      }
      await _loadUnitMeasureForItem(idx);
    }
    
    // Request focus on the new item's quantity field so the user can keep pressing Enter
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted && _items.isNotEmpty) {
        if (_isIncome && _includePrices) {
          // En ingreso con precio, el enter en costo crea la fila, 
          // deberiamos enfocar la cantidad del nuevo elemento
          _items.last.quantityFocusNode.requestFocus();
        } else {
          _items.last.quantityFocusNode.requestFocus();
        }
      }
    });
  }

  String _incrementPackageString(String text) {
    final match = RegExp(r'^(.*?)(\d+)$').firstMatch(text.trim());
    if (match != null) {
      final prefix = match.group(1) ?? '';
      final numStr = match.group(2)!;
      final nextNum = int.parse(numStr) + 1;
      final paddedNumStr = nextNum.toString().padLeft(numStr.length, '0');
      return '$prefix$paddedNumStr';
    }
    return '';
  }

  // ── Enviar movimiento ───────────────────────────────────────────────
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_voucherTypeId == null) {
      _showError('Selecciona el tipo de movimiento.');
      return;
    }
    if (_warehouseId == null) {
      _showError('Selecciona el almacén.');
      return;
    }

    // Validaciones de cabecera solo cuando el tipo exige detalles
    if (_withDetails) {
      if (_employeeId == null) {
        _showError('Selecciona el empleado.');
        return;
      }
      if (_isIncome && _supplierId == null) {
        _showError('Selecciona el proveedor.');
        return;
      }
      if (_isEgress && _customerId == null) {
        _showError('Selecciona el cliente.');
        return;
      }
      if ((_isIncome || _isEgress) && _paymentTypeId == null) {
        _showError('Selecciona la forma de pago.');
        return;
      }
    }

    // Validar duplicados de bultos/partidas:
    // Income  → clave compuesta (lotNumber + packageNumber): dos filas con
    //           mismo lote Y mismo bulto son duplicadas; diferente lote puede
    //           reutilizar el mismo número de bulto.
    // Egress  → clave compuesta (lotId + packageId): misma lógica por IDs.
    if (_isIncome) {
      final seen = <String>{};
      for (int i = 0; i < _items.length; i++) {
        final lot = _items[i].lotNumberController.text.trim().toLowerCase();
        final pkg = _items[i].packageNumberController.text.trim().toLowerCase();
        if (pkg.isEmpty) {
          _showError('Ingresa el bulto / partida en la fila ${i + 1}.');
          return;
        }
        final key = '$lot|$pkg';
        if (seen.contains(key)) {
          _showError(
            'El lote y bulto / partida de la fila ${i + 1} están duplicados.',
          );
          return;
        }
        seen.add(key);
      }
    } else {
      final seen = <String>{};
      for (int i = 0; i < _items.length; i++) {
        final pkgId = _items[i].packageId;
        final lotId = _items[i].lotId;
        if (pkgId == null) {
          _showError('Selecciona el bulto / partida en la fila ${i + 1}.');
          return;
        }
        final key = '${lotId ?? 0}|$pkgId';
        if (seen.contains(key)) {
          _showError(
            'El lote y bulto / partida de la fila ${i + 1} están duplicados.',
          );
          return;
        }
        seen.add(key);
      }
    }

    // personId: proveedor en ingresos, cliente en egresos, null en traspasos
    final personId = _isIncome
        ? _supplierId
        : _isEgress
        ? _customerId
        : null;

    // Construir detalles mapeando según sea ingreso o egreso/traspaso
    final details = _items.map((item) {
      if (_isIncome) {
        return {
          'productId': item.productId ?? 0,
          'quantity': item.quantity,
          'amount': item.cost,
          'description': _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          'productLotId': 0,
          'productPackageId': 0,
          'lotNumber': item.lotNumberController.text.trim(),
          'packageNumber': item.packageNumberController.text.trim(),
        };
      } else {
        return {
          'productId': item.productId ?? 0,
          'quantity': item.quantity,
          'amount': item.cost,
          'description': _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          'productLotId': item.lotId ?? 0,
          'productPackageId': item.packageId ?? 0,
          'lotNumber': null,
          'packageNumber': null,
        };
      }
    }).toList();

    final exchangeRate =
        double.tryParse(_exchangeRateController.text.replaceAll(',', '.')) ??
        1.0;
    final refMov = int.tryParse(_refMovController.text);
    setState(() => _isSubmitting = true);
    try {
      await _movService.createMovement(
        warehouseLocationId: _warehouseId!,
        folder: _folderController.text,
        documentDate: _date,
        employeeId: _employeeId,
        number: int.tryParse(_numberController.text) ?? 0,
        voucherTypeId: _voucherTypeId!,
        exchangeRate: exchangeRate,
        reason: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        paymentTypeId: _paymentTypeId,
        creditDays: int.tryParse(_creditDaysController.text),
        personId: personId,
        details: details,
        refMov: refMov,
      );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) _showError('Error al registrar: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ── BUILD ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.enter, shift: true): () {
          if (!_isSubmitting) {
            _submit();
          }
        },
        const SingleActivator(LogicalKeyboardKey.numpadEnter, shift: true): () {
          if (!_isSubmitting) {
            _submit();
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Generar movimiento'),
            actions: [
              FilledButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined, size: 18),
                label: Text(_isSubmitting ? 'Registrando...' : 'Registrar'),
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ── Cabecera ────────────────────────────────────────────────
                SectionCard(
                  title: 'Cabecera del movimiento',
                  icon: Icons.receipt_long_outlined,
                  child: MovHeaderForm(
                    folderController: _folderController,
                    numberController: _numberController,
                    exchangeRateController: _exchangeRateController,
                    refMovController: _refMovController,
                    descriptionController: _descriptionController,
                    creditDaysController: _creditDaysController,
                    date: _date,
                    paymentTypeId: _paymentTypeId,
                    isInitLoading: _isInitLoading,
                    voucherTypesList: _voucherTypesList,
                    warehouses: _warehouses,
                    suppliers: _suppliers,
                    customers: _customers,
                    employees: _employees,
                    paymentOptions: _paymentOptions,
                    isIncome: _isIncome,
                    isEgress: _isEgress,
                    withDetails: _withDetails,
                    currentUserEmail: _currentUserEmail,
                    onSelectDate: _selectDate,
                    onVoucherTypeChanged: (v) {
                      setState(() {
                        _voucherTypeId = v;
                        _selectedVoucherType = v != null
                            ? _voucherTypes.firstWhere((t) => t.id == v)
                            : null;
                      });
                      _getNextNumber();
                    },
                    onWarehouseChanged: (v) async {
                      setState(() => _warehouseId = v);
                      await _getProductsWarehouse();
                    },
                    onSupplierChanged: (v) => setState(() => _supplierId = v),
                    onCustomerChanged: (v) => setState(() => _customerId = v),
                    onPaymentTypeChanged: (v) => setState(() => _paymentTypeId = v),
                    onEmployeeChanged: (v) => setState(() => _employeeId = v),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Ítems ────────────────────────────────────────────────────
                MovItemsTable(
                  items: _items,
                  products: _products,
                  isInitLoading: _isInitLoading,
                  isIncome: _isIncome,
                  isEgress: _isEgress,
                  showCostField: _showCostField,
                  includePrices: _includePrices,
                  warehouseId: _warehouseId,
                  onAddItem: _onAddItem,
                  onIncludePricesChanged: (v) => setState(() => _includePrices = v),
                  onRemoveItem: (idx) => setState(() {
                    _items[idx].dispose();
                    _items.removeAt(idx);
                  }),
                  onProductChanged: (idx, v) {
                    setState(() {
                      final item = _items[idx];
                      item.productId = v;
                      item.unitMeasure = null; // se resolverá automáticamente
                      item.lotId = null;
                      item.lotNumber = null;
                      item.packageId = null;
                      item.packages = [];
                    });
                    if (v != null) {
                      _loadLots(idx);
                      _loadUnitMeasureForItem(idx);
                    }
                  },
                  onLotChanged: (idx, v, label) async {
                    setState(() {
                      final item = _items[idx];
                      item.lotId = v;
                      item.lotNumber = label;
                      item.packageId = null;
                      item.packages = [];
                      item.packageStock = null;
                    });
                    if (v != null) {
                      await _loadPackages(idx);
                      if (!_isIncome && _items[idx].packages.isNotEmpty) {
                        final firstPkgId = _items[idx].packages.first.id;
                        setState(() {
                          _items[idx].packageId = firstPkgId;
                        });
                        await _loadPackageStock(idx);
                      }
                    }
                  },
                  onPackageChanged: (idx, v) {
                    setState(() {
                      _items[idx].packageId = v;
                      _items[idx].packageStock = null; // se recargará
                    });
                    if (v != null && !_isIncome) _loadPackageStock(idx);
                  },
                  onLotPackageSelected: (idx, pkg) async {
                    setState(() {
                      final item = _items[idx];
                      item.lotId = pkg.lotId;
                      item.lotNumber = pkg.lotNumber;
                    });
                    
                    await _loadPackages(idx);
                    
                    if (mounted) {
                      setState(() {
                        final item = _items[idx];
                        item.packageId = pkg.packageId;
                        item.packageNumberController.text = pkg.packageNumber;
                        item.packageStock = pkg.stock;
                        
                        final stockStr = pkg.stock == pkg.stock.truncateToDouble()
                            ? pkg.stock.toInt().toString()
                            : pkg.stock.toString();
                        if (item.quantityController.text.trim().isEmpty) {
                          item.quantityController.text = stockStr;
                        } else if (item.quantity > pkg.stock) {
                          item.quantityController.text = stockStr;
                        }
                      });
                    }
                  },
                  onLoadLots: _loadLots,
                  onLoadPackages: _loadPackages,
                  onItemChanged: () => setState(() {}),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
