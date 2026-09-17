import 'package:cofigril_app/models/dropdown_option_model.dart';
import 'package:cofigril_app/models/inventory/lot_package_model.dart';
import 'package:cofigril_app/models/inventory/mov_mode.dart';
import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
import 'package:cofigril_app/models/inventory/warehouse_locations_list_model.dart';
import 'package:cofigril_app/models/mov_item_model.dart';
import './generate_mov_header.dart';
import './generate_mov_items_table.dart';
import './generate_mov_widgets.dart';
import 'package:cofigril_app/services/business/customer_service.dart';
import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/services/business/supplier_service.dart';
import 'package:cofigril_app/services/inventory/machine_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/services/inventory/product_lot_service.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/voucher_type_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/utils/inventory_category.dart';
import 'package:cofigril_app/widgets/dialog/pdf_filter_viewer_dialog.dart';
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
  final _machineService = MachineService();

  // ── Controllers cabecera ──────────────────────────────────────────────
  final _numberController = TextEditingController();
  final _exchangeRateController = TextEditingController();
  final _refMovController = TextEditingController();
  final _folderController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _creditDaysController = TextEditingController();
  final _lotProductController = TextEditingController();
  final _amountProductController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // ── Estado cabecera ────────────────────────────────────────────────────
  DateTime _date = DateTime.now();
  int? _voucherTypeId;
  int? _warehouseId;
  int? _supplierId;
  int? _customerId;
  int? _employeeId;
  int? _finishProductId;
  int? _paymentTypeId;
  VoucherTypeModel? _selectedVoucherType;
  WarehouseLocationsListModel? _selectedWarehouse;
  bool _isSubmitting = false;
  bool _isPreviewing = false;
  int? _nextNumber;

  // ── Listas para dropdowns ──────────────────────────────────────────────
  bool _isInitLoading = true;
  bool _isLoadingWarehouses = true;
  List<VoucherTypeModel> _voucherTypes = [];
  List<WarehouseLocationsListModel> _warehouses = [];
  List<CofiDropdownItem> _suppliers = [];
  List<CofiDropdownItem> _customers = [];
  List<CofiDropdownItem> _products = [];
  List<CofiDropdownItem> _finishedProducts = [];
  List<CofiDropdownItem> _employees = [];
  List<CofiDropdownItem> _machines = [];
  List<String> _spareParts = [];

  // ── Ítems ──────────────────────────────────────────────────────────────
  final List<MovItem> _items = [];

  static final _paymentOptions = [
    const CofiDropdownItem(id: 1, label: 'Al contado'),
    const CofiDropdownItem(id: 2, label: 'A crédito'),
  ];

  // ── Helpers de tipo de comprobante y modo ──────────────────────────────
  bool get _isIncome =>
      _selectedVoucherType?.voucherCategory == VoucherCategoryEnum.income;
  bool get _isEgress =>
      _selectedVoucherType?.voucherCategory == VoucherCategoryEnum.egress;
  bool get _withDetails => _selectedVoucherType?.withDetails ?? false;

  MovMode get _movMode {
    final code = _selectedVoucherType?.code;
    final category = _selectedWarehouse?.category;
    if (code == null || category == null) return MovMode.unknown;

    if (code == 'TC' && category == ProductCategoryEnum.rawMaterial) {
      return MovMode.rawMaterialIn;
    }
    if (code == 'TO' && category == ProductCategoryEnum.rawMaterial) {
      return MovMode.rawMaterialOut;
    }
    if (code == 'TA' && category == ProductCategoryEnum.finishedProduct) {
      return MovMode.finishedProductOut;
    }
    if (code == 'TK' && category == ProductCategoryEnum.finishedProduct) {
      return MovMode.finishedProductSale;
    }
    if (code == 'TC' && category == ProductCategoryEnum.dyesAndAuxiliaries) {
      return MovMode.dyesIn;
    }
    if (code == 'TO' && category == ProductCategoryEnum.dyesAndAuxiliaries) {
      return MovMode.dyesOut;
    }
    if (code == 'TC' &&
        category == ProductCategoryEnum.sparePartsAndMaterials) {
      return MovMode.spareIn;
    }
    if (code == 'TO' &&
        category == ProductCategoryEnum.sparePartsAndMaterials) {
      return MovMode.spareOut;
    }

    return MovMode.unknown;
  }

  // ── Ciclo de vida ──────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _getInitData();
    _loadWarehouses();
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
        _supplierService.getList(),
        _customerService.getList(),
        _employeeService.getList(null),
        _machineService.getList(),
        _productService.getSpareParts(),
      ]);

      final products = await _productService.getList(
        ProductCategoryEnum.finishedProduct,
      );

      if (!mounted) return;
      setState(() {
        _exchangeRateController.text = (results[0] as double).toString();
        _voucherTypes = results[1] as List<VoucherTypeModel>;

        final supplierList = results[2] as List<DropdownOptionModel>;
        _suppliers = supplierList
            .map((s) => CofiDropdownItem(id: s.id, label: s.name))
            .toList();

        final customerList = results[3] as List<DropdownOptionModel>;
        _customers = customerList
            .map((c) => CofiDropdownItem(id: c.id, label: c.name))
            .toList();

        _employees = results[4] as List<CofiDropdownItem>;
        _machines = results[5] as List<CofiDropdownItem>;
        _spareParts = results[6] as List<String>;

        _finishedProducts = products;
        _isInitLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isInitLoading = false);
      debugPrint('Error cargando datos: $e');
    }
  }

  Future<void> _loadWarehouses() async {
    try {
      _isLoadingWarehouses = true;

      if (_voucherTypeId != null) {
        final warehouses = await _warehouseService.getListVoucherType(
          _voucherTypeId,
        );

        if (!mounted) return;
        setState(() {
          _warehouses = warehouses;
          _isLoadingWarehouses = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _warehouses = [];
          _isLoadingWarehouses = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isInitLoading = false);
      debugPrint('Error cargando datos: $e');
    }
  }

  Future<void> _getProductsWarehouse() async {
    if (_selectedWarehouse == null) return;
    try {
      final products = await _productService.getList(
        _selectedWarehouse!.category,
      );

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
      if (mounted) {
        setState(() {
          _numberController.text = next.toString();
          _nextNumber = next;
        });
      }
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

  // Cache de la estructura plana de lotes y bultos por producto
  final Map<int, List<LotPackageModel>> _flatLotPackagesCache = {};

  Future<List<LotPackageModel>> _getFlatLotPackagesForProduct(
    int productId,
  ) async {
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
    final mode = _movMode;

    if (!mode.hasLot || mode.isLotFreeText) return;

    setState(() => item.lotsLoading = true);
    try {
      if (mode == MovMode.finishedProductOut ||
          mode == MovMode.finishedProductSale ||
          mode == MovMode.rawMaterialOut) {
        final flatList = await _getFlatLotPackagesForProduct(item.productId!);
        if (mounted) {
          setState(() {
            final Map<int, CofiDropdownItem> uniqueLots = {};
            for (final p in flatList) {
              if (!uniqueLots.containsKey(p.lotId)) {
                uniqueLots[p.lotId] = CofiDropdownItem(
                  id: p.lotId,
                  label: p.lotNumber,
                );
              }
            }
            item.lots = uniqueLots.values.toList();
            item.lotsLoading = false;
          });
        }
      } else if (mode == MovMode.dyesIn || mode == MovMode.dyesOut) {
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
    final mode = _movMode;

    if (!mode.hasPackage || mode.isLotFreeText) return;

    setState(() => item.packagesLoading = true);
    try {
      if (mode == MovMode.finishedProductOut ||
          mode == MovMode.finishedProductSale ||
          mode == MovMode.rawMaterialOut) {
        if (item.productId != null) {
          final flatList = await _getFlatLotPackagesForProduct(item.productId!);
          final lotPackages = flatList
              .where((p) => p.lotId == item.lotId)
              .toList();
          if (mounted) {
            setState(() {
              item.packages = lotPackages
                  .map(
                    (p) => CofiDropdownItem(
                      id: p.packageId,
                      label: p.packageNumber,
                    ),
                  )
                  .toList();
              item.packagesLoading = false;
            });
          }
        }
      }
    } catch (_) {
      if (mounted) setState(() => item.packagesLoading = false);
    }
  }

  /// Carga el stock disponible según el nivel del ítem (bulto, lote o producto)
  Future<void> _loadStockForItem(int idx) async {
    final item = _items[idx];
    final mode = _movMode;
    if (!mode.limitStock) return;
    // En modos de texto libre no hay lotId/packageId para consultar stock exacto
    if (mode.isLotFreeText) return;

    try {
      double? stock;
      if (mode.hasPackage && item.packageId != null && item.packageId! > 0) {
        stock = await _lotService.getProductPackageStock(item.packageId!);
      } else if (mode.hasLot && item.lotId != null && item.lotId! > 0) {
        stock = await _lotService.getProductLotStock(item.lotId!);
      } else if (item.productId != null && item.productId! > 0) {
        stock = await _productService.getStock(item.productId!);
      }

      if (mounted && stock != null) {
        // Restar lo usado en otras filas para este mismo lote/bulto/producto
        double usedInOtherRows = 0.0;
        for (int i = 0; i < _items.length; i++) {
          if (i == idx) continue;
          final other = _items[i];
          bool matches = false;
          if (mode.hasPackage &&
              item.packageId != null &&
              item.packageId! > 0) {
            matches = other.packageId == item.packageId;
          } else if (item.lotId != null && item.lotId! > 0) {
            matches =
                other.lotId == item.lotId &&
                (other.packageId == null || other.packageId == 0);
          } else if (item.productId != null && item.productId! > 0) {
            matches = other.productId == item.productId;
          }
          if (matches) {
            final qty =
                double.tryParse(
                  other.quantityController.text.replaceAll(',', '.'),
                ) ??
                other.quantity;
            usedInOtherRows += qty;
          }
        }

        final liveStock = (stock - usedInOtherRows).clamp(0.0, double.infinity);

        setState(() {
          item.availableStock = liveStock;
          final stockStr = liveStock == liveStock.truncateToDouble()
              ? liveStock.toInt().toString()
              : liveStock.toString();
          if (item.quantityController.text.trim().isEmpty) {
            item.quantityController.text = stockStr;
          } else if (item.quantity > liveStock) {
            item.quantityController.text = stockStr;
          }
        });
      }
    } catch (_) {
      // Conservar item.availableStock si ya había sido establecido por el diálogo
    }
  }

  /// Carga el costo del lote en salida de Colores y Auxiliares (dyesOut)
  Future<void> _loadLotCostForItem(int idx) async {
    final item = _items[idx];
    if (item.lotId == null || _movMode != MovMode.dyesOut) return;
    try {
      final cost = await _lotService.getProductLotCost(item.lotId!);
      if (mounted) {
        setState(() {
          item.costController.text = cost == cost.truncateToDouble()
              ? cost.toInt().toString()
              : cost.toString();
        });
      }
    } catch (_) {}
  }

  Future<void> _loadUnitMeasureForItem(int idx) async {
    final item = _items[idx];
    if (item.productId == null || item.productId == 0) return;
    try {
      final unitMeasureId = await _productService.getUnitMeasureByProduct(
        item.productId!,
      );
      if (mounted) setState(() => item.unitMeasure = unitMeasureId);
    } catch (_) {}
  }

  /// Auto-avanza al siguiente bulto del mismo lote, o al siguiente lote si ya no quedan bultos.
  void _autoAdvancePackageAndLot(
    MovItem lastItem,
    MovItem newItem,
    List<LotPackageModel> flatPackages,
  ) {
    if (flatPackages.isEmpty) return;

    if (lastItem.packageId == null || lastItem.packageId == 0) {
      final first = flatPackages.first;
      newItem.lotId = first.lotId;
      newItem.lotNumber = first.lotNumber;
      newItem.packageId = first.packageId > 0 ? first.packageId : null;
      newItem.packageNumberController.text = first.packageNumber;
      return;
    }

    final currentIndex = flatPackages.indexWhere(
      (p) => p.packageId == lastItem.packageId,
    );

    if (currentIndex != -1 && currentIndex + 1 < flatPackages.length) {
      final next = flatPackages[currentIndex + 1];
      newItem.lotId = next.lotId;
      newItem.lotNumber = next.lotNumber;
      newItem.packageId = next.packageId > 0 ? next.packageId : null;
      newItem.packageNumberController.text = next.packageNumber;
    } else if (currentIndex == -1) {
      final first = flatPackages.first;
      newItem.lotId = first.lotId;
      newItem.lotNumber = first.lotNumber;
      newItem.packageId = first.packageId > 0 ? first.packageId : null;
      newItem.packageNumberController.text = first.packageNumber;
    } else {
      newItem.lotId = lastItem.lotId;
      newItem.lotNumber = lastItem.lotNumber;
      newItem.packageId = null;
      newItem.packageNumberController.text = '';
    }
  }

  // ── Agregar ítem con auto-incremento y herencia de valores ─────────────────
  Future<void> _onAddItem() async {
    final newItem = MovItem();
    final mode = _movMode;

    if (_items.isNotEmpty) {
      final lastItem = _items.last;

      // 1) Producto anterior o productId = 0 en spareIn
      if (mode == MovMode.spareIn) {
        newItem.productId = 0;
      } else if (lastItem.productId != null) {
        newItem.productId = lastItem.productId;
      }

      // 2) Repetir máquina anterior si aplica
      if (mode.hasMachine && lastItem.machineId != null) {
        newItem.machineId = lastItem.machineId;
      }

      // 3) Repetir costo/precio anterior si el modo lo incluye
      if (mode.hasCost) {
        final lastCostStr = lastItem.costController.text.trim();
        if (lastCostStr.isNotEmpty) {
          newItem.costController.text = lastCostStr;
        }
      }

      // 4) Lote y partida según el modo
      if (mode.isLotFreeText) {
        newItem.lotNumberController.text = lastItem.lotNumberController.text;
        final lastPackageStr = lastItem.packageNumberController.text.trim();
        if (lastPackageStr.isNotEmpty) {
          final nextPackageStr = _incrementPackageString(lastPackageStr);
          if (nextPackageStr.isNotEmpty) {
            newItem.packageNumberController.text = nextPackageStr;
          }
        }
      } else if (mode.hasPackage && !mode.isLotFreeText) {
        if (lastItem.productId != null) {
          final flatPackages = await _getFlatLotPackagesForProduct(
            lastItem.productId!,
          );
          if (flatPackages.isNotEmpty) {
            _autoAdvancePackageAndLot(lastItem, newItem, flatPackages);
          }
        }
      } else if (mode == MovMode.dyesOut || mode == MovMode.dyesIn) {
        if (lastItem.lotId != null) {
          newItem.lotId = lastItem.lotId;
          newItem.lotNumber = lastItem.lotNumber;
        }
      }
    } else if (mode == MovMode.spareIn) {
      newItem.productId = 0;
    }

    setState(() {
      _items.add(newItem);
    });

    final idx = _items.length - 1;

    if (_items[idx].productId != null && _items[idx].productId! > 0) {
      await _loadLots(idx);
      if (mode.hasPackage && !mode.isLotFreeText && _items[idx].lotId != null) {
        await _loadPackages(idx);
      }
      await _loadStockForItem(idx);
      await _loadUnitMeasureForItem(idx);
    }

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted && _items.isNotEmpty) {
        _items.last.quantityFocusNode.requestFocus();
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

    final mode = _movMode;
    if (mode == MovMode.unknown) {
      _showError(
        'La combinación de tipo de comprobante y almacén no es válida.',
      );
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
      if (_isEgress &&
          _selectedVoucherType?.code == "TK" &&
          _customerId == null) {
        _showError('Selecciona el cliente.');
        return;
      }
    }

    // Validar productos / repuestos según modo
    if (mode == MovMode.spareIn) {
      for (int i = 0; i < _items.length; i++) {
        final name = _items[i].sparePartName?.trim() ?? '';
        if (name.isEmpty) {
          _showError('Ingresa o selecciona el repuesto en la fila ${i + 1}.');
          return;
        }
      }
    } else {
      for (int i = 0; i < _items.length; i++) {
        if (_items[i].productId == null || _items[i].productId == 0) {
          _showError('Selecciona el producto en la fila ${i + 1}.');
          return;
        }
      }
    }

    // Validar duplicados de partidas/lotes según modo
    if (mode.isLotFreeText) {
      if (mode.hasPackage) {
        final seen = <String>{};
        for (int i = 0; i < _items.length; i++) {
          final lot = _items[i].lotNumberController.text.trim().toLowerCase();
          final pkg = _items[i].packageNumberController.text
              .trim()
              .toLowerCase();
          if (pkg.isEmpty) {
            _showError('Ingresa la partida en la fila ${i + 1}.');
            return;
          }
          final key = '$lot|$pkg';
          if (seen.contains(key)) {
            _showError(
              'El lote y partida de la fila ${i + 1} están duplicados.',
            );
            return;
          }
          seen.add(key);
        }
      } else {
        for (int i = 0; i < _items.length; i++) {
          final lot = _items[i].lotNumberController.text.trim();
          if (lot.isEmpty) {
            _showError('Ingresa el lote en la fila ${i + 1}.');
            return;
          }
        }
      }
    } else if (mode.hasPackage) {
      final seen = <String>{};
      for (int i = 0; i < _items.length; i++) {
        final pkgId = _items[i].packageId;
        final lotId = _items[i].lotId;
        if (lotId == null) {
          _showError('Selecciona el lote en la fila ${i + 1}.');
          return;
        }
        final key = '$lotId|${pkgId ?? 0}';
        if (seen.contains(key)) {
          _showError('El lote y partida de la fila ${i + 1} están duplicados.');
          return;
        }
        seen.add(key);
      }
    } else if (mode.hasLot) {
      for (int i = 0; i < _items.length; i++) {
        if (_items[i].lotId == null) {
          _showError('Selecciona el lote en la fila ${i + 1}.');
          return;
        }
      }
    }

    // personId: proveedor en ingresos, cliente en egresos, null en traspasos
    final personId = _isIncome
        ? _supplierId
        : _isEgress
        ? _customerId
        : null;

    // Construir detalles mapeando según modo
    final details = _items.map((item) {
      final isSpareIn = mode == MovMode.spareIn;
      return {
        'productId': isSpareIn ? 0 : (item.productId ?? 0),
        'sparePart': isSpareIn ? item.sparePartName : null,
        'quantity': item.quantity,
        'amount': mode.hasCost ? item.cost : 0.0,
        'description': _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        'productLotId': mode.isLotFreeText ? null : item.lotId,
        'productPackageId': mode.hasPackage && !mode.isLotFreeText
            ? item.packageId
            : null,
        'lotNumber': mode.isLotFreeText
            ? item.lotNumberController.text.trim()
            : null,
        'packageNumber': mode.hasPackage && mode.isLotFreeText
            ? item.packageNumberController.text.trim()
            : null,
        'machineId': mode.hasMachine ? item.machineId : null,
        'quality': null,
      };
    }).toList();

    final exchangeRate =
        double.tryParse(_exchangeRateController.text.replaceAll(',', '.')) ??
        1.0;
    setState(() => _isSubmitting = true);
    try {
      int? nextNumber;
      if (_nextNumber.toString() != _numberController.text) {
        nextNumber = int.tryParse(_numberController.text);
      } else {
        nextNumber = null;
      }
      // generateProduct solo aplica para salida de Colores y Auxiliares (dyesOut)
      Map<String, dynamic>? generateProduct;
      if (mode == MovMode.dyesOut) {
        generateProduct = {
          'productId': _finishProductId ?? 0,
          'lotNumber': _lotProductController.text.trim(),
          'quantity':
              double.tryParse(
                _amountProductController.text.replaceAll(',', '.'),
              ) ??
              0.0,
        };
      }

      await _movService.createMovement(
        warehouseLocationId: _warehouseId!,
        folder: _folderController.text,
        documentDate: _date,
        employeeId: _employeeId,
        number: nextNumber,
        voucherTypeId: _voucherTypeId!,
        exchangeRate: exchangeRate,
        reason: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        paymentTypeId: _paymentTypeId,
        creditDays: int.tryParse(_creditDaysController.text),
        personId: personId,
        details: details,
        refMov: _refMovController.text,
        generateProduct: generateProduct,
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

  // ── Helper: label por ID en una lista ─────────────────────────────────
  String _labelById(List<CofiDropdownItem> list, int? id) {
    if (id == null) return '';
    try {
      return list.firstWhere((e) => e.id == id).label;
    } catch (_) {
      return '';
    }
  }

  // ── Construir DTO de preview ───────────────────────────────────────────
  Map<String, dynamic> _buildPreviewData() {
    final mode = _movMode;

    // Persona: proveedor en ingresos, cliente en egresos
    final personLabel = _isIncome
        ? _labelById(_suppliers, _supplierId)
        : _isEgress
        ? _labelById(_customers, _customerId)
        : null;

    final employeeLabel = _labelById(_employees, _employeeId);

    // Number: siempre enviarlo (parseado o el nextNumber)
    final number = int.tryParse(_numberController.text) ?? _nextNumber ?? 0;

    final exchangeRate =
        double.tryParse(_exchangeRateController.text.replaceAll(',', '.')) ??
        1.0;

    // Detalles con labels en lugar de IDs
    final details = _items.map((item) {
      final isSpareIn = mode == MovMode.spareIn;

      // Label del producto
      String productLabel;
      if (isSpareIn) {
        productLabel = item.sparePartName ?? '';
      } else {
        productLabel = _labelById(_products, item.productId);
      }

      // LotNumber: texto libre (rawMaterialIn/dyesIn) o label seleccionado
      String? lotNumber;
      if (mode.isLotFreeText) {
        lotNumber = item.lotNumberController.text.trim();
        if (lotNumber.isEmpty) lotNumber = null;
      } else if (mode.hasLot && item.lotNumber != null) {
        lotNumber = item.lotNumber;
      }

      // PackageNumber
      String? packageNumber;
      if (mode.hasPackage && mode.isLotFreeText) {
        // Texto libre: leer del controller
        packageNumber = item.packageNumberController.text.trim();
        if (packageNumber.isEmpty) packageNumber = null;
      } else if (mode.hasPackage && !mode.isLotFreeText) {
        // Dropdown: buscar el label por packageId en la lista del ítem
        packageNumber = _labelById(item.packages, item.packageId);
        if (packageNumber.isEmpty) {
          // Fallback: si la lista ya no está cargada, usar el controller
          packageNumber = item.packageNumberController.text.trim();
        }
        if (packageNumber.isEmpty) packageNumber = null;
      }

      // Machine label
      final machineLabel = mode.hasMachine
          ? _labelById(_machines, item.machineId)
          : null;

      return {
        'product': productLabel,
        'lotNumber': lotNumber,
        'packageNumber': packageNumber,
        'quality': null,
        'quantity': item.quantity,
        'amount': mode.hasCost ? item.cost : 0.0,
        'machine': machineLabel?.isEmpty ?? true ? null : machineLabel,
      };
    }).toList();

    // generateProduct solo para dyesOut
    Map<String, dynamic>? generateProduct;
    if (mode == MovMode.dyesOut) {
      generateProduct = {
        'product': _labelById(_finishedProducts, _finishProductId),
        'lotNumber': _lotProductController.text.trim(),
        'quantity':
            double.tryParse(
              _amountProductController.text.replaceAll(',', '.'),
            ) ??
            0.0,
      };
    }

    return {
      'number': number,
      'warehouseLocationId': _warehouseId ?? 0,
      'documentDate': _date.toUtc().toIso8601String(),
      'voucherTypeId': _voucherTypeId ?? 0,
      'exchangeRate': exchangeRate,
      'reason': _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      'refMovement': _refMovController.text.trim().isEmpty
          ? null
          : _refMovController.text.trim(),
      'folder': _folderController.text.trim().isEmpty
          ? null
          : _folderController.text.trim(),
      'creditDays': int.tryParse(_creditDaysController.text) ?? 0,
      'paymentMethod': _paymentTypeId != null
          ? _paymentMethodMap[_paymentTypeId!]
          : null,
      'employee': employeeLabel.isEmpty ? null : employeeLabel,
      'person': personLabel?.isEmpty ?? true ? null : personLabel,
      'generateProduct': generateProduct,
      'details': details,
    };
  }

  // ── Mapa de forma de pago (igual que en el servicio) ──────────────────
  static const _paymentMethodMap = {1: 'CONTADO', 2: 'CREDITO'};

  // ── Previsualización PDF ───────────────────────────────────────────────
  Future<void> _preview() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_voucherTypeId == null) {
      _showError('Selecciona el tipo de movimiento.');
      return;
    }
    if (_warehouseId == null) {
      _showError('Selecciona el almacén.');
      return;
    }
    if (_movMode == MovMode.unknown) {
      _showError(
        'La combinación de tipo de comprobante y almacén no es válida.',
      );
      return;
    }

    setState(() => _isPreviewing = true);
    try {
      final previewData = _buildPreviewData();
      final bytes = await _movService.getPreviewPdf(previewData);
      if (!mounted) return;
      await PdfFilterViewerDialog.show(
        context,
        title: 'Vista previa del movimiento',
        fileName: 'preview_movimiento.pdf',
        filterChild: const SizedBox.shrink(),
        onGeneratePdf: () async => bytes,
        initialBytes: bytes,
        visualizeButtonText: 'Regenerar',
        filterPanelWidth: 0,
      );
    } catch (e) {
      if (mounted) _showError('Error al generar la vista previa: $e');
    } finally {
      if (mounted) setState(() => _isPreviewing = false);
    }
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
              OutlinedButton.icon(
                onPressed: (_isSubmitting || _isPreviewing) ? null : _preview,
                icon: _isPreviewing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.visibility_outlined, size: 18),
                label: Text(_isPreviewing ? 'Generando...' : 'Vista previa'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: (_isSubmitting || _isPreviewing) ? null : _submit,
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
                    finishedProducts: _finishedProducts,
                    folderController: _folderController,
                    numberController: _numberController,
                    exchangeRateController: _exchangeRateController,
                    refMovController: _refMovController,
                    descriptionController: _descriptionController,
                    creditDaysController: _creditDaysController,
                    lotController: _lotProductController,
                    amountController: _amountProductController,
                    date: _date,
                    voucherTypeSelected: _selectedVoucherType,
                    warehouseSelected: _selectedWarehouse,
                    paymentTypeId: _paymentTypeId,
                    isInitLoading: _isInitLoading,
                    isLoadingWarehouse: _isLoadingWarehouses,
                    warehouses: _warehouses,
                    suppliers: _suppliers,
                    customers: _customers,
                    employees: _employees,
                    paymentOptions: _paymentOptions,
                    isIncome: _isIncome,
                    isEgress: _isEgress,
                    withDetails: _withDetails,
                    onSelectDate: _selectDate,
                    onVoucherTypeChanged: (v) {
                      setState(() {
                        _voucherTypeId = v?.id;
                        _selectedVoucherType = v;
                        _selectedWarehouse = null;
                        _warehouseId = null;
                      });
                      _loadWarehouses();
                      _getNextNumber();
                    },
                    onWarehouseChanged: (v) async {
                      setState(() {
                        _warehouseId = v?.id;
                        _selectedWarehouse = v;
                        for (final item in _items) {
                          item.productId = null;
                          item.sparePartName = null;
                          item.lotId = null;
                          item.lotNumber = null;
                          item.packageId = null;
                          item.machineId = null;
                          item.lots = [];
                          item.packages = [];
                          item.availableStock = null;
                          item.unitMeasure = null;
                        }
                      });
                      await _getProductsWarehouse();
                    },
                    onSupplierChanged: (v) => setState(() => _supplierId = v),
                    onCustomerChanged: (v) => setState(() => _customerId = v),
                    onPaymentTypeChanged: (v) =>
                        setState(() => _paymentTypeId = v),
                    onEmployeeChanged: (v) => setState(() => _employeeId = v),
                    voucherTypes: _voucherTypes,
                    onProductChanged: (v) =>
                        setState(() => _finishProductId = v),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Ítems ────────────────────────────────────────────────────
                MovItemsTable(
                  movMode: _movMode,
                  voucherTypeSelection: _selectedVoucherType,
                  warehouseSelection: _selectedWarehouse,
                  items: _items,
                  products: _products,
                  machines: _machines,
                  spareParts: _spareParts,
                  isInitLoading: _isInitLoading,
                  warehouseId: _warehouseId,
                  onAddItem: _onAddItem,
                  onRemoveItem: (idx) => setState(() {
                    _items[idx].dispose();
                    _items.removeAt(idx);
                  }),
                  onProductChanged: (idx, v) async {
                    setState(() {
                      final item = _items[idx];
                      item.productId = v;
                      item.sparePartName = null;
                      item.unitMeasure = null;
                      item.lotId = null;
                      item.lotNumber = null;
                      item.packageId = null;
                      item.packages = [];
                      item.availableStock = null;
                    });
                    if (v != null) {
                      await _loadLots(idx);
                      await _loadStockForItem(idx);
                      await _loadUnitMeasureForItem(idx);
                    }
                  },
                  onSparePartChanged: (idx, v) {
                    setState(() {
                      _items[idx].sparePartName = v;
                      _items[idx].productId = 0;
                    });
                  },
                  onMachineChanged: (idx, v) {
                    setState(() {
                      _items[idx].machineId = v;
                    });
                  },
                  onLotChanged: (idx, v, label) async {
                    setState(() {
                      final item = _items[idx];
                      item.lotId = v;
                      item.lotNumber = label;
                      item.packageId = null;
                      item.packages = [];
                      item.availableStock = null;
                    });
                    if (v != null) {
                      await _loadPackages(idx);
                      if (_movMode.hasPackage &&
                          _items[idx].packages.isNotEmpty) {
                        final firstPkgId = _items[idx].packages.first.id;
                        setState(() {
                          _items[idx].packageId = firstPkgId;
                        });
                      }
                      await _loadStockForItem(idx);
                      await _loadLotCostForItem(idx);
                    }
                  },
                  onPackageChanged: (idx, v) async {
                    setState(() {
                      _items[idx].packageId = v;
                      _items[idx].availableStock = null;
                    });
                    if (v != null) {
                      await _loadStockForItem(idx);
                    }
                  },
                  onLotPackageSelected: (idx, pkg) async {
                    final item = _items[idx];
                    final pkgId = pkg.packageId > 0 ? pkg.packageId : null;

                    setState(() {
                      item.lotId = pkg.lotId;
                      item.lotNumber = pkg.lotNumber;
                      item.packageId = pkgId;
                      item.packageNumberController.text = pkg.packageNumber;
                      item.availableStock = pkg.stock;
                      final stockStr = pkg.stock == pkg.stock.truncateToDouble()
                          ? pkg.stock.toInt().toString()
                          : pkg.stock.toString();
                      if (item.quantityController.text.trim().isEmpty ||
                          item.quantity > pkg.stock) {
                        item.quantityController.text = stockStr;
                      }
                    });

                    if (_movMode.hasPackage && !_movMode.usesDialog) {
                      await _loadPackages(idx);
                    }

                    if (mounted) {
                      await _loadStockForItem(idx);
                      await _loadLotCostForItem(idx);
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
