import 'package:cofigril_app/models/business/supplier_model.dart';
import 'package:cofigril_app/services/business/supplier_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_rating_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateSupplierDialog extends StatefulWidget {
  final SupplierModel supplier;
  final VoidCallback? onUpdated;

  const UpdateSupplierDialog({
    super.key,
    required this.supplier,
    this.onUpdated,
  });

  @override
  State<UpdateSupplierDialog> createState() => _UpdateSupplierDialogState();
}

class _UpdateSupplierDialogState extends State<UpdateSupplierDialog> {
  final SupplierService _supplierService = SupplierService();
  final _formKey = GlobalKey<FormState>();

  late final _supplierCodeController = TextEditingController(
    text: widget.supplier.supplierCode,
  );
  late final _nameController = TextEditingController(
    text: widget.supplier.name,
  );
  late final _abbreviationController = TextEditingController(
    text: widget.supplier.abbreviation,
  );
  late final _observationController = TextEditingController(
    text: widget.supplier.observation ?? '',
  );
  late double _rating = widget.supplier.rating;

  late final _firstNameDadController = TextEditingController(
    text: widget.supplier.person.firstNameDad,
  );
  late final _firstNameMomController = TextEditingController(
    text: widget.supplier.person.firstNameMom,
  );
  late final _lastNameDadController = TextEditingController(
    text: widget.supplier.person.lastNameDad,
  );
  late final _lastNameMomController = TextEditingController(
    text: widget.supplier.person.lastNameMom,
  );
  late final _ciController = TextEditingController(
    text: widget.supplier.person.ci,
  );
  late final _phoneController = TextEditingController(
    text: widget.supplier.person.phone.toString(),
  );
  late final _telephoneController = TextEditingController(
    text: widget.supplier.person.telephone?.toString() ?? '',
  );
  late final _emailController = TextEditingController(
    text: widget.supplier.person.email ?? '',
  );
  late final _addressController = TextEditingController(
    text: widget.supplier.person.address ?? '',
  );

  bool _loading = false;

  @override
  void dispose() {
    _supplierCodeController.dispose();
    _nameController.dispose();
    _observationController.dispose();
    _abbreviationController.dispose();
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
        'abbreviation': _abbreviationController.text.trim(),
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

      await _supplierService.update(
        id: widget.supplier.id,
        abbreviation: _abbreviationController.text.trim(),
        supplierCode: _supplierCodeController.text.trim(),
        name: _nameController.text.trim(),
        observation: _observationController.text.trim().isEmpty
            ? null
            : _observationController.text.trim(),
        rating: _rating,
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
      title: 'Editar Proveedor',
      subtitle: 'Actualiza los datos del proveedor.',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Guardar',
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
                    labelText: 'Código de Proveedor',
                    controller: _supplierCodeController,
                    textInputAction: TextInputAction.next,
                    validator: CofiValidators.required,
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
