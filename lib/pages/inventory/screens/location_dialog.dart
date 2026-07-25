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
  final _orderController = TextEditingController();
  final _locationService = WarehouseLocationService();
  
  WarehouseLocationType _selectedType = WarehouseLocationType.physical;
  bool _isStorageLocation = false;
  int? _selectedParentId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.location != null) {
      _codeController.text = widget.location!.code;
      _nameController.text = widget.location!.name;
      _orderController.text = widget.location!.order.toString();
      _selectedType = widget.location!.warehouseLocationType;
      _isStorageLocation = widget.location!.isStorageLocation;
      _selectedParentId = widget.location!.parentLocationId;
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final data = {
        'code': _codeController.text.trim(),
        'name': _nameController.text.trim(),
        'order': int.parse(_orderController.text),
        'isStorageLocation': _isStorageLocation,
        'warehouseLocationType': _selectedType.index,
        'warehouseId': widget.warehouseId,
        'categoryId': null,
        'parentLocationId': _selectedParentId,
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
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
                const SizedBox(height: 16),
                TextFormField(
                  controller: _orderController,
                  decoration: const InputDecoration(
                    labelText: 'Orden',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor ingresa un orden';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Por favor ingresa un número válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<WarehouseLocationType>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de Ubicación',
                    border: OutlineInputBorder(),
                  ),
                  items: WarehouseLocationType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(_getTypeLabel(type)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedType = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int?>(
                  value: _selectedParentId,
                  decoration: const InputDecoration(
                    labelText: 'Ubicación Padre (Opcional)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Ninguna'),
                    ),
                    ...widget.existingLocations
                        .where((loc) => loc.id != widget.location?.id)
                        .map((loc) {
                      return DropdownMenuItem(
                        value: loc.id,
                        child: Text('${loc.code} - ${loc.name}'),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedParentId = value);
                  },
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Es Ubicación de Almacenamiento'),
                  value: _isStorageLocation,
                  onChanged: (value) {
                    setState(() => _isStorageLocation = value);
                  },
                  contentPadding: EdgeInsets.zero,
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

  String _getTypeLabel(WarehouseLocationType type) {
    switch (type) {
      case WarehouseLocationType.physical:
        return 'Física';
      case WarehouseLocationType.virtual:
        return 'Virtual';
      case WarehouseLocationType.zone:
        return 'Zona';
      case WarehouseLocationType.shelf:
        return 'Estante';
      case WarehouseLocationType.bin:
        return 'Compartimento';
    }
  }
}