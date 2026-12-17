import 'package:cofigril_app/models/inventory/warehouse_model.dart';
import 'package:cofigril_app/pages/inventory/dialog/create_warehouse_dialog.dart';
import 'package:cofigril_app/pages/inventory/dialog/update_warehouse_dialog.dart';
import 'package:cofigril_app/services/inventory/warehouse_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:flutter/material.dart';

class WarehouseListScreen extends StatefulWidget {
  /// Sucursal seleccionada. Si es null, se cargan todos los almacenes.
  final int? subsidiaryId;

  /// Callback que se dispara cuando el usuario selecciona un almacén
  /// para ver sus ubicaciones.
  final void Function(WarehouseModel warehouse)? onWarehouseSelected;

  const WarehouseListScreen({
    super.key,
    this.subsidiaryId,
    this.onWarehouseSelected,
  });

  @override
  State<WarehouseListScreen> createState() => _WarehouseListScreenState();
}

class _WarehouseListScreenState extends State<WarehouseListScreen> {
  final WarehouseService _warehouseService = WarehouseService();
  List<WarehouseModel> _warehouses = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWarehouses();
  }

  Future<void> _loadWarehouses() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await _warehouseService.getAll();
      setState(() {
        // Filtra por sucursal si se indica
        _warehouses = widget.subsidiaryId != null
            ? data
                .where((w) => w.subsidiaryId == widget.subsidiaryId)
                .toList()
            : data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteWarehouse(WarehouseModel warehouse) async {
    final confirm = await CofiDialog.confirm(
      context,
      subtitle: 'Se eliminará el almacén: ${warehouse.name}',
    );
    if (!confirm) return;
    try {
      await _warehouseService.delete(warehouse.id);
      _loadWarehouses();
    } catch (_) {
      // El error (ej. tiene sub almacenes activos) ya se muestra con un toast
    }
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
              Icon(Icons.warehouse, color: colorScheme.primary, size: 22),
              const SizedBox(width: 8),
              Text(
                'Almacenes',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              CofiActionButton(
                text: 'Agregar',
                icon: Icons.add,
                onPressed: () async {
                  await showDialog(
                    context: context,
                    builder: (_) => CreateWarehouseDialog(
                      subsidiaryId: widget.subsidiaryId,
                      onCreated: _loadWarehouses,
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        // ── Body ────────────────────────────────────────────────
        Expanded(
          child: _buildBody(theme, colorScheme),
        ),
      ],
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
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
            Text('Error al cargar almacenes',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: colorScheme.error)),
            const SizedBox(height: 4),
            TextButton(
              onPressed: _loadWarehouses,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_warehouses.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warehouse_outlined,
                size: 48, color: colorScheme.onSurfaceVariant.withAlpha(100)),
            const SizedBox(height: 12),
            Text(
              'Sin almacenes',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadWarehouses,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        itemCount: _warehouses.length,
        separatorBuilder: (_, _) => const SizedBox(height: 6),
        itemBuilder: (context, index) {
          final warehouse = _warehouses[index];
          return _WarehouseCard(
            warehouse: warehouse,
            isSelected: widget.onWarehouseSelected != null,
            onTap: () => widget.onWarehouseSelected?.call(warehouse),
            onEdit: () async {
              await showDialog(
                context: context,
                builder: (_) => UpdateWarehouseDialog(
                  id: warehouse.id,
                  name: warehouse.name,
                  description: warehouse.description,
                  subsidiaryId: warehouse.subsidiaryId,
                  onUpdated: _loadWarehouses,
                ),
              );
            },
            onDelete: () => _deleteWarehouse(warehouse),
          );
        },
      ),
    );
  }
}

// ─── Card privado ─────────────────────────────────────────────────────────────

class _WarehouseCard extends StatelessWidget {
  final WarehouseModel warehouse;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _WarehouseCard({
    required this.warehouse,
    required this.isSelected,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: colorScheme.outline.withAlpha(40),
          width: 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Ícono
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withAlpha(120),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.warehouse,
                    size: 20, color: colorScheme.primary),
              ),
              const SizedBox(width: 12),

              // Datos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      warehouse.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      warehouse.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (warehouse.subsidiaryName != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.store_outlined,
                            size: 12,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              warehouse.subsidiaryName!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.primary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Acciones
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected)
                    Icon(Icons.chevron_right,
                        color: colorScheme.onSurfaceVariant, size: 18),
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
      ),
    );
  }
}