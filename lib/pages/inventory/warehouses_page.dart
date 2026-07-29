import 'package:cofigril_app/models/warehouse_location_model.dart';
import 'package:cofigril_app/models/warehouse_model.dart';
import 'package:cofigril_app/pages/inventory/screens/location_dialog.dart';
import 'package:cofigril_app/pages/inventory/screens/warehouse_dialog.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/services/inventory/warehouse_service.dart';
import 'package:cofigril_app/widgets/card/location_card.dart';
import 'package:cofigril_app/widgets/card/warehouse_card.dart';
import 'package:flutter/material.dart';

class WarehousesPage extends StatefulWidget {
  static String name = "warehouse_page";
  const WarehousesPage({super.key});

  @override
  State<WarehousesPage> createState() => _WarehousesPageState();
}

class _WarehousesPageState extends State<WarehousesPage> {
  final WarehouseService _warehouseService = WarehouseService();
  final WarehouseLocationService _locationService = WarehouseLocationService();

  List<Warehouse> _warehouses = [];
  List<WarehouseLocation> _locations = [];
  bool _isLoading = false;
  int? _selectedWarehouseId;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final warehouses = await _warehouseService.getAll();
      setState(() {
        _warehouses = warehouses;
        if (warehouses.isNotEmpty) {
          _selectedWarehouseId = warehouses.first.id;
          _loadLocations();
        } else {
          _isLoading = false;
        }
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadLocations() async {
    if (_selectedWarehouseId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final locations = await _locationService.getByWarehouseId(
        _selectedWarehouseId!,
      );
      setState(() {
        _locations = locations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  Future<void> _showCreateWarehouseDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const WarehouseDialog(),
    );

    if (result == true) {
      await _loadData();
    }
  }

  Future<void> _showEditWarehouseDialog(Warehouse warehouse) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => WarehouseDialog(warehouse: warehouse),
    );

    if (result == true) {
      await _loadData();
    }
  }

  Future<void> _showCreateLocationDialog() async {
    if (_selectedWarehouseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecciona un almacén primero'),
        ),
      );
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => LocationDialog(
        warehouseId: _selectedWarehouseId!,
        existingLocations: _locations,
      ),
    );

    if (result == true) {
      await _loadLocations();
    }
  }

  Future<void> _showEditLocationDialog(WarehouseLocation location) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => LocationDialog(
        location: location,
        warehouseId: _selectedWarehouseId!,
        existingLocations: _locations,
      ),
    );

    if (result == true) {
      await _loadLocations();
    }
  }

  Future<void> _deleteWarehouse(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Almacén'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar este almacén?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _warehouseService.delete(id);
        await _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Almacén eliminado correctamente')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
        }
      }
    }
  }

  Future<void> _deleteLocation(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Ubicación'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar esta ubicación?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _locationService.delete(id);
        await _loadLocations();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ubicación eliminada correctamente')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Almacenes'),
        actions: [
          FilledButton.tonal(
            onPressed: _showCreateWarehouseDialog,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Row(
              children: [
                Icon(Icons.add, size: 20),
                SizedBox(width: 8),
                Text('Nuevo Almacén'),
              ],
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: _isLoading && _warehouses.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : _error.isNotEmpty && _warehouses.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _error,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadData,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              )
            : Row(
                children: [
                  // Panel izquierdo - Lista de almacenes
                  Container(
                    width: 280,
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(color: theme.dividerColor, width: 1),
                      ),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Almacenes',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              FilledButton.tonal(
                                onPressed: _showCreateWarehouseDialog,
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.add, size: 18),
                                    SizedBox(width: 6),
                                    Text('Nuevo'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _warehouses.length,
                            itemBuilder: (context, index) {
                              final warehouse = _warehouses[index];
                              return WarehouseCard(
                                warehouse: warehouse,
                                isSelected:
                                    _selectedWarehouseId == warehouse.id,
                                onTap: () {
                                  setState(() {
                                    _selectedWarehouseId = warehouse.id;
                                    _isLoading = true;
                                  });
                                  _loadLocations();
                                },
                                onEdit: () =>
                                    _showEditWarehouseDialog(warehouse),
                                onDelete: () => _deleteWarehouse(warehouse.id),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Panel derecho - Ubicaciones
                  Expanded(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Ubicaciones',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              FilledButton.tonal(
                                onPressed: _showCreateLocationDialog,
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.add, size: 18),
                                    SizedBox(width: 6),
                                    Text('Nuevo'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: _isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : _locations.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.inbox,
                                        size: 64,
                                        color: theme.disabledColor,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No hay ubicaciones',
                                        style: theme.textTheme.bodyLarge
                                            ?.copyWith(
                                              color: theme.disabledColor,
                                            ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Presiona el botón + para agregar una',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: theme.disabledColor,
                                            ),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: _locations.length,
                                  itemBuilder: (context, index) {
                                    final location = _locations[index];
                                    return LocationCard(
                                      location: location,
                                      onEdit: () =>
                                          _showEditLocationDialog(location),
                                      onDelete: () =>
                                          _deleteLocation(location.id),
                                    );
                                  },
                                ),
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
