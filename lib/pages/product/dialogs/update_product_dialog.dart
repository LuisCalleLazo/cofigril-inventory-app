import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/utils/color_from_hex.dart';
import 'package:cofigril_app/utils/inventory_category.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_color_input.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_text_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateProductDialog extends StatefulWidget {
  final int id;
  final String code;
  final String name;
  final String? description;
  final Color color;
  final int unitMeasureId;
  final String? feature;
  final String? typeProcess;
  final ProductCategoryEnum category;

  const UpdateProductDialog({
    super.key,
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.color,
    required this.unitMeasureId,
    this.feature,
    required this.category,
    this.typeProcess,
  });

  @override
  State<UpdateProductDialog> createState() => _UpdateProductDialogState();
}

class _UpdateProductDialogState extends State<UpdateProductDialog> {
  final _formKey = GlobalKey<FormState>();

  final UnitMeasureService _unitMeasureService = UnitMeasureService();

  final ProductService _productService = ProductService();

  final _codeController = TextEditingController();
  final _nameController = TextEditingController();

  int? _selectedUnitMeasureId;
  String? _selectedFeature;
  String? _selectedDescription;
  String? _selectedTypeProcess;
  Color? _selectedColor;

  List<String> _descriptions = [];
  List<String> _features = [];
  List<CofiDropdownItem> _unitMeasures = [];

  bool _loadingDescriptions = true;
  bool _loadingFeatures = true;
  bool _loadingUnitMeasures = true;

  bool _updating = false;

  @override
  void initState() {
    super.initState();

    // Valores iniciales
    _codeController.text = widget.code;
    _nameController.text = widget.name;
    _selectedTypeProcess = widget.typeProcess;
    _selectedDescription = widget.description;
    _selectedFeature = widget.feature;
    _selectedColor = widget.color;
    _selectedUnitMeasureId = widget.unitMeasureId;

    // Cargas
    _loadUnitMeasures();
    _loadFeatures();
    _loadDescriptions();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadDescriptions() async {
    try {
      final descriptions = await _productService.getDescriptions();

      if (!mounted) return;

      setState(() {
        _descriptions = descriptions;
        _loadingDescriptions = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadingDescriptions = false;
      });
    }
  }

  Future<void> _loadFeatures() async {
    try {
      final features = await _productService.getFeatures();

      if (!mounted) return;

      setState(() {
        _features = features;
        _loadingFeatures = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadingFeatures = false;
      });
    }
  }

  Future<void> _loadUnitMeasures() async {
    try {
      final unitMeasures = await _unitMeasureService.getList();

      if (!mounted) return;

      setState(() {
        _unitMeasures = unitMeasures;
        _loadingUnitMeasures = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadingUnitMeasures = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_selectedColor == null || _selectedUnitMeasureId == null) {
      return;
    }

    setState(() {
      _updating = true;
    });

    try {
      await _productService.update(
        id: widget.id,
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        description: _selectedDescription,
        color: colorToHex(_selectedColor!),
        baseUnitId: _selectedUnitMeasureId!,
        feature: _selectedFeature,
        typeProcess: _selectedTypeProcess,
      );

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _updating = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Widget _spacing() {
    return const SizedBox(height: 16);
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: "Actualizar producto",
      subtitle: "${widget.code} - ${widget.name}",
      showCloseButton: true,
      maxWidth: 400,
      onCancel: () => Navigator.pop(context),
      onConfirm: _updating ? null : _submit,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // CATEGORÍA
              CofiDropdownInput(
                items: inventoryCategory,
                initialValue: widget.category.index,
                prefixIcon: Icons.category_outlined,
                label: 'Selecciona la categoría',
                validator: (v) => v == null ? 'Campo requerido' : null,
                enabled: false,
              ),

              if (widget.category == ProductCategoryEnum.finishedProduct ||
                  widget.category == ProductCategoryEnum.rawMaterial ||
                  widget.category ==
                      ProductCategoryEnum.dyesAndAuxiliaries) ...[
                _spacing(),

                // CÓDIGO
                CofiTextInput(
                  labelText: "Código de producto",
                  prefixIcon: Icons.code,
                  controller: _codeController,
                ),
              ],
              _spacing(),

              // NOMBRE
              CofiTextInput(
                labelText: "Nombre de producto",
                prefixIcon: Icons.description_outlined,
                controller: _nameController,
              ),

              if (widget.category == ProductCategoryEnum.finishedProduct) ...[
                // DESCRIPCIÓN
                _spacing(),

                CofiDropdownTextInput(
                  suggestions: _descriptions,
                  initialValue: _selectedDescription,
                  label: 'Descripción (Opcional)',
                  isLoading: _loadingDescriptions,
                  prefixIcon: Icons.description_outlined,
                  hint: 'Escribe o selecciona...',
                  onChanged: (value) {
                    setState(() {
                      _selectedDescription = value;
                    });
                  },
                ),
              ],

              if (widget.category == ProductCategoryEnum.finishedProduct) ...[
                _spacing(),

                CofiDropdownInput(
                  items: [
                    CofiDropdownItem(label: "SUAVIZADO", id: 1),
                    CofiDropdownItem(label: "TEÑIDO", id: 2),
                    CofiDropdownItem(label: "VAPORIZADO", id: 3),
                  ],
                  initialValue: switch (_selectedTypeProcess) {
                    "SUAVIZADO" => 1,
                    "TEÑIDO" => 2,
                    "VAPORIZADO" => 3,
                    _ => null,
                  },
                  prefixIcon: Icons.category,
                  label: 'Selecciona el tipo proceso',
                  validator: (v) => v == null ? 'Campo requerido' : null,
                  onChanged: (id) {
                    setState(() {
                      _selectedTypeProcess = switch (id) {
                        1 => "SUAVIZADO",
                        2 => "TEÑIDO",
                        3 => "VAPORIZADO",
                        _ => null,
                      };
                    });
                  },
                ),
                // FEATURE
                _spacing(),

                CofiDropdownTextInput(
                  suggestions: _features,
                  initialValue: _selectedFeature,
                  label: 'Título',
                  isLoading: _loadingFeatures,
                  prefixIcon: Icons.featured_play_list_outlined,
                  hint: 'Escribe o selecciona...',
                  onChanged: (value) {
                    setState(() {
                      _selectedFeature = value;
                    });
                  },
                ),
              ],

              // UNIDAD DE MEDIDA
              _spacing(),

              CofiDropdownInput(
                items: _unitMeasures,
                initialValue: _selectedUnitMeasureId,
                prefixIcon: Icons.straighten,
                isLoading: _loadingUnitMeasures,
                label: 'Selecciona una unidad de medida',
                validator: (v) => v == null ? 'Campo requerido' : null,
                onChanged: (id) {
                  setState(() {
                    _selectedUnitMeasureId = id;
                  });
                },
              ),

              // COLOR
              _spacing(),

              CofiColorInput(
                labelText: 'Color principal',
                initialValue: _selectedColor,
                validator: (color) =>
                    color == null ? 'Selecciona un color' : null,
                onChanged: (color) {
                  setState(() {
                    _selectedColor = color;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
