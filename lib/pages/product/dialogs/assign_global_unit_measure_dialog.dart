import 'package:cofigril_app/services/inventory/product_unit_service.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class AssignGlobalUnitMeasureDialog extends StatefulWidget {
  const AssignGlobalUnitMeasureDialog({super.key});

  @override
  State<AssignGlobalUnitMeasureDialog> createState() =>
      _AssignGlobalUnitMeasureDialogState();
}

class _AssignGlobalUnitMeasureDialogState
    extends State<AssignGlobalUnitMeasureDialog> {
  final _formKey = GlobalKey<FormState>();
  final UnitMeasureService _unitMeasureService = UnitMeasureService();
  final ProductUnitService _productUnitService = ProductUnitService();
  final WarehouseLocationService _warehouseService = WarehouseLocationService();
  final _factorController = TextEditingController();

  int? _selectedFromUnitMeasureId;
  int? _selectedToUnitMeasureId;
  int? _selectedWarehouseId;

  List<CofiDropdownItem> _unitMeasures = [];
  bool _loadingUnitMeasures = true;

  List<CofiDropdownItem> _warehouses = [];
  bool _loadingWarehouses = true;

  @override
  void initState() {
    super.initState();
    _loadUnitMeasures();
    _loadWarehouses();
  }

  Future<void> _loadWarehouses() async {
    if (!mounted) return;

    try {
      final warehouses = await _warehouseService.getList();
      if (mounted) {
        setState(() {
          _warehouses = warehouses;
          _loadingWarehouses = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingWarehouses = false);
      }
    }
  }

  Future<void> _loadUnitMeasures() async {
    if (!mounted) return;

    try {
      final unitMeasures = await _unitMeasureService.getList();

      if (mounted) {
        setState(() {
          _unitMeasures = unitMeasures;
          _loadingUnitMeasures = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingUnitMeasures = false);
      }
    }
  }

  void _submit() async {
    if ((_formKey.currentState?.validate() ?? false) &&
        _selectedFromUnitMeasureId != null &&
        _selectedToUnitMeasureId != null) {
      await _productUnitService.createGeneral(
        fromUnitMeasureId: _selectedFromUnitMeasureId ?? 0,
        toUnitMeasureId: _selectedToUnitMeasureId ?? 0,
        factorToBase: double.parse(_factorController.text),
        warehouseId: _selectedWarehouseId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: "Asignar unidad de medida",
      subtitle: "Asignar de manera global las equivalencias, o por almacen",
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: () {
        _submit();
        Navigator.pop(context);
      },
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Sección: Filtro por almacén ---
            Text(
              'Filtrar por almacén',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Opcional. Si no seleccionas ninguno, la equivalencia se aplicará de forma global.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
            const SizedBox(height: 12),
            CofiDropdownInput(
              items: _warehouses,
              prefixIcon: Icons.warehouse,
              isLoading: _loadingWarehouses,
              label: 'Selecciona un almacen (Opcional)',
              onChanged: (id) {
                setState(() => _selectedWarehouseId = id);
              },
            ),

            const SizedBox(height: 25),
            const Divider(),
            const SizedBox(height: 16),

            // --- Sección: Transformación de unidades ---
            Text(
              'Transformación de unidad',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            CofiDropdownInput(
              items: _unitMeasures,
              prefixIcon: Icons.build,
              isLoading: _loadingUnitMeasures,
              label: 'Selecciona una unidad de medida',
              validator: (v) => v == null ? 'Campo requerido' : null,
              onChanged: (id) {
                setState(() => _selectedFromUnitMeasureId = id);
              },
            ),
            const SizedBox(height: 25),
            CofiDropdownInput(
              items: _unitMeasures,
              prefixIcon: Icons.build,
              isLoading: _loadingUnitMeasures,
              label: 'Selecciona una unidad de medida',
              validator: (v) => v == null ? 'Campo requerido' : null,
              onChanged: (id) {
                setState(() => _selectedToUnitMeasureId = id);
              },
            ),
            const SizedBox(height: 25),
            CofiTextInput(
              prefixIcon: Icons.straighten,
              keyboardType: TextInputType.number,
              labelText: "Valor convertido",
              controller: _factorController,
            ),
          ],
        ),
      ),
    );
  }
}
