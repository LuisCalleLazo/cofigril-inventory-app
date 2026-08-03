import 'package:cofigril_app/models/security/permission_group_model.dart';
import 'package:flutter/material.dart';

/// Renderiza un módulo con su lista de permisos como checkboxes.
/// Se usa tanto dentro del acordeón de un rol existente (dispara la API
/// en cada toggle) como en el diálogo de creación (solo estado local).
class PermissionGroupSection extends StatelessWidget {
  const PermissionGroupSection({
    super.key,
    required this.group,
    required this.onToggle,
    this.loadingKeys = const {},
  });

  final PermissionGroupModel group;
  final void Function(PermissionItemModel item, bool value) onToggle;
  final Set<String> loadingKeys;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.module,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Divider(height: 12),
          Wrap(
            children: group.permissions.map((item) {
              final isLoading = loadingKeys.contains(item.key);
              return SizedBox(
                width: 280,
                child: CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: item.hasPermission,
                  title: Text(item.value, style: theme.textTheme.bodyMedium),
                  onChanged: isLoading
                      ? null
                      : (v) => onToggle(item, v ?? false),
                  secondary: isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
