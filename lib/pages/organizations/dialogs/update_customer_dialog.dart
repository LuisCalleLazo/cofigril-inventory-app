import 'package:cofigril_app/models/business/customer_model.dart';
import 'package:cofigril_app/models/dropdown_option_model.dart';
import 'package:cofigril_app/services/business/customer_service.dart';
import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateCustomerDialog extends StatefulWidget {
  final CustomerModel customer;
  final VoidCallback? onUpdated;

  const UpdateCustomerDialog({
    super.key,
    required this.customer,
    this.onUpdated,
  });

  @override
  State<UpdateCustomerDialog> createState() => _UpdateCustomerDialogState();
}

class _UpdateCustomerDialogState extends State<UpdateCustomerDialog> {
  final CustomerService _customerService = CustomerService();
  final EmployeeService _employeeService = EmployeeService();
  final _formKey = GlobalKey<FormState>();

  // Customer fields
  late final TextEditingController _customerCodeController;
  late final TextEditingController _nameController;
  late final TextEditingController _taxNumberController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _observationController;
  int? _selectedSalesPersonId;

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

  List<DropdownOptionModel> _employees = [];
  bool _isLoadingEmployees = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _customerCodeController = TextEditingController(
      text: widget.customer.customerCode,
    );
    _nameController = TextEditingController(text: widget.customer.name);
    _taxNumberController = TextEditingController(
      text: widget.customer.taxNumber,
    );
    _descriptionController = TextEditingController(
      text: widget.customer.description,
    );
    _observationController = TextEditingController(
      text: widget.customer.observation,
    );

    _selectedSalesPersonId = widget.customer.salesPerson?.id;

    _firstNameDadController = TextEditingController(
      text: widget.customer.person.firstNameDad,
    );
    _firstNameMomController = TextEditingController(
      text: widget.customer.person.firstNameMom,
    );
    _lastNameDadController = TextEditingController(
      text: widget.customer.person.lastNameDad,
    );
    _lastNameMomController = TextEditingController(
      text: widget.customer.person.lastNameMom,
    );
    _ciController = TextEditingController(text: widget.customer.person.ci);
    _phoneController = TextEditingController(
      text: widget.customer.person.phone.toString(),
    );
    _telephoneController = TextEditingController(
      text: widget.customer.person.telephone?.toString(),
    );
    _emailController = TextEditingController(
      text: widget.customer.person.email,
    );
    _addressController = TextEditingController(
      text: widget.customer.person.address,
    );

    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    try {
      final data = await _employeeService.getList();
      setState(() {
        _employees = data;
        _isLoadingEmployees = false;
      });
    } catch (e) {
      setState(() => _isLoadingEmployees = false);
    }
  }

  @override
  void dispose() {
    _customerCodeController.dispose();
    _nameController.dispose();
    _taxNumberController.dispose();
    _descriptionController.dispose();
    _observationController.dispose();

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

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedSalesPersonId == null) return;

    setState(() => _loading = true);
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
        'country': widget.customer.person.country,
        'city': widget.customer.person.city,
      };

      await _customerService.update(
        id: widget.customer.id,
        customerCode: _customerCodeController.text.trim(),
        name: _nameController.text.trim(),
        taxNumber: _taxNumberController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        observation: _observationController.text.trim().isEmpty
            ? null
            : _observationController.text.trim(),
        salesPersonId: _selectedSalesPersonId!,
        organizationId: null,
        person: personMap,
      );
      widget.onUpdated?.call();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Editar Cliente',
      subtitle: 'Actualiza los datos del cliente.',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Actualizar',
      maxWidth: 800,
      child: Form(
        key: _formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Datos del Cliente',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  CofiTextInput(
                    labelText: 'Nombre Comercial / Razón Social',
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    validator: CofiValidators.required,
                  ),
                  const SizedBox(height: 16),
                  CofiTextInput(
                    labelText: 'Código de Cliente (Opcional)',
                    controller: _customerCodeController,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  CofiTextInput(
                    labelText: 'NIT / Nro. de Impuesto',
                    controller: _taxNumberController,
                    textInputAction: TextInputAction.next,
                    validator: CofiValidators.required,
                  ),
                  const SizedBox(height: 16),
                  CofiTextInput(
                    labelText: 'Descripción',
                    controller: _descriptionController,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  CofiTextInput(
                    labelText: 'Observaciones',
                    controller: _observationController,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  CofiDropdownInput(
                    label: 'Vendedor Asignado',
                    hint: 'Seleccione un empleado',
                    initialValue: _selectedSalesPersonId,
                    isLoading: _isLoadingEmployees,
                    items: _employees
                        .map((e) => CofiDropdownItem(id: e.id, label: e.name))
                        .toList(),
                    validator: (val) => val == null ? 'Requerido' : null,
                    onChanged: (val) =>
                        setState(() => _selectedSalesPersonId = val),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 32),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Datos de Contacto (Persona)',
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
                          validator: CofiValidators.required,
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
                          validator: CofiValidators.required,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
