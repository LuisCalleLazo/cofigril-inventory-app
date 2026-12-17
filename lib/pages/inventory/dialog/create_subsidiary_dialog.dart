import 'package:cofigril_app/services/inventory/subsidiary_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/utils/constants.dart';
import 'package:cofigril_app/utils/location_helper.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class CreateSubsidiaryDialog extends StatefulWidget {
  final VoidCallback? onCreated;

  const CreateSubsidiaryDialog({super.key, this.onCreated});

  @override
  State<CreateSubsidiaryDialog> createState() => _CreateSubsidiaryDialogState();
}

class _CreateSubsidiaryDialogState extends State<CreateSubsidiaryDialog> {
  final SubsidiaryService _subsidiaryService = SubsidiaryService();
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();

  int? _selectedCity = 1; // La Paz
  int? _selectedCountry = 1; // Bolivia
  bool _loading = false;

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      await _subsidiaryService.create(
        address: _addressController.text.trim(),
        country: LocationHelper.getCountryCode(_selectedCountry),
        city: LocationHelper.getDepartmentCode(_selectedCity),
      );
      widget.onCreated?.call();
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      // El error ya se muestra con un toast desde BaseService
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Nueva Sucursal',
      subtitle: 'Ingresa los datos de la sucursal que deseas crear.',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Crear',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CofiTextInput(
              labelText: 'Dirección',
              hintText: 'Ej: Avenida, Nro, etc ...',
              prefixIcon: Icons.directions,
              controller: _addressController,
              textInputAction: TextInputAction.next,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 2),
                (v) => CofiValidators.maxLength(v, 250),
              ]),
            ),
            const SizedBox(height: 16),
            CofiDropdownInput(
              items: cities,
              prefixIcon: Icons.location_city,
              initialValue: _selectedCity,
              label: 'Ciudad',
              validator: (v) => v == null ? 'Campo requerido' : null,
              onChanged: (id) => setState(() => _selectedCity = id),
            ),
            const SizedBox(height: 16),
            CofiDropdownInput(
              items: countries,
              prefixIcon: Icons.public,
              initialValue: _selectedCountry,
              label: 'País',
              validator: (v) => v == null ? 'Campo requerido' : null,
              onChanged: (id) => setState(() => _selectedCountry = id),
            ),
          ],
        ),
      ),
    );
  }
}
