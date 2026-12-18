import 'package:cofigril_app/models/dropdown_option_model.dart';
import 'package:cofigril_app/models/inventory/lot_package_model.dart';
import 'package:cofigril_app/models/inventory/mov_mode.dart';
import 'package:cofigril_app/models/inventory/movement_by_id_model.dart';
import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
import 'package:cofigril_app/models/inventory/warehouse_locations_list_model.dart';
import 'package:cofigril_app/models/mov_item_model.dart';
import 'package:cofigril_app/pages/inventory/screens/generate_mov/generate_mov_widgets.dart';
import 'package:cofigril_app/pages/inventory/screens/update_mov/update_mov_header.dart';
import 'package:cofigril_app/pages/inventory/screens/update_mov/update_mov_items_table.dart';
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
import 'package:intl/intl.dart';

class UpdateMovScreen extends StatefulWidget {
  final int movementId;
  final int number;
  final String voucherType;

  const UpdateMovScreen({
    super.key,
    required this.movementId,
    required this.number,
    required this.voucherType,
  });

  @override
  State<UpdateMovScreen> createState() => _UpdateMovScreenState();
}

class _UpdateMovScreenState extends State<UpdateMovScreen> {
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
  final _exchangeRateController = TextEditingController();
  final _refMovController = TextEditingController();
  final _folderController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _reasonUpdateController = TextEditingController();
  final _creditDaysController = TextEditingController();
  final _lotProductController = TextEditingController();
  final _amountProductController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // ── Estado cabecera ────────────────────────────────────────────────────
  MovementByIdModel? _movement;
  VoucherTypeModel? _voucherTypeModel;
  WarehouseLocationsListModel? _warehouseModel;
  DateTime _date = DateTime.now();
  int? _supplierId;
  int? _customerId;
  int? _employeeId;
  int? _finishProductId;
  int? _paymentTypeId;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isPreviewing = false;

  // ── Listas para dropdowns ──────────────────────────────────────────────
  List<CofiDropdownItem> _suppliers = [];
  List<CofiDropdownItem> _customers = [];
  List<CofiDropdownItem> _products = [];
  List<CofiDropdownItem> _finishedProducts = [];
  List<CofiDropdownItem> _employees = [];
  List<CofiDropdownItem> _machines = [];
  List<String> _spareParts = [];

  // ── Ítems ──────────────────────────────────────────────────────────────
  final List<MovItem> _items = [];
  final Map<int, double> _originalQuantityByPackage = {};
  final Map<int, double> _originalQuantityByLot = {};

  static final _paymentOptions = [
    const CofiDropdownItem(id: 1, label: 'Al contado'),
    const CofiDropdownItem(id: 2, label: 'A crédito'),
  ];

  // ── Helpers de tipo de comprobante y modo ──────────────────────────────
  bool get _isIncome =>
      _voucherTypeModel?.voucherCategory == VoucherCategoryEnum.income;
  bool get _isEgress =>
      _voucherTypeModel?.voucherCategory == VoucherCategoryEnum.egress;
  bool get _withDetails => _voucherTypeModel?.withDetails ?? false;

  DateTime _parseDocumentDate(String value) {
    final parsedIsoDate = DateTime.tryParse(value);
    if (parsedIsoDate != null) return parsedIsoDate;

    try {
      return DateFormat('dd/MM/yyyy').parseStrict(value);
    } on FormatException {
      return DateTime.now();
    }
  }

  MovMode get _movMode {
    final category = _warehouseModel?.category;
    final voucherType = _voucherTypeModel;
    if (voucherType == null || category == null) return MovMode.unknown;

    if (category == ProductCategoryEnum.waste) {
      if (voucherType.voucherCategory == VoucherCategoryEnum.income) {
        return MovMode.wasteIn;
      }
      if (voucherType.voucherCategory == VoucherCategoryEnum.egress) {
        return MovMode.wasteOut;
      }
      return MovMode.unknown;
    }

    final code = voucherType.code;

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
    _loadData();
  }

  @override
  void dispose() {
    _exchangeRateController.dispose();
    _refMovController.dispose();
    _folderController.dispose();
    _descriptionController.dispose();
    _reasonUpdateController.dispose();
    _creditDaysController.dispose();
    _lotProductController.dispose();
    _amountProductController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  // ── Carga inicial ──────────────────────────────────────────────────────
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _movService.getMovementById(widget.movementId),
        _voucherTypeService.getAll(),
        _supplierService.getList(),
        _customerService.getList(),
        _employeeService.getList(null),
        _machineService.getList(),
        _productService.getSpareParts(),
        _productService.getList(ProductCategoryEnum.finishedProduct),
      ]);

      final movement = results[0] as MovementByIdModel;
      _movement = movement;

      final voucherTypes = results[1] as List<VoucherTypeModel>;
      _voucherTypeModel = voucherTypes.firstWhere(
        (v) => v.id == movement.voucherTypeId,
        orElse: () => voucherTypes.isNotEmpty
            ? voucherTypes.first
            : VoucherTypeModel(
                id: 0,
                code: '',
                name: '',
                voucherCategory: VoucherCategoryEnum.income,
                withDetails: true,
              ),
      );

      final warehouses = await _warehouseService.getListVoucherType(
        movement.voucherTypeId,
      );
      _warehouseModel = warehouses.firstWhere(
        (w) => w.id == movement.warehouseLocationId,
        orElse: () => warehouses.isNotEmpty
            ? warehouses.first
            : WarehouseLocationsListModel(
                id: 0,
                name: '',
                category: ProductCategoryEnum.rawMaterial,
              ),
      );

      final products = await _productService.getList(
        _warehouseModel!.category == ProductCategoryEnum.waste
            ? ProductCategoryEnum.rawMaterial
            : _warehouseModel!.category,
      );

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
      _finishedProducts = results[7] as List<CofiDropdownItem>;
      _products = products;

      // Asignar datos de la cabecera
      _date = _parseDocumentDate(movement.documentDate);
      _exchangeRateController.text =
          movement.exchangeRate == movement.exchangeRate.truncateToDouble()
          ? movement.exchangeRate.toInt().toString()
          : movement.exchangeRate.toString();
      _folderController.text = movement.folder ?? '';
      _refMovController.text = movement.refMovement ?? '';
      _creditDaysController.text = movement.creditDays.toString();
      _descriptionController.text = movement.reason;
      _employeeId = movement.employeeId > 0 ? movement.employeeId : null;
      _paymentTypeId = movement.paymentMethod == 'CREDITO'
          ? 2
          : (movement.paymentMethod == 'CONTADO' ? 1 : null);

      if (movement.personId != null && movement.personId! > 0) {
        if (_isIncome) {
          _supplierId = movement.personId;
        } else {
          _customerId = movement.personId;
        }
      }

      if (movement.movementProduct != null) {
        _finishProductId = movement.movementProduct!.productId;
        _lotProductController.text = movement.movementProduct!.lotNumber;
        final qty = movement.movementProduct!.quantity;
        _amountProductController.text = qty == qty.truncateToDouble()
            ? qty.toInt().toString()
            : qty.toString();
      }

      // Asignar ítems de los detalles
      _items.clear();
      _originalQuantityByPackage.clear();
      _originalQuantityByLot.clear();
      for (final d in movement.details) {
        if (d.productLotId != null && d.productLotId! > 0) {
          _originalQuantityByLot.update(
            d.productLotId!,
            (quantity) => quantity + d.quantity,
            ifAbsent: () => d.quantity,
          );
        }
        if (d.productPackageId != null && d.productPackageId! > 0) {
          _originalQuantityByPackage.update(
            d.productPackageId!,
            (quantity) => quantity + d.quantity,
            ifAbsent: () => d.quantity,
          );
        }
        final item = MovItem();
        item.productId = d.productId == 0 ? null : d.productId;
        item.sparePartName = d.productId == 0 ? d.description : null;
        if (item.productId == null &&
            item.sparePartName != null &&
            item.sparePartName!.isNotEmpty) {
          final matched = _products
              .where(
                (p) =>
                    p.label.toLowerCase() == item.sparePartName!.toLowerCase(),
              )
              .firstOrNull;
          if (matched != null) {
            item.productId = matched.id;
          }
        }
        item.lotId = d.productLotId;
        item.lotNumber = d.lotNumber;
        item.quality = d.quality;
        item.typeProcess = d.typeProcess;
        item.packageId = d.productPackageId;
        item.lotNumberController.text = d.lotNumber;
        item.packageNumberController.text = d.packageNumber;
        final q = d.quantity;
        item.quantityController.text = q == q.truncateToDouble()
            ? q.toInt().toString()
            : q.toString();
        // Guardamos la cantidad original para compensarla al calcular el stock
        // en modo edición (el backend ya la descontó del stock disponible).
        item.originalQuantity = q;
        final a = d.amount;
        item.costController.text = a == a.truncateToDouble()
            ? a.toInt().toString()
            : a.toString();
        item.machineId = d.machineId;
        // Cantidad bruta (solo rawMaterialIn TC)
        if (d.quantityGross != null) {
          final qg = d.quantityGross!;
          item.quantityGrossController.text = qg == qg.truncateToDouble()
              ? qg.toInt().toString()
              : qg.toString();
        }
        _items.add(item);
      }

      if (_items.isEmpty) {
        _items.add(MovItem());
      }

      if (mounted) {
        setState(() => _isLoading = false);
      }

      // Cargar lotes, paquetes, stock y U.M. para cada ítem
      for (int i = 0; i < _items.length; i++) {
        final item = _items[i];
        if (item.productId != null && item.productId! > 0) {
          _loadLots(i);
          if (_movMode.hasPackage &&
              !_movMode.isLotFreeText &&
              item.lotId != null) {
            _loadPackages(i);
          }
          _loadStockForItem(i);
          _loadUnitMeasureForItem(i);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('Error al cargar datos del movimiento: $e');
      }
    }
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
  final Map<String, List<LotPackageModel>> _flatLotPackagesCache = {};

  Future<List<LotPackageModel>> _getFlatLotPackagesForProduct(
    int productId,
  ) async {
    final warehouseId = _warehouseModel!.id;
    final cacheKey = '$productId|$warehouseId';
    if (_flatLotPackagesCache.containsKey(cacheKey)) {
      return _flatLotPackagesCache[cacheKey]!;
    }
    try {
      final list = await _productService.getLotPackages(productId, warehouseId);
      _flatLotPackagesCache[cacheKey] = list;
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
          mode == MovMode.rawMaterialOut ||
          mode == MovMode.wasteOut) {
        final flatList = await _getFlatLotPackagesForProduct(item.productId!);
        if (mounted) {
          setState(() {
            final Map<int, CofiDropdownItem> uniqueLots = {};
            for (final p in flatList) {
              if (mode == MovMode.wasteOut &&
                  !p.lotNumber.trim().toUpperCase().endsWith('/D')) {
                continue;
              }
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
      } else if (mode == MovMode.dyesIn ||
          mode == MovMode.dyesOut ||
          mode == MovMode.wasteIn) {
        var lots = await _lotService.getListByProduct(item.productId!);
        if (mode == MovMode.wasteIn) {
          lots = lots
              .where((lot) => !lot.label.trim().toUpperCase().endsWith('/D'))
              .toList();
        }
        if (mounted) {
          setState(() {
            item.lots = lots;
            if (mode == MovMode.wasteIn) {
              final originalLotNumber = (item.lotNumber ?? '').replaceFirst(
                RegExp(r'/D$', caseSensitive: false),
                '',
              );
              final matchingLot = lots
                  .where(
                    (lot) =>
                        lot.label.trim().toLowerCase() ==
                        originalLotNumber.trim().toLowerCase(),
                  )
                  .firstOrNull
                  ?.id;
              if (matchingLot != null) {
                item.lotId = matchingLot;
              } else if (!lots.any((lot) => lot.id == item.lotId)) {
                item.lotId = null;
              }
            }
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
          mode == MovMode.rawMaterialOut ||
          mode == MovMode.wasteOut) {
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
        if (mode == MovMode.wasteOut && item.lotId != null) {
          stock += _originalQuantityByLot[item.lotId!] ?? 0;
        }
        // En modo EDICIÓN: el backend ya descontó la cantidad original del
        // movimiento que estamos editando. La sumamos de vuelta para obtener
        // el presupuesto real disponible para este ítem.
        final restoredQuantity = mode == MovMode.wasteOut
            ? 0
            : mode.hasPackage && item.packageId != null
            ? _originalQuantityByPackage[item.packageId!] ?? 0
            : item.originalQuantity;
        final adjustedStock = stock + restoredQuantity;

        // Descontar lo usado en otras filas del mismo lote/bulto/producto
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

        final liveStock = (adjustedStock - usedInOtherRows).clamp(
          0.0,
          double.infinity,
        );

        setState(() {
          item.availableStock = liveStock;
          // En edición: si la cantidad actual ya estaba guardada en el movimiento
          // (originalQuantity > 0), NO sobreescribimos el campo aunque parezca
          // mayor al stock API sin ajustar.
          final stockStr = liveStock == liveStock.truncateToDouble()
              ? liveStock.toInt().toString()
              : liveStock.toString();
          if (item.quantityController.text.trim().isEmpty) {
            item.quantityController.text = stockStr;
          } else if (item.originalQuantity == 0 && item.quantity > liveStock) {
            // Solo sobreescribir si es un ítem NUEVO (no viene del movimiento
            // guardado) y excede el stock real disponible.
            item.quantityController.text = stockStr;
          }
        });
      }
    } catch (_) {}
  }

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

  Future<void> _onAddItem() async {
    final newItem = MovItem();
    final mode = _movMode;

    if (_items.isNotEmpty) {
      final lastItem = _items.last;

      // ── Modo TA (finishedProductOut): solo copiar producto, lote/fardo/cantidad vacíos ──
      if (mode == MovMode.finishedProductOut) {
        if (lastItem.productId != null) {
          newItem.productId = lastItem.productId;
        }
        setState(() => _items.add(newItem));
        final idx = _items.length - 1;
        await _loadUnitMeasureForItem(idx);
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted && _items.isNotEmpty) {
            _items.last.lotFocusNode.requestFocus();
          }
        });
        return;
      }

      if (lastItem.productId != null) {
        newItem.productId = lastItem.productId;
      }

      if (mode.hasMachine && lastItem.machineId != null) {
        newItem.machineId = lastItem.machineId;
      }

      if (mode.hasCost) {
        final lastCostStr = lastItem.costController.text.trim();
        if (lastCostStr.isNotEmpty) {
          newItem.costController.text = lastCostStr;
        }
      }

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

  // ── Enviar actualización de movimiento ────────────────────────────────────
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final mode = _movMode;

    if (_reasonUpdateController.text.trim().isEmpty) {
      _showError('Ingresa el motivo de la actualización.');
      return;
    }

    // Validar productos / repuestos según modo
    for (int i = 0; i < _items.length; i++) {
      final item = _items[i];
      final hasProduct = item.productId != null && item.productId! > 0;
      final hasSpareName =
          item.sparePartName != null && item.sparePartName!.trim().isNotEmpty;
      if (!hasProduct && !hasSpareName) {
        _showError('Selecciona el producto en la fila ${i + 1}.');
        return;
      }
      if ((mode == MovMode.wasteIn || mode == MovMode.wasteOut) &&
          item.lotId == null) {
        _showError('Selecciona el lote en la fila ${i + 1}.');
        return;
      }
    }

    if (mode == MovMode.finishedProductSale) {
      final quantitiesByPackage = <int, double>{};
      final firstRowByPackage = <int, int>{};
      for (var i = 0; i < _items.length; i++) {
        final packageId = _items[i].packageId;
        if (packageId == null || packageId <= 0) continue;
        quantitiesByPackage.update(
          packageId,
          (quantity) => quantity + _items[i].quantity,
          ifAbsent: () => _items[i].quantity,
        );
        firstRowByPackage.putIfAbsent(packageId, () => i);
      }

      for (final entry in quantitiesByPackage.entries) {
        late final double stock;
        try {
          stock = await _lotService.getProductPackageStock(entry.key);
        } catch (error) {
          _showError('No se pudo validar el stock de la partida: $error');
          return;
        }
        final availableStock =
            stock + (_originalQuantityByPackage[entry.key] ?? 0);
        if (entry.value > availableStock) {
          final row = firstRowByPackage[entry.key]! + 1;
          _showError(
            'Stock insuficiente para la partida de la fila $row. '
            'Disponible: ${availableStock.toStringAsFixed(2)}.',
          );
          return;
        }
      }
    }

    if (mode == MovMode.wasteOut) {
      final quantitiesByLot = <int, double>{};
      final firstRowByLot = <int, int>{};
      for (var i = 0; i < _items.length; i++) {
        final lotId = _items[i].lotId!;
        quantitiesByLot.update(
          lotId,
          (quantity) => quantity + _items[i].quantity,
          ifAbsent: () => _items[i].quantity,
        );
        firstRowByLot.putIfAbsent(lotId, () => i);
      }

      for (final entry in quantitiesByLot.entries) {
        late final double stock;
        try {
          stock = await _lotService.getProductLotStock(entry.key);
        } catch (error) {
          _showError('No se pudo validar el stock del lote: $error');
          return;
        }
        final availableStock = stock + (_originalQuantityByLot[entry.key] ?? 0);
        if (entry.value > availableStock) {
          final row = firstRowByLot[entry.key]! + 1;
          _showError(
            'Stock insuficiente para el lote de la fila $row. '
            'Disponible: ${availableStock.toStringAsFixed(2)}.',
          );
          return;
        }
      }
    }

    final personId = _isIncome
        ? _supplierId
        : _isEgress
        ? _customerId
        : null;

    final details = _items.map((item) {
      final isSpareIn = mode == MovMode.spareIn;
      final prodId = item.productId ?? 0;
      final spareName = isSpareIn
          ? (item.sparePartName ??
                (prodId > 0 ? _labelById(_products, prodId) : null))
          : null;
      return {
        'productId': prodId,
        'sparePart': spareName,
        'quantity': item.quantity,
        'amount': mode.hasCost ? item.cost : 0.0,
        'description': _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        'productLotId': mode.isLotFreeText || mode == MovMode.wasteIn
            ? null
            : item.lotId,
        'productPackageId': mode.hasPackage && !mode.isLotFreeText
            ? (item.packageId != null && item.packageId! > 0
                  ? item.packageId
                  : null)
            : null,
        'lotNumber': mode == MovMode.wasteIn
            ? '${(item.lotNumber ?? '').replaceFirst(RegExp(r'/D$', caseSensitive: false), '')}/D'
            : mode.isLotFreeText
            ? item.lotNumberController.text.trim()
            : null,
        'packageNumber': mode.hasPackage && mode.isLotFreeText
            ? item.packageNumberController.text.trim()
            : null,
        'machineId': mode.hasMachine ? item.machineId : null,
        'quality': mode == MovMode.wasteIn || mode == MovMode.wasteOut
            ? item.quality
            : null,
        'typeProcess':
            _isIncome &&
                _warehouseModel?.category == ProductCategoryEnum.finishedProduct
            ? item.typeProcess
            : null,
        'quantityGross': mode == MovMode.rawMaterialIn ? item.quantityGross : 0,
      };
    }).toList();

    final exchangeRate =
        double.tryParse(_exchangeRateController.text.replaceAll(',', '.')) ??
        1.0;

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

    setState(() => _isSubmitting = true);
    try {
      await _movService.updateMovement(
        id: widget.movementId,
        documentDate: _date,
        paymentTypeId: _paymentTypeId,
        refMov: _refMovController.text.trim().isEmpty
            ? null
            : _refMovController.text.trim(),
        creditDays: int.tryParse(_creditDaysController.text),
        reason: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        reasonUpdate: _reasonUpdateController.text.trim(),
        exchangeRate: exchangeRate,
        folder: _folderController.text.trim().isEmpty
            ? null
            : _folderController.text.trim(),
        employeeId: _employeeId,
        personId: personId,
        details: details,
        generateProduct: generateProduct,
      );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) _showError('Error al actualizar: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _labelById(List<CofiDropdownItem> list, int? id) {
    if (id == null) return '';
    try {
      return list.firstWhere((e) => e.id == id).label;
    } catch (_) {
      return '';
    }
  }

  static const _paymentMethodMap = {1: 'CONTADO', 2: 'CREDITO'};

  Map<String, dynamic> _buildPreviewData() {
    final mode = _movMode;

    final personLabel = _isIncome
        ? _labelById(_suppliers, _supplierId)
        : _isEgress
        ? _labelById(_customers, _customerId)
        : null;

    final employeeLabel = _labelById(_employees, _employeeId);

    final exchangeRate =
        double.tryParse(_exchangeRateController.text.replaceAll(',', '.')) ??
        1.0;

    final details = _items.map((item) {
      final isSpareIn = mode == MovMode.spareIn;

      String productLabel;
      if (isSpareIn) {
        productLabel = item.sparePartName ?? '';
      } else {
        productLabel = _labelById(_products, item.productId);
      }

      String? lotNumber;
      if (mode.isLotFreeText) {
        lotNumber = item.lotNumberController.text.trim();
        if (lotNumber.isEmpty) lotNumber = null;
      } else if (mode == MovMode.wasteIn) {
        final selectedLot = item.lotNumber?.trim() ?? '';
        lotNumber = selectedLot.isEmpty
            ? null
            : '${selectedLot.replaceFirst(RegExp(r'/D$', caseSensitive: false), '')}/D';
      } else if (mode.hasLot && item.lotNumber != null) {
        lotNumber = item.lotNumber;
      }

      String? packageNumber;
      if (mode.hasPackage && mode.isLotFreeText) {
        packageNumber = item.packageNumberController.text.trim();
        if (packageNumber.isEmpty) packageNumber = null;
      } else if (mode.hasPackage && !mode.isLotFreeText) {
        packageNumber = _labelById(item.packages, item.packageId);
        if (packageNumber.isEmpty) {
          packageNumber = item.packageNumberController.text.trim();
        }
        if (packageNumber.isEmpty) packageNumber = null;
      }

      final machineLabel = mode.hasMachine
          ? _labelById(_machines, item.machineId)
          : null;

      return {
        'product': productLabel,
        'lotNumber': lotNumber,
        'packageNumber': packageNumber,
        'quality': mode == MovMode.wasteIn || mode == MovMode.wasteOut
            ? item.quality
            : null,
        'typeProcess':
            _isIncome &&
                _warehouseModel?.category == ProductCategoryEnum.finishedProduct
            ? item.typeProcess
            : null,
        'quantityGross': mode == MovMode.rawMaterialIn ? item.quantityGross : 0,
        'quantity': item.quantity,
        'amount': mode.hasCost ? item.cost : 0.0,
        'machine': machineLabel?.isEmpty ?? true ? null : machineLabel,
      };
    }).toList();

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
      'number': widget.number,
      'warehouseLocationId': _movement?.warehouseLocationId ?? 0,
      'documentDate': _date.toUtc().toIso8601String(),
      'voucherTypeId': _movement?.voucherTypeId ?? 0,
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
      'personId': _isIncome
          ? _supplierId
          : _isEgress
          ? _customerId
          : null,
      'generateProduct': generateProduct,
      'details': details,
    };
  }

  Future<void> _preview() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isPreviewing = true);
    try {
      final previewData = _buildPreviewData();
      final bytes = await _movService.getPreviewPdf(previewData);
      if (!mounted) return;
      await PdfFilterViewerDialog.show(
        context,
        title: 'Vista previa de actualización',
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
            title: Text(
              'Actualizar movimiento Nro ${widget.number} - ${widget.voucherType}',
            ),
            actions: [
              OutlinedButton.icon(
                onPressed: (_isSubmitting || _isPreviewing || _isLoading)
                    ? null
                    : _preview,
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
                onPressed: (_isSubmitting || _isPreviewing || _isLoading)
                    ? null
                    : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined, size: 18),
                label: Text(_isSubmitting ? 'Actualizando...' : 'Actualizar'),
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // ── Cabecera ────────────────────────────────────────────────
                      SectionCard(
                        title: 'Cabecera del movimiento',
                        icon: Icons.receipt_long_outlined,
                        child: UpdateMovHeaderForm(
                          number: widget.number,
                          voucherTypeName:
                              _voucherTypeModel?.name ?? widget.voucherType,
                          voucherTypeCode: _voucherTypeModel?.code ?? '',
                          warehouseName: _warehouseModel?.name ?? '',
                          exchangeRateController: _exchangeRateController,
                          descriptionController: _descriptionController,
                          creditDaysController: _creditDaysController,
                          refMovController: _refMovController,
                          folderController: _folderController,
                          reasonUpdateController: _reasonUpdateController,
                          lotController: _lotProductController,
                          amountController: _amountProductController,
                          date: _date,
                          paymentTypeId: _paymentTypeId,
                          isInitLoading: _isLoading,
                          suppliers: _suppliers,
                          customers: _customers,
                          employees: _employees,
                          paymentOptions: _paymentOptions,
                          finishedProducts: _finishedProducts,
                          supplierId: _supplierId,
                          customerId: _customerId,
                          employeeId: _employeeId,
                          finishProductId: _finishProductId,
                          isIncome: _isIncome,
                          isEgress: _isEgress,
                          withDetails: _withDetails,
                          showGenerateProduct: _movMode == MovMode.dyesOut,
                          onSelectDate: _selectDate,
                          onSupplierChanged: (v) =>
                              setState(() => _supplierId = v),
                          onCustomerChanged: (v) =>
                              setState(() => _customerId = v),
                          onPaymentTypeChanged: (v) =>
                              setState(() => _paymentTypeId = v),
                          onEmployeeChanged: (v) =>
                              setState(() => _employeeId = v),
                          onProductChanged: (v) =>
                              setState(() => _finishProductId = v),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Ítems ────────────────────────────────────────────────────
                      UpdateMovItemsTable(
                        movMode: _movMode,
                        voucherTypeSelection: _voucherTypeModel,
                        warehouseSelection: _warehouseModel,
                        items: _items,
                        products: _products,
                        machines: _machines,
                        spareParts: _spareParts,
                        isInitLoading: _isLoading,
                        warehouseId: _warehouseModel?.id,
                        restoredStockByPackage: _originalQuantityByPackage,
                        restoredStockByLot: _originalQuantityByLot,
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
                          final pkgId = pkg.packageId > 0
                              ? pkg.packageId
                              : null;

                          setState(() {
                            item.lotId = pkg.lotId;
                            item.lotNumber = pkg.lotNumber;
                            item.packageId = pkgId;
                            item.packageNumberController.text =
                                pkg.packageNumber;
                            item.availableStock = pkg.stock;
                            final stockStr =
                                pkg.stock == pkg.stock.truncateToDouble()
                                ? pkg.stock.toInt().toString()
                                : pkg.stock.toString();
                            if (item.quantityController.text.trim().isEmpty ||
                                item.quantity > pkg.stock) {
                              item.quantityController.text = stockStr;
                            }
                          });

                          // rawMaterialIn en update usa dialog → el paquete ya
                          // viene en pkg; no hay que recargar paquetes por dropdown.
                          // Solo recargar paquetes para modos con dropdown de package.
                          final isRawMatInUpdate =
                              _movMode == MovMode.rawMaterialIn;
                          if (_movMode.hasPackage &&
                              !_movMode.usesDialog &&
                              !isRawMatInUpdate) {
                            await _loadPackages(idx);
                          }

                          if (mounted) {
                            await _loadStockForItem(idx);
                            await _loadLotCostForItem(idx);
                            // En rawMaterialIn update la U.M. viene del producto,
                            // no del stock → asegurar que esté cargada.
                            if (isRawMatInUpdate && item.unitMeasure == null) {
                              await _loadUnitMeasureForItem(idx);
                            }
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
