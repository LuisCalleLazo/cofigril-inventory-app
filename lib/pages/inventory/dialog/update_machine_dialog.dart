import 'package:cofigril_app/models/inventory/machine_model.dart';
import 'package:cofigril_app/services/inventory/machine_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_text_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateMachineDialog extends StatefulWidget {
  final MachineModel machine;

  const UpdateMachineDialog({super.key, required this.machine});

  @override
  State<UpdateMachineDialog> createState() => _UpdateMachineDialogState();
}

class _UpdateMachineDialogState extends State<UpdateMachineDialog> {
  final _formKey = GlobalKey<FormState>();
  final MachineService _machineService = MachineService();

  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _serialNumberController = TextEditingController();
  final _acquisitionDateController = TextEditingController();
  final _decommissionDateController = TextEditingController();

  DateTime? _acquisitionDate;
  DateTime? _decommissionDate;
  bool _updating = false;
  bool _isLoading = true;
  String? _selectedBrand;
  String? _selectedModel;
  List<String> _brands = [];
  List<String> _models = [];

  @override
  void initState() {
    super.initState();

    // Inicializar con los valores de la máquina
    _codeController.text = widget.machine.code;
    _nameController.text = widget.machine.name;
    _descriptionController.text = widget.machine.description;
    _serialNumberController.text = widget.machine.serialNumber ?? '';

    _acquisitionDate = widget.machine.acquisitionDate;
    _decommissionDate = widget.machine.decommissionDate;

    if (_acquisitionDate != null) {
      _acquisitionDateController.text = _acquisitionDate!
          .toLocal()
          .toString()
          .split(' ')[0];
    }

    if (_decommissionDate != null) {
      _decommissionDateController.text = _decommissionDate!
          .toLocal()
          .toString()
          .split(' ')[0];
    }
    _loadMachineFeatures();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _serialNumberController.dispose();
    _acquisitionDateController.dispose();
    _decommissionDateController.dispose();
    super.dispose();
  }

  Future<void> _loadMachineFeatures() async {
    try {
      final brands = await _machineService.getBrands();
      final models = await _machineService.getModels();

      if (!mounted) return;

      setState(() {
        _brands = brands;
        _models = models;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate(
    TextEditingController controller,
    DateTime? currentDate,
    bool isAcquisition,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDate ?? now,
      firstDate: DateTime(now.year - 100),
      lastDate: DateTime(now.year + 10),
    );

    if (picked != null) {
      setState(() {
        if (isAcquisition) {
          _acquisitionDate = picked;
        } else {
          _decommissionDate = picked;
        }
        controller.text = picked.toLocal().toString().split(' ')[0];
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _updating = true;
    });

    try {
      await _machineService.update(
        id: widget.machine.id,
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        brand: _selectedBrand,
        model: _selectedModel,
        serialNumber: _serialNumberController.text.trim().isEmpty
            ? null
            : _serialNumberController.text.trim(),
        acquisitionDate: _acquisitionDate,
        decommissionDate: _decommissionDate,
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
      title: "Actualizar máquina",
      subtitle: "${widget.machine.code} - ${widget.machine.name}",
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
              // CÓDIGO
              CofiTextInput(
                labelText: "Código de máquina",
                prefixIcon: Icons.code,
                controller: _codeController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Campo requerido';
                  }
                  return null;
                },
              ),

              _spacing(),

              // NOMBRE
              CofiTextInput(
                labelText: "Nombre de máquina",
                prefixIcon: Icons.description_sharp,
                controller: _nameController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Campo requerido';
                  }
                  return null;
                },
              ),

              _spacing(),

              // DESCRIPCIÓN
              CofiTextInput(
                labelText: "Descripción",
                prefixIcon: Icons.description,
                controller: _descriptionController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Campo requerido';
                  }
                  return null;
                },
              ),

              _spacing(),

              // MARCA
              CofiDropdownTextInput(
                suggestions: _brands,
                label: 'Marca (Opcional)',
                isLoading: _isLoading,
                initialValue: widget.machine.brand,
                prefixIcon: Icons.branding_watermark,
                hint: 'Escribe o selecciona...',
                onChanged: (value) {
                  setState(() {
                    _selectedBrand = value;
                  });
                },
              ),

              _spacing(),

              // MODELO
              CofiDropdownTextInput(
                suggestions: _models,
                label: 'Modelo (Opcional)',
                isLoading: _isLoading,
                initialValue: widget.machine.model,
                prefixIcon: Icons.branding_watermark,
                hint: 'Escribe o selecciona...',
                onChanged: (value) {
                  setState(() {
                    _selectedModel = value;
                  });
                },
              ),
              _spacing(),

              // NÚMERO DE SERIE
              CofiTextInput(
                labelText: "Número de serie (Opcional)",
                prefixIcon: Icons.confirmation_number,
                controller: _serialNumberController,
              ),

              _spacing(),

              // FECHA DE ADQUISICIÓN
              CofiTextInput(
                labelText: "Fecha de adquisición (Opcional)",
                prefixIcon: Icons.calendar_today,
                controller: _acquisitionDateController,
                readOnly: true,
                onTap: () => _selectDate(
                  _acquisitionDateController,
                  _acquisitionDate,
                  true,
                ),
                suffixIcon: Icons.calendar_today,
              ),

              _spacing(),

              // FECHA DE BAJA
              CofiTextInput(
                labelText: "Fecha de baja (Opcional)",
                prefixIcon: Icons.calendar_today,
                controller: _decommissionDateController,
                readOnly: true,
                onTap: () => _selectDate(
                  _decommissionDateController,
                  _decommissionDate,
                  false,
                ),
                suffixIcon: Icons.calendar_today,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
