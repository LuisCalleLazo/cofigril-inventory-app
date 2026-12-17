import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/utils/color_from_hex.dart';
import 'package:cofigril_app/utils/inventory_category.dart';
import 'package:cofigril_app/utils/stock_alert_helper.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_color_input.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_text_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CreateProductDialog extends StatefulWidget {
  const CreateProductDialog({super.key});

  @override
  State<CreateProductDialog> createState() => _CreateProductDialogState();
}

class _CreateProductDialogState extends State<CreateProductDialog> {
  final _formKey = GlobalKey<FormState>();

  final UnitMeasureService _unitMeasureService = UnitMeasureService();
  final ProductService _productService = ProductService();

  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _stockAlertController = TextEditingController();

  int? _selectedUnitMeasureId;
  String? _selectedFeature;
  String? _selectedDescription;
  Color? _selectedColor;
  int? _selectedCategory;

  List<CofiDropdownItem> _unitMeasures = [];

  bool _loadingFeatures = true;
  bool _loadingDescriptions = true;
  bool _loadingUnitMeasures = true;
  bool _creating = false;

  List<String> _features = [];
  List<String> _descriptions = [];

  @override
  void initState() {
    super.initState();

    _loadUnitMeasures();
    _loadFeatures();
    _loadDescriptions();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _stockAlertController.dispose();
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

    if (_selectedUnitMeasureId == null) {
      return;
    }

    if (_selectedCategory == null) {
      return;
    }

    if (_selectedColor == null) {
      return;
    }

    setState(() {
      _creating = true;
    });

    try {
      final warehouseIds = <int>[];

      await _productService.create(
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        description: _selectedDescription,
        color: colorToHex(_selectedColor!),
        baseUnitId: _selectedUnitMeasureId!,
        feature: _selectedFeature,
        warehouses: warehouseIds,
        stockAlert: StockAlertHelper.parse(_stockAlertController.text),
        category: _selectedCategory!,
      );

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _creating = false;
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
      title: "Crear producto",
      subtitle: "Nuevo producto para el inventario",
      showCloseButton: true,
      maxWidth: 400,
      onCancel: () => Navigator.pop(context),
      onConfirm: _creating ? null : _submit,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CofiDropdownInput(
                items: inventoryCategory,
                prefixIcon: Icons.build,
                label: 'Selecciona la categoría',
                validator: (v) => v == null ? 'Campo requerido' : null,
                onChanged: (id) {
                  setState(() {
                    _selectedCategory = id;
                    if (id != 0) {
                      _selectedDescription = null;
                      _selectedFeature = null;
                    }
                  });
                },
              ),

              _spacing(),

              // CÓDIGO
              if (_selectedCategory == 0 ||
                  _selectedCategory == 1 ||
                  _selectedCategory == 4) ...[
                CofiTextInput(
                  labelText: "Código de producto",
                  prefixIcon: Icons.code,
                  controller: _codeController,
                ),
                _spacing(),
              ],

              // NOMBRE
              CofiTextInput(
                labelText: "Nombre de producto",
                prefixIcon: Icons.description_sharp,
                controller: _nameController,
              ),

              // DESCRIPCIÓN
              if (_selectedCategory == 0) ...[
                _spacing(),

                CofiDropdownTextInput(
                  suggestions: _descriptions,
                  label: 'Descripción (Opcional)',
                  isLoading: _loadingDescriptions,
                  prefixIcon: Icons.description,
                  hint: 'Escribe o selecciona...',
                  onChanged: (value) {
                    setState(() {
                      _selectedDescription = value;
                    });
                  },
                ),
              ],

              // FEATURE / TÍTULO
              if (_selectedCategory == 0) ...[
                _spacing(),
                CofiDropdownTextInput(
                  suggestions: _features,
                  label: 'Título',
                  isLoading: _loadingFeatures,
                  prefixIcon: Icons.featured_play_list,
                  hint: 'Escribe o selecciona...',
                  onChanged: (value) {
                    setState(() {
                      _selectedFeature = value;
                    });
                  },
                ),
              ],

              _spacing(),

              // UNIDAD DE MEDIDA
              CofiDropdownInput(
                items: _unitMeasures,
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

              // STOCK DE ALERTA
              _spacing(),

              CofiTextInput(
                labelText: "Stock de alerta (Opcional)",
                hintText: "Avisar cuando el stock llegue a...",
                prefixIcon: Icons.notification_important_outlined,
                controller: _stockAlertController,
                upperCase: false,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                validator: StockAlertHelper.validate,
              ),

              _spacing(),

              // COLOR
              CofiColorInput(
                labelText: 'Color principal',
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
