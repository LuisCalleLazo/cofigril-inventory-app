// lib/screens/subsidiaries_page.dart
import 'package:cofigril_app/models/subsidiary.dart';
import 'package:cofigril_app/pages/inventory/screens/subsidiary_form_dialog.dart';
import 'package:cofigril_app/services/subsidiary_service.dart';
import 'package:flutter/material.dart';

class SubsidiariesPage extends StatefulWidget {
  static String name = "subsidiaries_page";
  const SubsidiariesPage({super.key});

  @override
  State<SubsidiariesPage> createState() => _SubsidiariesPageState();
}

class _SubsidiariesPageState extends State<SubsidiariesPage> {
  List<Subsidiary> _subsidiaries = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSubsidiaries();
  }

  Future<void> _loadSubsidiaries() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await SubsidiaryService.getAll();
      setState(() {
        _subsidiaries = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _createSubsidiary(Subsidiary subsidiary) async {
    try {
      final newSubsidiary = await SubsidiaryService.create(subsidiary);
      setState(() {
        _subsidiaries.add(newSubsidiary);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Subsidiaria creada exitosamente')),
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

  Future<void> _updateSubsidiary(int id, Subsidiary subsidiary) async {
    try {
      await SubsidiaryService.update(id, subsidiary);
      setState(() {
        final index = _subsidiaries.indexWhere((s) => s.id == id);
        if (index != -1) {
          _subsidiaries[index] = subsidiary;
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Subsidiaria actualizada exitosamente')),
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

  Future<void> _deleteSubsidiary(int id) async {
    try {
      await SubsidiaryService.delete(id);
      setState(() {
        _subsidiaries.removeWhere((s) => s.id == id);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Subsidiaria eliminada exitosamente')),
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

  void _showCreateDialog() {
    showDialog(
      context: context,
      builder: (context) => SubsidiaryFormDialog(
        onSave: (subsidiary) async {
          await _createSubsidiary(subsidiary);
          if (context.mounted) Navigator.pop(context);
        },
      ),
    );
  }

  void _showEditDialog(Subsidiary subsidiary) {
    showDialog(
      context: context,
      builder: (context) => SubsidiaryFormDialog(
        initialData: subsidiary,
        onSave: (updatedSubsidiary) async {
          await _updateSubsidiary(subsidiary.id, updatedSubsidiary);
          if (context.mounted) Navigator.pop(context);
        },
      ),
    );
  }

  void _showDeleteDialog(Subsidiary subsidiary) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
          '¿Estás seguro de eliminar la subsidiaria en ${subsidiary.city}, ${subsidiary.country}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await _deleteSubsidiary(subsidiary.id);
              if (context.mounted) Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sucursales'),
        actions: [
          FilledButton.tonal(
            onPressed: _showCreateDialog,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Row(
              children: [
                Icon(Icons.add, size: 20),
                SizedBox(width: 8),
                Text('Nueva Sucursal'),
              ],
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadSubsidiaries,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_subsidiaries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.business_center, size: 64, color: theme.disabledColor),
            const SizedBox(height: 16),
            Text(
              'No hay sucursales registradas',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.disabledColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Presiona el botón + para agregar una',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.disabledColor,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSubsidiaries,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _subsidiaries.length,
        itemBuilder: (context, index) {
          final subsidiary = _subsidiaries[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.primaryColor,
                child: Text(
                  subsidiary.city.isNotEmpty
                      ? subsidiary.city[0].toUpperCase()
                      : '?',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(
                subsidiary.city,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('País: ${subsidiary.country}'),
                  if (subsidiary.address != null)
                    Text('Dirección: ${subsidiary.address}'),
                  if (subsidiary.latitude != null &&
                      subsidiary.longitude != null)
                    Text(
                      '📍 ${subsidiary.latitude!.toStringAsFixed(4)}, '
                      '${subsidiary.longitude!.toStringAsFixed(4)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.disabledColor,
                      ),
                    ),
                ],
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showEditDialog(subsidiary),
                    color: theme.primaryColor,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _showDeleteDialog(subsidiary),
                    color: theme.colorScheme.error,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
