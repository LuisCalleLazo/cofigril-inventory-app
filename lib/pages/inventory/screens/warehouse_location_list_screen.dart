import 'package:cofigril_app/models/inventory/warehouse_location_model.dart';
import 'package:cofigril_app/pages/inventory/dialog/create_warehouse_location_dialog.dart';
import 'package:cofigril_app/pages/inventory/dialog/update_warehouse_location_dialog.dart';
import 'package:cofigril_app/services/inventory/warehouse_location_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:flutter/material.dart';

class WarehouseLocationListScreen extends StatefulWidget {
  /// ID del almacén cuyas ubicaciones se muestran.
  /// Si es null se muestran todas las ubicaciones.
  final int? warehouseId;
  final String? warehouseName;

  const WarehouseLocationListScreen({
    super.key,
    this.warehouseId,
    this.warehouseName,
  });

  @override
  State<WarehouseLocationListScreen> createState() =>
      _WarehouseLocationListScreenState();
}

class _WarehouseLocationListScreenState
    extends State<WarehouseLocationListScreen> {
  final WarehouseLocationService _locationService = WarehouseLocationService();
  List<WarehouseLocation> _locations = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  @override
  void didUpdateWidget(covariant WarehouseLocationListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Recarga cuando cambia el almacén seleccionado
    if (oldWidget.warehouseId != widget.warehouseId) {
      _loadLocations();
    }
  }

  Future<void> _loadLocations() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = widget.warehouseId != null
          ? await _locationService.getByWarehouseId(widget.warehouseId!)
          : await _locationService.getAll();
      setState(() {
        _locations = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteLocation(WarehouseLocation location) async {
    final confirm = await CofiDialog.confirm(
      context,
      subtitle:
          'Se eliminará la ubicación: ${location.code} - ${location.name}',
    );
    if (!confirm) return;
    await _locationService.delete(location.id);
    _loadLocations();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Icon(Icons.place, color: colorScheme.secondary, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sub Almacenes',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    if (widget.warehouseName != null)
                      Text(
                        widget.warehouseName!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (widget.warehouseId != null)
                CofiActionButton(
                  text: 'Agregar',
                  icon: Icons.add,
                  onPressed: () async {
                    await showDialog(
                      context: context,
                      builder: (_) => CreateWarehouseLocationDialog(
                        warehouseId: widget.warehouseId!,
                        onCreated: _loadLocations,
                      ),
                    );
                  },
                ),
            ],
          ),
        ),

        // ── Body ────────────────────────────────────────────────
        Expanded(child: _buildBody(theme, colorScheme)),
      ],
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    if (widget.warehouseId == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.touch_app_outlined,
              size: 48,
              color: colorScheme.onSurfaceVariant.withAlpha(100),
            ),
            const SizedBox(height: 12),
            Text(
              'Selecciona un almacén',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'para ver sus ubicaciones',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withAlpha(150),
              ),
            ),
          ],
        ),
      );
    }

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: colorScheme.error, size: 40),
            const SizedBox(height: 8),
            Text(
              'Error al cargar ubicaciones',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.error,
              ),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: _loadLocations,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_locations.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.place_outlined,
              size: 48,
              color: colorScheme.onSurfaceVariant.withAlpha(100),
            ),
            const SizedBox(height: 12),
            Text(
              'Sin ubicaciones',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Agrega la primera ubicación de este almacén',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withAlpha(150),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLocations,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        itemCount: _locations.length,
        separatorBuilder: (_, _) => const SizedBox(height: 6),
        itemBuilder: (context, index) {
          final location = _locations[index];
          return _LocationCard(
            location: location,
            onEdit: () async {
              await showDialog(
                context: context,
                builder: (_) => UpdateWarehouseLocationDialog(
                  id: location.id,
                  code: location.code,
                  name: location.name,
                  onUpdated: _loadLocations,
                ),
              );
            },
            onDelete: () => _deleteLocation(location),
          );
        },
      ),
    );
  }
}

// ─── Card privado ─────────────────────────────────────────────────────────────

class _LocationCard extends StatelessWidget {
  final WarehouseLocation location;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _LocationCard({required this.location, this.onEdit, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outline.withAlpha(40), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Badge con código
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer.withAlpha(140),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                location.code,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.secondary,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Nombre
            Expanded(
              child: Text(
                location.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  color: colorScheme.primary,
                  tooltip: 'Editar',
                  onPressed: onEdit,
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18),
                  color: colorScheme.error,
                  tooltip: 'Eliminar',
                  onPressed: onDelete,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
