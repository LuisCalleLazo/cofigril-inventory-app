import 'package:cofigril_app/models/security/permission_group_model.dart';
import 'package:cofigril_app/models/security/rol_model.dart';
import 'package:cofigril_app/pages/user/dialogs/edit_rol_dialog.dart';
import 'package:cofigril_app/services/security/rol_permission_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/security/permission_group_section.dart';
import 'package:flutter/material.dart';

class RolAccordionTile extends StatefulWidget {
  const RolAccordionTile({
    super.key,
    required this.rol,
    required this.onUpdated,
    required this.onDeleted,
  });

  final RolModel rol;
  final VoidCallback onUpdated;
  final Future<void> Function(int id) onDeleted;

  @override
  State<RolAccordionTile> createState() => _RolAccordionTileState();
}

class _RolAccordionTileState extends State<RolAccordionTile> {
  final RolPermissionService _service = RolPermissionService();
  late RolModel _rol;
  final Set<String> _loadingKeys = {};

  @override
  void initState() {
    super.initState();
    _rol = widget.rol;
  }

  @override
  void didUpdateWidget(covariant RolAccordionTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rol != widget.rol) {
      _rol = widget.rol;
    }
  }

  Future<void> _togglePermission(PermissionItemModel item, bool value) async {
    final previousPermissions = _rol.permissions;
    setState(() {
      _loadingKeys.add(item.key);
      // Actualización optimista para que el checkbox responda al toque.
      _rol = _rol.copyWith(
        permissions: _rol.permissions.map((g) {
          return PermissionGroupModel(
            module: g.module,
            permissions: g.permissions
                .map(
                  (p) =>
                      p.key == item.key ? p.copyWith(hasPermission: value) : p,
                )
                .toList(),
          );
        }).toList(),
      );
    });

    try {
      if (value) {
        await _service.addPermission(rolId: _rol.id, permission: item.key);
      } else {
        await _service.removePermission(rolId: _rol.id, permission: item.key);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _rol = _rol.copyWith(permissions: previousPermissions));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo actualizar el permiso: $e')),
      );
    } finally {
      if (mounted) setState(() => _loadingKeys.remove(item.key));
    }
  }

  Future<void> _confirmDelete() async {
    await CofiDialog.confirmAsync(
      context,
      title: 'Eliminar rol',
      subtitle: '¿Deseas eliminar el rol "${_rol.name}"?',
      confirmText: 'Eliminar',
      onConfirm: () => widget.onDeleted(_rol.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ExpansionTile(
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_rol.name, style: theme.textTheme.titleMedium),
                  if (_rol.description != null && _rol.description!.isNotEmpty)
                    Text(_rol.description!, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Editar rol',
              onPressed: () async {
                final updated = await showDialog<bool>(
                  context: context,
                  builder: (_) => EditRolDialog(rol: _rol),
                );
                if (updated == true) widget.onUpdated();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Eliminar rol',
              onPressed: _confirmDelete,
            ),
          ],
        ),
        childrenPadding: const EdgeInsets.only(bottom: 8),
        children: _rol.permissions.map((group) {
          return PermissionGroupSection(
            group: group,
            loadingKeys: _loadingKeys,
            onToggle: _togglePermission,
          );
        }).toList(),
      ),
    );
  }
}
