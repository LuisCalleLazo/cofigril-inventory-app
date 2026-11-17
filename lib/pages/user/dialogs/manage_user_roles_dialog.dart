import 'package:cofigril_app/models/user/rol_user_model.dart';
import 'package:cofigril_app/models/user/user_model.dart';
import 'package:cofigril_app/services/security/rol_permission_service.dart';
import 'package:cofigril_app/services/security/user_rol_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:flutter/material.dart';

class ManageUserRolesDialog extends StatefulWidget {
  const ManageUserRolesDialog({super.key, required this.user});

  final UserModel user;

  @override
  State<ManageUserRolesDialog> createState() => _ManageUserRolesDialogState();
}

class _ManageUserRolesDialogState extends State<ManageUserRolesDialog> {
  final UserRolService _userRolService = UserRolService();
  final RolPermissionService _rolService = RolPermissionService();

  late List<RolUserModel> _roles;
  List<CofiDropdownItem> _allRoles = [];
  bool _loadingRoles = true;
  int? _selectedRoleToAdd;
  bool _saving = false;
  String? _rolesError;

  @override
  void initState() {
    super.initState();
    _roles = List.of(widget.user.roles);
    _loadRoles();
  }

  Future<void> _loadRoles() async {
    setState(() {
      _loadingRoles = true;
      _rolesError = null;
    });
    try {
      final roles = await _rolService.getList();
      if (mounted) setState(() => _allRoles = roles);
    } catch (error) {
      if (mounted) setState(() => _rolesError = error.toString());
    } finally {
      if (mounted) setState(() => _loadingRoles = false);
    }
  }

  List<CofiDropdownItem> get _availableRoles {
    final assignedNames = _roles.map((r) => r.name).toSet();
    return _allRoles.where((r) => !assignedNames.contains(r.label)).toList();
  }

  Future<void> _addRole() async {
    if (_selectedRoleToAdd == null) return;
    setState(() => _saving = true);
    try {
      await _userRolService.assign(
        userId: widget.user.id,
        rolId: _selectedRoleToAdd!,
      );
      final added = _allRoles.firstWhere((r) => r.id == _selectedRoleToAdd);
      setState(() {
        _roles.add(RolUserModel(id: added.id, name: added.label));
        _selectedRoleToAdd = null;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo asignar el rol: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _removeRole(RolUserModel rol) async {
    setState(() => _saving = true);
    try {
      await _userRolService.remove(rolId: rol.id, userId: widget.user.id);
      setState(() => _roles.removeWhere((r) => r.id == rol.id));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo remover el rol: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Este diálogo actúa sobre la API al instante (assign/remove),
    // por eso cancelar y confirmar hacen lo mismo: solo cierran.
    return CofiDialog(
      title: 'Roles de ${widget.user.name}',
      subtitle: 'Asigna o remueve los roles de este usuario.',
      showCloseButton: !_saving,
      barrierDismissible: !_saving,
      onCancel: _saving ? null : () => Navigator.pop(context, true),
      onConfirm: _saving ? null : () => Navigator.pop(context, true),
      confirmText: _saving ? 'Guardando...' : 'Cerrar',
      confirmLoading: _saving,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: CofiDropdownInput(
                  items: _availableRoles,
                  prefixIcon: Icons.add_moderator_outlined,
                  isLoading: _loadingRoles,
                  label: 'Agregar rol',
                  onChanged: (id) => setState(() => _selectedRoleToAdd = id),
                ),
              ),
              IconButton(
                icon: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_circle_outline),
                onPressed: _saving || _selectedRoleToAdd == null
                    ? null
                    : _addRole,
              ),
            ],
          ),
          if (_rolesError != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'No se pudieron cargar los roles: $_rolesError',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
            TextButton.icon(
              onPressed: _loadingRoles || _saving ? null : _loadRoles,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
          const SizedBox(height: 15),
          const Divider(),
          if (_roles.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Este usuario no tiene roles asignados'),
            )
          else
            Column(
              children: _roles.map((rol) {
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(rol.name),
                  trailing: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => _removeRole(rol),
                        ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
