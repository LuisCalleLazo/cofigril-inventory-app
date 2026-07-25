import 'package:flutter/material.dart';

class UsersPage extends StatefulWidget {
  static String name = 'users_page';
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  String _search = '';

  // Local mock data for demonstration
  final List<Map<String, dynamic>> _users = [
    {'id': '1', 'username': 'admin', 'name': 'Administrador del Sistema', 'email': 'admin@asa.bo', 'role': 'Administrador', 'status': 'Activo'},
    {'id': '2', 'username': 'vendedor1', 'name': 'Carlos Salinas', 'email': 'csalinas@asa.bo', 'role': 'Ventas', 'status': 'Activo'},
    {'id': '3', 'username': 'almacen_lpz', 'name': 'Pedro Gomez', 'email': 'pgomez@asa.bo', 'role': 'Encargado Almacén', 'status': 'Activo'},
    {'id': '4', 'username': 'cajero1', 'name': 'Maria Laura', 'email': 'mlaura@asa.bo', 'role': 'Cajero', 'status': 'Inactivo'},
  ];

  List<Map<String, dynamic>> get _filtered => _users
      .where((u) =>
          u['name']!.toLowerCase().contains(_search.toLowerCase()) ||
          u['username']!.toLowerCase().contains(_search.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Usuarios', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text('Gestión de cuentas de acceso al sistema', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.file_download_outlined, size: 18),
                  label: const Text('Reporte'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => _showUserDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nuevo Usuario'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 320,
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre o usuario...',
                  prefixIcon: Icon(Icons.search, size: 20),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          color: cs.surfaceContainerLow,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              _Th('Usuario', flex: 2),
                              _Th('Nombre Completo', flex: 3),
                              _Th('Email', flex: 3),
                              _Th('Rol Principal', flex: 2),
                              _Th('Estado', flex: 2),
                              _Th('Acciones', flex: 1, center: true),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        ..._filtered.asMap().entries.map((entry) {
                          final i = entry.key;
                          final u = entry.value;
                          final isActive = u['status'] == 'Activo';

                          return Column(
                            children: [
                              Container(
                                color: i.isOdd ? cs.surfaceContainerLowest : cs.surface,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 14,
                                            backgroundColor: cs.primaryContainer,
                                            child: Text(u['username']!.substring(0, 1).toUpperCase(), style: TextStyle(color: cs.onPrimaryContainer, fontSize: 12, fontWeight: FontWeight.w600)),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(child: Text(u['username']!, style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: cs.primary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                        ],
                                      ),
                                    ),
                                    Expanded(flex: 3, child: Text(u['name']!, style: tt.bodyMedium)),
                                    Expanded(flex: 3, child: Text(u['email']!, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
                                    Expanded(flex: 2, child: Text(u['role']!, style: tt.bodySmall)),
                                    Expanded(
                                      flex: 2,
                                      child: Row(
                                        children: [
                                          Container(width: 8, height: 8, decoration: BoxDecoration(color: isActive ? Colors.green.shade500 : Colors.red.shade500, shape: BoxShape.circle)),
                                          const SizedBox(width: 6),
                                          Text(u['status']!, style: tt.bodySmall?.copyWith(color: isActive ? Colors.green.shade700 : Colors.red.shade700)),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          IconButton(icon: const Icon(Icons.edit_outlined, size: 18), onPressed: () {}),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUserDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Usuario'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TextField(decoration: InputDecoration(labelText: 'Nombre Completo')),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(child: TextField(decoration: InputDecoration(labelText: 'Usuario'))),
                  const SizedBox(width: 12),
                  const Expanded(child: TextField(decoration: InputDecoration(labelText: 'Email'))),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Rol Principal'),
                items: const [
                  DropdownMenuItem(value: 'Administrador', child: Text('Administrador')),
                  DropdownMenuItem(value: 'Ventas', child: Text('Ventas')),
                  DropdownMenuItem(value: 'Almacén', child: Text('Encargado Almacén')),
                ],
                onChanged: (_) {},
              ),
              const SizedBox(height: 12),
              const TextField(
                decoration: InputDecoration(labelText: 'Contraseña Temporal'),
                obscureText: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Guardar')),
        ],
      ),
    );
  }
}

class _Th extends StatelessWidget {
  final String text;
  final int flex;
  final bool center;
  const _Th(this.text, {required this.flex, this.center = false});

  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: Text(
      text,
      textAlign: center ? TextAlign.center : TextAlign.left,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
