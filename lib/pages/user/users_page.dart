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
                // AsaTableColumn(
                //   key: 'online',
                //   label: 'Estado',
                //   align: TextAlign.center,
                //   valueGetter: (u) => u.online ? 'Conectado' : 'Desconectado',
                //   backgroundColorGetter: (u) =>
                //       u.online ? Colors.green.shade100 : Colors.grey.shade200,
                //   sortValue: (u) => u.online.toString(),
                // ),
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
