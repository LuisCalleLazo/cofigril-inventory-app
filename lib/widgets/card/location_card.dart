import 'package:flutter/material.dart';
import '../../models/warehouse_location_model.dart';

class LocationCard extends StatelessWidget {
  final WarehouseLocation location;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const LocationCard({
    super.key,
    required this.location,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.dividerColor, width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: location.isStorageLocation
                  ? theme.colorScheme.primary
                  : theme.colorScheme.secondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      location.code,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.textTheme.labelSmall?.color?.withOpacity(
                          0.6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        location.name,
                        style: theme.textTheme.bodyMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, size: 18),
                onPressed: onEdit,
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
                tooltip: 'Editar',
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18),
                onPressed: onDelete,
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
                color: theme.colorScheme.error,
                tooltip: 'Eliminar',
              ),
            ],
          ),
        ],
      ),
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
