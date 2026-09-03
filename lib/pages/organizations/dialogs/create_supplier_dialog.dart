import 'package:cofigril_app/services/business/supplier_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_rating_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class CreateSupplierDialog extends StatefulWidget {
  final VoidCallback? onCreated;

  const CreateSupplierDialog({super.key, this.onCreated});

  @override
  State<CreateSupplierDialog> createState() => _CreateSupplierDialogState();
}

class _CreateSupplierDialogState extends State<CreateSupplierDialog> {
  final SupplierService _supplierService = SupplierService();
  final _formKey = GlobalKey<FormState>();

  // Supplier fields
  final _supplierCodeController = TextEditingController();
  final _abbreviationController = TextEditingController();
  final _nameController = TextEditingController();
  final _observationController = TextEditingController();
  double _rating = 5;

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

  @override
  void dispose() {
    _supplierCodeController.dispose();
    _abbreviationController.dispose();
    _nameController.dispose();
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
        'country': 'BOL',
        'city': 'LPZ',
      };

      await _supplierService.create(
        abbreviation: _abbreviationController.text.trim(),
        supplierCode: _supplierCodeController.text.trim().isEmpty
            ? null
            : _supplierCodeController.text.trim(),
        name: _nameController.text.trim(),
        observation: _observationController.text.trim().isEmpty
            ? null
            : _observationController.text.trim(),
        rating: _rating,
        person: personMap,
      );
      widget.onCreated?.call();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Nuevo Proveedor',
      subtitle: 'Ingresa los datos del nuevo proveedor.',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Crear',
      maxWidth: 800,
      child: Form(
        key: _formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Columna Izquierda: Datos del Proveedor
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Datos del Proveedor',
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
                    labelText: 'Abreviatura',
                    controller: _abbreviationController,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  CofiTextInput(
                    labelText: 'Código de Proveedor (Opcional)',
                    controller: _supplierCodeController,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  CofiTextInput(
                    labelText: 'Observaciones',
                    controller: _observationController,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  CofiRatingInput(
                    label: 'Calificación',
                    value: _rating,
                    onChanged: (v) => setState(() => _rating = v),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
