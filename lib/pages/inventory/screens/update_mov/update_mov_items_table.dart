import 'package:cofigril_app/models/inventory/lot_package_model.dart';
import 'package:cofigril_app/models/inventory/mov_mode.dart';
import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
import 'package:cofigril_app/models/inventory/warehouse_locations_list_model.dart';
import 'package:cofigril_app/models/mov_item_model.dart';
import 'package:cofigril_app/pages/inventory/screens/generate_mov/generate_mov_items_table.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:flutter/material.dart';

class UpdateMovItemsTable extends StatelessWidget {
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

  // Callbacks de mutación de ítems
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

  const UpdateMovItemsTable({
    super.key,
    required this.movMode,
    required this.items,
    required this.products,
    required this.machines,
    required this.spareParts,
    required this.isInitLoading,
    required this.warehouseId,
    this.restoredStockByPackage,
    this.restoredStockByLot,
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
  });

  @override
  Widget build(BuildContext context) {
    return MovItemsTable(
      movMode: movMode,
      items: items,
      products: products,
      machines: machines,
      spareParts: spareParts,
      isInitLoading: isInitLoading,
      warehouseId: warehouseId,
      restoredStockByPackage: restoredStockByPackage,
      restoredStockByLot: restoredStockByLot,
      onAddItem: onAddItem,
      onRemoveItem: onRemoveItem,
      onProductChanged: onProductChanged,
      onSparePartChanged: onSparePartChanged,
      onMachineChanged: onMachineChanged,
      onLotChanged: onLotChanged,
      onPackageChanged: onPackageChanged,
      onLotPackageSelected: onLotPackageSelected,
      onLoadLots: onLoadLots,
      onLoadPackages: onLoadPackages,
      onItemChanged: onItemChanged,
      voucherTypeSelection: voucherTypeSelection,
      warehouseSelection: warehouseSelection,
      isUpdateMode: true,
    );
  }
}
