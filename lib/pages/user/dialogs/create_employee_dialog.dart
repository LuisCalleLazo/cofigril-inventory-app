import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_text_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class CreateEmployeeDialog extends StatefulWidget {
  const CreateEmployeeDialog({super.key});

  @override
  State<CreateEmployeeDialog> createState() => _CreateEmployeeDialogState();
}

class _CreateEmployeeDialogState extends State<CreateEmployeeDialog> {
  final EmployeeService _employeeService = EmployeeService();
  final _formKey = GlobalKey<FormState>();

  // Employee fields
  final _positionController = TextEditingController();
  final _departmentController = TextEditingController();
  DateTime _hireDate = DateTime.now();

  // Person fields
  final _firstNameDadController = TextEditingController();
  final _firstNameMomController = TextEditingController();
  final _lastNameDadController = TextEditingController();
  final _lastNameMomController = TextEditingController();
  final _ciController = TextEditingController();
  final _phoneController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  bool _loading = false;
  String? _errorMessage;

  List<String> _positions = [];
  List<String> _departaments = [];
  bool _loadingFeaturesEmployee = true;

  @override
  void dispose() {
    _positionController.dispose();
    _departmentController.dispose();

    _firstNameDadController.dispose();
    _firstNameMomController.dispose();
    _lastNameDadController.dispose();
    _lastNameMomController.dispose();
    _ciController.dispose();
    _phoneController.dispose();
    _telephoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadFeaturesEmployee();
  }

  Future<void> _loadFeaturesEmployee() async {
    if (!mounted) return;

    try {
      final departaments = await _employeeService.getDepartments();
      final positions = await _employeeService.getPositions();
      if (mounted) {
        setState(() {
          _positions = positions;
          _departaments = departaments;
          _loadingFeaturesEmployee = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingFeaturesEmployee = false);
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _hireDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _hireDate) {
      setState(() {
        _hireDate = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (_loading || !(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final personMap = {
        'firstNameDad': _firstNameDadController.text.trim(),
        'firstNameMom': _firstNameMomController.text.trim(),
        'lastNameDad': _lastNameDadController.text.trim(),
        'lastNameMom': _lastNameMomController.text.trim(),
        'ci': _ciController.text.trim(),
        'phone': int.tryParse(_phoneController.text.trim()) ?? 0,
        'telephone': int.tryParse(_telephoneController.text.trim()),
        'email': _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        'address': _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        'country': 'BOL',
        'city': 'LPZ',
      };

      await _employeeService.create(
        position: _positionController.text.trim(),
        hireDate: _hireDate.toUtc().toIso8601String(),
        departament: _departmentController.text.trim(),
        person: personMap,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'No se pudo crear el empleado: $error');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Nuevo Empleado',
      subtitle: 'Ingresa los datos del nuevo empleado.',
      onCancel: _loading ? null : () => Navigator.pop(context),
      barrierDismissible: !_loading,
      showCloseButton: !_loading,
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Creando...' : 'Crear',
      confirmLoading: _loading,
      maxWidth: 800,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Columna Izquierda: Datos del Empleado
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Datos del Empleado',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  CofiDropdownTextInput(
                    suggestions: _positions,
                    label: 'Cargo / Posición',
                    isLoading: _loadingFeaturesEmployee,
                    prefixIcon: Icons.charging_station,
                    hint: 'Escribe o selecciona...',
                    validator: CofiValidators.required,
                    onChanged: (value) {
                      setState(() => _positionController.text = value ?? "");
                    },
                  ),
                  const SizedBox(height: 16),
                  CofiDropdownTextInput(
                    suggestions: _departaments,
                    label: 'Departamento',
                    isLoading: _loadingFeaturesEmployee,
                    prefixIcon: Icons.charging_station,
                    hint: 'Escribe o selecciona...',
                    validator: CofiValidators.required,
                    onChanged: (value) {
                      setState(() => _departmentController.text = value ?? "");
                    },
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () => _selectDate(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha de Contratación',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        "${_hireDate.day}/${_hireDate.month}/${_hireDate.year}",
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 32),
            // Columna Derecha: Datos de Persona
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Datos Personales',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CofiTextInput(
                          labelText: 'Primer Nombre',
                          controller: _firstNameDadController,
                          textInputAction: TextInputAction.next,
                          validator: CofiValidators.required,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CofiTextInput(
                          labelText: 'Segundo Nombre',
                          controller: _firstNameMomController,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CofiTextInput(
                          labelText: 'Apellido Paterno',
                          controller: _lastNameDadController,
                          textInputAction: TextInputAction.next,
                          validator: CofiValidators.required,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CofiTextInput(
                          labelText: 'Apellido Materno',
                          controller: _lastNameMomController,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CofiTextInput(
                    labelText: 'Carnet de Identidad (CI)',
                    controller: _ciController,
                    textInputAction: TextInputAction.next,
                    validator: CofiValidators.required,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CofiTextInput(
                          labelText: 'Celular',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          validator: CofiValidators.required,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CofiTextInput(
                          labelText: 'Teléfono Fijo',
                          controller: _telephoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CofiTextInput(
                    labelText: 'Correo Electrónico',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (val) => val != null && val.isNotEmpty
                        ? CofiValidators.email(val)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  CofiTextInput(
                    labelText: 'Dirección',
                    controller: _addressController,
                    textInputAction: TextInputAction.done,
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
