import 'package:cofigril_app/models/security/rol_model.dart';
import 'package:cofigril_app/pages/user/dialogs/create_rol_dialog.dart';
import 'package:cofigril_app/services/security/rol_permission_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/security/rol_accordion_tile.dart';
import 'package:flutter/material.dart';

class RolsPage extends StatefulWidget {
  static String name = 'rols_page';
  const RolsPage({super.key});

  @override
  State<RolsPage> createState() => _RolsPageState();
}

class _RolsPageState extends State<RolsPage> {
  final RolPermissionService _service = RolPermissionService();
  List<RolModel> _roles = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  Future<void> _loadRoles() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final roles = await _service.getRoles();
      if (!mounted) return;
      setState(() => _roles = roles);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'No se pudieron cargar los roles');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _openCreateDialog() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const CreateRolDialog(),
    );

    if (created == true) {
      await _loadRoles();
    }
  }

  Future<void> _deleteRol(int id) async {
    await _service.deleteRol(id);
    await _loadRoles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: CofiActionButton(
                text: "Nuevo Rol",
                icon: Icons.add,
                onPressed: _openCreateDialog,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(onRefresh: _loadRoles, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return ListView(
        children: [
          const SizedBox(height: 80),
          Center(child: Text(_error!)),
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton(
              onPressed: _loadRoles,
              child: const Text('Reintentar'),
            ),
          ),
        ],
      );
    }

    if (_roles.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 80),
          Center(child: Text('No hay roles registrados')),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _roles.length,
      itemBuilder: (context, index) {
        final rol = _roles[index];

        return RolAccordionTile(
          key: ValueKey(rol.id),
          rol: rol,
          onUpdated: _loadRoles,
          onDeleted: _deleteRol,
        );
      },
    );
  }
}
