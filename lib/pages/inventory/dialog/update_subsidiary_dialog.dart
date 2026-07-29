import 'package:cofigril_app/services/inventory/subsidiary_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/utils/constants.dart';
import 'package:cofigril_app/utils/location_helper.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class UpdateSubsidiaryDialog extends StatefulWidget {
  final int id;
  final String address;
  final int country;
  final int city;
  const UpdateSubsidiaryDialog({
    super.key,
    required this.id,
    required this.address,
    required this.country,
    required this.city,
  });

  @override
  State<UpdateSubsidiaryDialog> createState() => _UpdateSubsidiaryDialogState();
}

class _UpdateSubsidiaryDialogState extends State<UpdateSubsidiaryDialog> {
  final SubsidiaryService _subsidiaryService = SubsidiaryService();
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();

  int? _selectedCountry;
  int? _selectedCity;

  @override
  void initState() {
    super.initState();
    _selectedCity = widget.city;
    _selectedCountry = widget.country;
    _addressController.text = widget.address;
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final address = _addressController.text.trim();

      await _subsidiaryService.update(
        id: widget.id,
        address: address,
        country: LocationHelper.getCountryCode(_selectedCountry),
        city: LocationHelper.getDepartmentCode(_selectedCity),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Editar Sucursal',
      subtitle: 'Actualizar sucursal ${widget.address}',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context),
      onConfirm: () {
        _submit();
        Navigator.pop(context);
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CofiTextInput(
              labelText: 'Direccion',
              hintText: 'Ej: Avenida, Nro, etc ...',
              prefixIcon: Icons.directions,
              controller: _addressController,
              textInputAction: TextInputAction.next,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 2),
                (v) => CofiValidators.maxLength(v, 50),
              ]),
            ),
            const SizedBox(height: 16),
            CofiDropdownInput(
              items: cities,
              prefixIcon: Icons.location_city,
              initialValue: 1,
              label: 'Selecciona una ciudad',
              validator: (v) => v == null ? 'Campo requerido' : null,
              onChanged: (id) => {
                setState(() {
                  _selectedCountry = id;
                }),
              },
            ),
            const SizedBox(height: 16),
            CofiDropdownInput(
              items: countries,
              prefixIcon: Icons.local_activity,
              initialValue: 1,
              label: 'Selecciona uel pais',
              validator: (v) => v == null ? 'Campo requerido' : null,
              onChanged: (id) => {
                setState(() {
                  _selectedCity = id;
                }),
              },
            ),
          ],
        ),
      ),
    );
  }
}
