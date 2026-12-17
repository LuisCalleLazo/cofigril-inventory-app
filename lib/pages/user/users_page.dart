import 'package:cofigril_app/models/user/user_model.dart';
import 'package:cofigril_app/pages/user/dialogs/change_password_dialog.dart';
import 'package:cofigril_app/pages/user/dialogs/create_single_user_dialog.dart';
import 'package:cofigril_app/pages/user/dialogs/edit_user_dialog.dart';
import 'package:cofigril_app/pages/user/dialogs/manage_user_roles_dialog.dart';
import 'package:cofigril_app/services/security/user_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');

class UsersPage extends StatefulWidget {
  static String name = 'users_page';
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final _userService = UserService();
  List<UserModel> _users = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await _userService.getAll();
      if (!mounted) return;
      setState(() {
        _users = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error: $_error', style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadUsers,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: 'Actualizar estado de sesiones',
                onPressed: _loadUsers,
                icon: const Icon(Icons.refresh),
              ),
              const SizedBox(width: 8),
              CofiActionButton(
                text: 'Agregar usuario',
                icon: Icons.add,
                onPressed: () async {
                  final created = await showDialog<bool>(
                    context: context,
                    builder: (_) => const CreateSingleUserDialog(),
                  );
                  if (created == true) await _loadUsers();
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: AsaTable<UserModel>(
              data: _users,
              idGetter: (u) => u.id,
              columns: [
                AsaTableColumn(
                  key: 'name',
                  label: 'Usuario',
                  align: TextAlign.center,
                  valueGetter: (u) => u.name,
                  sortValue: (u) => u.name,
                ),
                AsaTableColumn(
                  key: 'roles',
                  label: 'Roles',
                  align: TextAlign.center,
                  valueGetter: (u) => u.roles.isEmpty
                      ? 'SIN ROLES'
                      : u.roles.map((r) => r.name).join(', '),
                  sortValue: (u) => u.roles.length,
                ),
                AsaTableColumn(
                  key: 'online',
                  label: 'Sesión',
                  align: TextAlign.center,
                  valueGetter: (u) => u.online ? 'ACTIVA' : 'INACTIVA',
                  sortValue: (u) => u.online ? 1 : 0,
                  cellBuilder: (context, u) => _SessionChip(user: u),
                ),
                AsaTableColumn(
                  key: 'lastConnection',
                  label: 'Última conexión',
                  align: TextAlign.center,
                  valueGetter: (u) => u.lastConnection == null
                      ? 'NUNCA'
                      : _dateFormat.format(u.lastConnection!),
                  sortValue: (u) =>
                      u.lastConnection ??
                      DateTime.fromMillisecondsSinceEpoch(0),
                ),
              ],
              actions: [
                AsaTableAction(
                  label: 'Roles',
                  icon: Icons.admin_panel_settings_outlined,
                  onPressed: (u) async {
                    await showDialog(
                      context: context,
                      builder: (_) => ManageUserRolesDialog(user: u),
                    );
                    await _loadUsers();
                  },
                ),
                AsaTableAction(
                  label: 'Contraseña',
                  icon: Icons.lock_reset,
                  onPressed: (u) async {
                    await showDialog(
                      context: context,
                      builder: (_) => ChangePasswordDialog(userId: u.id),
                    );
                  },
                ),
                AsaTableAction(
                  label: 'Editar',
                  icon: Icons.edit_attributes,
                  onPressed: (u) async {
                    final updated = await showDialog<bool>(
                      context: context,
                      builder: (_) => EditUserDialog(user: u),
                    );
                    if (updated == true) await _loadUsers();
                  },
                ),
                AsaTableAction(
                  label: 'Eliminar',
                  icon: Icons.delete,
                  color: Colors.red,
                  onPressed: (u) async {
                    final deleted = await CofiDialog.confirmAsync(
                      context,
                      subtitle: 'Se eliminara el usuario: ${u.name}',
                      confirmText: 'Eliminar',
                      onConfirm: () => _userService.delete(u.id),
                    );
                    if (deleted) await _loadUsers();
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Indicador de sesión: activa (JWT vigente) o inactiva (expirado, cerrado
/// o reemplazado por otro inicio de sesión).
class _SessionChip extends StatelessWidget {
  final UserModel user;
  const _SessionChip({required this.user});

  @override
  Widget build(BuildContext context) {
    final active = user.online;
    final color = active ? Colors.green : Colors.grey;
    final tooltip = active && user.sessionExpiresAt != null
        ? 'Token válido hasta ${_dateFormat.format(user.sessionExpiresAt!)}'
        : 'Sin sesión activa';

    return Center(
      child: Tooltip(
        message: tooltip,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 10, color: color),
              const SizedBox(width: 6),
              Text(
                active ? 'ACTIVA' : 'INACTIVA',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.green.shade800 : Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
