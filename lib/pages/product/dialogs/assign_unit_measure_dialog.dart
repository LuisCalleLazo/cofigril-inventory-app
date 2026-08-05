import 'package:cofigril_app/models/inventory/product_unit_model.dart';
import 'package:cofigril_app/models/inventory/unit_measure_model.dart';
import 'package:cofigril_app/services/inventory/product_unit_service.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/widgets/card/product_unit_card.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class AssignUnitMeasureDialog extends StatefulWidget {
  final int productId;
  final String product;
  final UnitMeasureModel unitBase;
  const AssignUnitMeasureDialog({
    super.key,
    required this.productId,
    required this.unitBase,
    required this.product,
  });

  @override
  State<AssignUnitMeasureDialog> createState() =>
      _AssignUnitMeasureDialogState();
}

class _AssignUnitMeasureDialogState extends State<AssignUnitMeasureDialog> {
  final _formKey = GlobalKey<FormState>();
  final UnitMeasureService _unitMeasureService = UnitMeasureService();
  final ProductUnitService _productUnitService = ProductUnitService();
  final _factorController = TextEditingController();

  int? _selectedUnitMeasureId;

  List<CofiDropdownItem> _unitMeasures = [];
  List<CofiDropdownItem> _filteredUnitMeasures = [];
  bool _loadingUnitMeasures = true;
  List<ProductUnitModel> _productUnits = [];
  bool _loadingProductUnits = true;

  @override
  void initState() {
    super.initState();
    _loadProductUnits();
    _loadUnitMeasures();
  }

  void _filterUnitMeasures() {
    // Obtener los IDs de las unidades de medida que ya están asignadas
    final List<int> assignedUnitMeasureIds = [
      // Añadir la unidad base
      widget.unitBase.id,
      // Añadir las unidades de medida ya asignadas
      ..._productUnits.map((unit) => unit.unitMeasureId),
    ];

    setState(() {
      _filteredUnitMeasures = _unitMeasures
          .where((item) => !assignedUnitMeasureIds.contains(item.id))
          .toList();
    });
  }

  Future<void> _loadProductUnits() async {
    if (!mounted) return;

    try {
      final productUnits = await _productUnitService.getByProduct(
        widget.productId,
      );

      if (mounted) {
        setState(() {
          _productUnits = productUnits;
          _loadingProductUnits = false;
        });
        _filterUnitMeasures();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingProductUnits = false);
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

        if (!_loadingProductUnits) {
          _filterUnitMeasures();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingUnitMeasures = false);
      }
    }
  }

  Future<void> _deleteProductUnit(ProductUnitModel unit) async {
    try {
      await _productUnitService.delete(unit.id);
      if (mounted) {
        setState(() {
          _productUnits.removeWhere((u) => u.id == unit.id);
        });
        _filterUnitMeasures();
      }
    } catch (e) {
      // TODO: mostrar snackbar/error
    }
  }

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final created = await _productUnitService.create(
        productId: widget.productId,
        unitMeasureId: _selectedUnitMeasureId!,
        factorToBase: double.parse(_factorController.text),
      );
      if (mounted) {
        setState(() => _productUnits.add(created));
      }
    }
  }

  void _clearForm() {
    setState(() {
      _selectedUnitMeasureId = null;
      _factorController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: "Asignar unidad de medida",
      subtitle: "Asigna la equivalencia del producto: ${widget.product}",
      maxWidth: 700,

      showCloseButton: true,
      onCancel: () {
        _clearForm();
        Navigator.pop(context);
      },
      onConfirm: () {
        if (_formKey.currentState?.validate() ?? false) {
          _submit();
          _clearForm();
          Navigator.pop(context);
        }
      },
      child: Form(
        key: _formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  CofiDropdownInput(
                    items: [
                      CofiDropdownItem(
                        id: 1,
                        label:
                            '${widget.unitBase.name} - ${widget.unitBase.abbreviation}',
                      ),
                    ],
                    prefixIcon: Icons.build,
                    label: 'Unidad de medida base',
                    initialValue: 1,
                    enabled: false,
                  ),
                  const SizedBox(height: 25),
                  CofiDropdownInput(
                    items: _filteredUnitMeasures,
                    prefixIcon: Icons.build,
                    isLoading: _loadingUnitMeasures,
                    label: 'Selecciona una unidad de medida',
                    validator: (v) => v == null ? 'Campo requerido' : null,
                    onChanged: (id) {
                      setState(() => _selectedUnitMeasureId = id);
                    },
                  ),
                  const SizedBox(height: 25),
                  CofiTextInput(
                    prefixIcon: Icons.straighten,
                    keyboardType: TextInputType.number,
                    labelText: "Equivalencia",
                    controller: _factorController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Campo requerido';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Ingresa un número válido';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 25),
            Expanded(
              child: _loadingProductUnits
                  ? const Center(child: CircularProgressIndicator())
                  : _productUnits.isEmpty
                  ? const Center(child: Text('Sin unidades asignadas'))
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: _productUnits.length,
                      itemBuilder: (context, index) {
                        final unit = _productUnits[index];
                        return ProductUnitCard(
                          productUnit: unit,
                          onDelete: () => _deleteProductUnit(unit),
                          unitBase: widget.unitBase.abbreviation,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
