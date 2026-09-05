import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/utils/color_from_hex.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_color_input.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_text_input.dart';
import 'package:cofigril_app/widgets/input/cofi_multi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class CreateProductDialog extends StatefulWidget {
  const CreateProductDialog({super.key});

  @override
  State<CreateProductDialog> createState() => _CreateProductDialogState();
}

class _CreateProductDialogState extends State<CreateProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final UnitMeasureService _unitMeasureService = UnitMeasureService();
  final ProductService _productService = ProductService();
  final WarehouseLocationService _warehouseService = WarehouseLocationService();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();

  int? _selectedUnitMeasureId;
  String? _selectedFeature;
  String? _selectedDescription;
  Color? _selectedColor;
  Set<int>? _selectedWarehouses;

  List<CofiDropdownItem> _unitMeasures = [];
  bool _loadingFeatures = true;
  List<String> _features = [];
  List<String> _descriptions = [];
  bool _loadingDescriptions = true;
  bool _loadingUnitMeasures = true;
  List<CofiDropdownItem> _warehouses = [];
  bool _loadingWarehouses = true;

  @override
  void initState() {
    super.initState();
    _loadUnitMeasures();
    _loadFeatures();
    _loadWarehouses();
    _loadDescriptions();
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

  Future<void> _loadDescriptions() async {
    if (!mounted) return;

    try {
      final descriptions = await _productService.getDescriptions();
      if (mounted) {
        setState(() {
          _descriptions = descriptions;
          _loadingDescriptions = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingDescriptions = false);
      }
    }
  }

  Future<void> _loadFeatures() async {
    if (!mounted) return;

    try {
      final features = await _productService.getFeatures();
      if (mounted) {
        setState(() {
          _features = features;
          _loadingFeatures = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingFeatures = false);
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
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedColor != null && _selectedUnitMeasureId != null) {
        List<int> warehouseIds = _selectedWarehouses?.toList() ?? [];
        await _productService.create(
          code: _codeController.text.trim(),
          name: _nameController.text.trim(),
          description: _selectedDescription,
          color: colorToHex(_selectedColor!),
          baseUnitId: _selectedUnitMeasureId!,
          feature: _selectedFeature,
          warehouses: warehouseIds,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: "Crear producto",
      subtitle: "Nuevo producto para el inventario",
      showCloseButton: true,
      maxWidth: 700,
      onCancel: () => Navigator.pop(context),
      onConfirm: () {
        _submit();
        Navigator.pop(context);
      },
      child: Form(
        key: _formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  CofiTextInput(
                    labelText: "Codigo de producto",
                    prefixIcon: Icons.code,
                    controller: _codeController,
                  ),
                  const SizedBox(height: 16),
                  CofiTextInput(
                    labelText: "Nombre de producto",
                    prefixIcon: Icons.description_sharp,
                    controller: _nameController,
                  ),
                  const SizedBox(height: 16),
                  CofiDropdownTextInput(
                    suggestions: _descriptions,
                    label: 'Descripcion (Opcional)',
                    isLoading: _loadingDescriptions,
                    prefixIcon: Icons.description,
                    hint: 'Escribe o selecciona...',
                    onChanged: (value) {
                      setState(() => _selectedDescription = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  CofiDropdownTextInput(
                    suggestions: _features,
                    label: 'Titulo',
                    isLoading: _loadingFeatures,
                    prefixIcon: Icons.featured_play_list,
                    hint: 'Escribe o selecciona...',
                    onChanged: (value) {
                      setState(() => _selectedFeature = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  CofiDropdownInput(
                    items: _unitMeasures,
                    prefixIcon: Icons.build,
                    isLoading: _loadingUnitMeasures,
                    label: 'Selecciona una unidad de medida',
                    validator: (v) => v == null ? 'Campo requerido' : null,
                    onChanged: (id) {
                      setState(() => _selectedUnitMeasureId = id);
                    },
                  ),
                  const SizedBox(height: 16),
                  CofiColorInput(
                    labelText: 'Color principal',
                    validator: (color) =>
                        color == null ? 'Selecciona un color' : null,
                    onChanged: (color) => _selectedColor = color,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: CofiMultiDropdownInput(
                items: _warehouses,
                label: 'Almacenes',
                isLoading: _loadingWarehouses,
                selectedListHeight: 300,
                onChanged: (selecteds) {
                  _selectedWarehouses = selecteds;
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
