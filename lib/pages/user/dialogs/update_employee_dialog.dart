import 'package:cofigril_app/models/business/employee_model.dart';
import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_text_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateEmployeeDialog extends StatefulWidget {
  final EmployeeModel employee;
  final VoidCallback? onUpdated;

  const UpdateEmployeeDialog({
    super.key,
    required this.employee,
    this.onUpdated,
  });

  @override
  State<UpdateEmployeeDialog> createState() => _UpdateEmployeeDialogState();
}

class _UpdateEmployeeDialogState extends State<UpdateEmployeeDialog> {
  final EmployeeService _employeeService = EmployeeService();
  final _formKey = GlobalKey<FormState>();

  // Employee fields
  late final TextEditingController _positionController;
  late final TextEditingController _departmentController;
  late DateTime _hireDate;

  // Person fields
  late final TextEditingController _firstNameDadController;
  late final TextEditingController _firstNameMomController;
  late final TextEditingController _lastNameDadController;
  late final TextEditingController _lastNameMomController;
  late final TextEditingController _ciController;
  late final TextEditingController _phoneController;
  late final TextEditingController _telephoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;

  bool _loading = false;
  String? _errorMessage;

  List<String> _positions = [];
  List<String> _departaments = [];
  bool _loadingFeaturesEmployee = true;

  @override
  void initState() {
    super.initState();
    _positionController = TextEditingController(text: widget.employee.position);
    _departmentController = TextEditingController(
      text: widget.employee.departament,
    );
    _hireDate = widget.employee.hireDate;

    _firstNameDadController = TextEditingController(
      text: widget.employee.person.firstNameDad,
    );
    _firstNameMomController = TextEditingController(
      text: widget.employee.person.firstNameMom,
    );
    _lastNameDadController = TextEditingController(
      text: widget.employee.person.lastNameDad,
    );
    _lastNameMomController = TextEditingController(
      text: widget.employee.person.lastNameMom,
    );
    _ciController = TextEditingController(text: widget.employee.person.ci);
    _phoneController = TextEditingController(
      text: widget.employee.person.phone.toString(),
    );
    _telephoneController = TextEditingController(
      text: widget.employee.person.telephone?.toString(),
    );
    _emailController = TextEditingController(
      text: widget.employee.person.email,
    );
    _addressController = TextEditingController(
      text: widget.employee.person.address,
    );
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
        'country': widget.employee.person.country,
        'city': widget.employee.person.city,
      };

      await _employeeService.update(
        id: widget.employee.id,
        position: _positionController.text.trim(),
        hireDate: _hireDate.toUtc(),
        departament: _departmentController.text.trim(),
        person: personMap,
      );
      widget.onUpdated?.call();
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(
          () => _errorMessage = 'No se pudo actualizar el empleado: $error',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Editar Empleado',
      subtitle: 'Actualiza los datos del empleado.',
      showCloseButton: !_loading,
      barrierDismissible: !_loading,
      onCancel: _loading ? null : () => Navigator.pop(context, false),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Actualizar',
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
                    initialValue: _positionController.text,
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
                    initialValue: _departmentController.text,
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
