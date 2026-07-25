import 'package:cofigril_app/models/subsidiary.dart';
import 'package:cofigril_app/models/warehouse_model.dart';
import 'package:cofigril_app/services/subsidiary_service.dart';
import 'package:cofigril_app/services/warehouse_service.dart';
import 'package:flutter/material.dart';

class WarehouseDialog extends StatefulWidget {
  final Warehouse? warehouse;

  const WarehouseDialog({super.key, this.warehouse});

  @override
  State<WarehouseDialog> createState() => _WarehouseDialogState();
}

class _WarehouseDialogState extends State<WarehouseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  Subsidiary? _selectedSubsidiary;
  final _warehouseService = WarehouseService();
  bool _isLoading = false;
  bool _isLoadingSubsidiaries = true;
  List<Subsidiary> _subsidiaries = [];

  @override
  void initState() {
    super.initState();
    _loadSubsidiaries();
    if (widget.warehouse != null) {
      _nameController.text = widget.warehouse!.name;
      _descriptionController.text = widget.warehouse!.description;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  Future<void> _loadSubsidiaries() async {
      setState(() => _isLoadingSubsidiaries = true);
      try {
        final subsidiaries = await SubsidiaryService.getAll();
        setState(() {
          _subsidiaries = subsidiaries;
          _isLoadingSubsidiaries = false;
          // Si estamos editando, seleccionar la subsidiaria actual
          if (widget.warehouse != null) {
            // Buscar la subsidiaria por ID, si no existe, seleccionar la primera
            final found = _subsidiaries.firstWhere(
              (s) => s.id == widget.warehouse!.subsidiaryId,
              orElse: () => _subsidiaries.first, // Esto siempre retorna una Subsidiary
            );
            _selectedSubsidiary = found;
          } else if (_subsidiaries.isNotEmpty) {
            // Si es nuevo y hay subsidiarias, seleccionar la primera por defecto
            _selectedSubsidiary = _subsidiaries.first;
          }
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al cargar subsidiarias: ${e.toString()}')),
          );
          setState(() => _isLoadingSubsidiaries = false);
        }
      }
    }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSubsidiary == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona una sucursal')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'subsidiaryId': _selectedSubsidiary!.id,
      };

      if (widget.warehouse == null) {
        await _warehouseService.create(data);
      } else {
        await _warehouseService.update(widget.warehouse!.id, data);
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
    final isEditing = widget.warehouse != null;

    return AlertDialog(
      title: Text(isEditing ? 'Editar Almacén' : 'Nuevo Almacén'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            // Mostrar indicador de carga o el dropdown
            _isLoadingSubsidiaries
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 8),
                          Text('Cargando sucursales...'),
                        ],
                      ),
                    ),
                  )
                : DropdownButtonFormField<Subsidiary>(
                    decoration: const InputDecoration(
                      labelText: 'Sucursal',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedSubsidiary,
                    items: _subsidiaries.map((subsidiary) {
                      return DropdownMenuItem(
                        value: subsidiary,
                        child: Text(
                          '${subsidiary.country} - ${subsidiary.city}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: _subsidiaries.isEmpty
                        ? null
                        : (Subsidiary? value) {
                            setState(() {
                              _selectedSubsidiary = value;
                            });
                          },
                    validator: (value) {
                      if (value == null) {
                        return 'Por favor selecciona una sucursal';
                      }
                      return null;
                    },
                  ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading || _isLoadingSubsidiaries ? null : _submit,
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
