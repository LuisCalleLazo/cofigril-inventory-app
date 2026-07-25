// lib/screens/subsidiary_form_dialog.dart
import 'package:cofigril_app/models/subsidiary.dart';
import 'package:flutter/material.dart';

class SubsidiaryFormDialog extends StatefulWidget {
  final Subsidiary? initialData;
  final Future<void> Function(Subsidiary) onSave;

  const SubsidiaryFormDialog({
    super.key,
    this.initialData,
    required this.onSave,
  });

  @override
  State<SubsidiaryFormDialog> createState() => _SubsidiaryFormDialogState();
}

class _SubsidiaryFormDialogState extends State<SubsidiaryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _countryController;
  late TextEditingController _cityController;
  late TextEditingController _addressController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _countryController = TextEditingController(
      text: widget.initialData?.country ?? '',
    );
    _cityController = TextEditingController(
      text: widget.initialData?.city ?? '',
    );
    _addressController = TextEditingController(
      text: widget.initialData?.address ?? '',
    );
    _latitudeController = TextEditingController(
      text: widget.initialData?.latitude?.toString() ?? '',
    );
    _longitudeController = TextEditingController(
      text: widget.initialData?.longitude?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _countryController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.initialData == null ? 'Nueva Subsidiaria' : 'Editar Subsidiaria',
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _countryController,
                decoration: const InputDecoration(
                  labelText: 'País *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'Ciudad *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latitudeController,
                      decoration: const InputDecoration(
                        labelText: 'Latitud',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isNotEmpty ?? false) {
                          if (double.tryParse(value!) == null) {
                            return 'Número inválido';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _longitudeController,
                      decoration: const InputDecoration(
                        labelText: 'Longitud',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isNotEmpty ?? false) {
                          if (double.tryParse(value!) == null) {
                            return 'Número inválido';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _saveForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          ),
          child: _isSaving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Guardar'),
        ),
      ],
    );
  }

  void _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final latitude = _latitudeController.text.isNotEmpty
        ? double.tryParse(_latitudeController.text)
        : null;
    final longitude = _longitudeController.text.isNotEmpty
        ? double.tryParse(_longitudeController.text)
        : null;

    final subsidiary = Subsidiary(
      id: widget.initialData?.id ?? 0,
      latitude: latitude,
      longitude: longitude,
      country: _countryController.text.trim(),
      city: _cityController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
    );

    try {
      await widget.onSave(subsidiary);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
