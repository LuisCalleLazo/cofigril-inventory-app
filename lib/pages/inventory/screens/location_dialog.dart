import 'package:cofigril_app/models/warehouse_location_model.dart';
import 'package:cofigril_app/services/warehouse_location_service.dart';
import 'package:flutter/material.dart';

class LocationDialog extends StatefulWidget {
  final WarehouseLocation? location;
  final int warehouseId;
  final List<WarehouseLocation> existingLocations;

  const LocationDialog({
    super.key,
    this.location,
    required this.warehouseId,
    required this.existingLocations,
  });

  @override
  State<LocationDialog> createState() => _LocationDialogState();
}

class _LocationDialogState extends State<LocationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _locationService = WarehouseLocationService();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.location != null) {
      _codeController.text = widget.location!.code;
      _nameController.text = widget.location!.name;
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final data = {
        'code': _codeController.text.trim(),
        'name': _nameController.text.trim(),
        'order': 1, // Valor por defecto
        'isStorageLocation': false, // Valor por defecto
        'warehouseLocationType': 0, // 0 = physical (Física)
        'warehouseId': widget.warehouseId,
        'categoryId': null,
        'parentLocationId': null, // Valor por defecto
      };

      if (widget.location == null) {
        await _locationService.create(data);
      } else {
        await _locationService.update(widget.location!.id, data);
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.location != null;

    return AlertDialog(
      title: Text(isEditing ? 'Editar Ubicación' : 'Nueva Ubicación'),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _codeController,
                  decoration: const InputDecoration(
                    labelText: 'Código',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor ingresa un código';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor ingresa un nombre';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isEditing ? 'Actualizar' : 'Crear'),
        ),
      ],
    );
  }
}
