import 'package:flutter/material.dart';

class RolsPage extends StatelessWidget {
  static String name = 'rols_page';
  const RolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final roles = [
      {'name': 'Administrador', 'users': 2, 'desc': 'Acceso total a todos los módulos del sistema.'},
      {'name': 'Ventas', 'users': 5, 'desc': 'Creación de facturas, pedidos y consultas de stock.'},
      {'name': 'Encargado Almacén', 'users': 3, 'desc': 'Gestión de inventario, ingresos y despachos.'},
      {'name': 'Cajero', 'users': 4, 'desc': 'Gestión de cobranzas y pagos a proveedores.'},
    ];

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
                      Text('Roles y Permisos', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text('Configuración de perfiles de acceso', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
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
                  onPressed: () => _showRoleDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nuevo Rol'),
                ),
              ],
            ),
            const SizedBox(height: 24),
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
                              _Th('Nombre del Rol', flex: 3),
                              _Th('Descripción', flex: 4),
                              _Th('Usuarios Asignados', flex: 2, center: true),
                              _Th('Acciones', flex: 1, center: true),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        ...roles.asMap().entries.map((entry) {
                          final i = entry.key;
                          final r = entry.value;

                          return Column(
                            children: [
                              Container(
                                color: i.isOdd ? cs.surfaceContainerLowest : cs.surface,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Row(
                                        children: [
                                          Icon(Icons.shield_outlined, size: 18, color: cs.primary),
                                          const SizedBox(width: 8),
                                          Text(r['name'] as String, style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                    Expanded(flex: 4, child: Text(r['desc'] as String, style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
                                    Expanded(
                                      flex: 2,
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                          decoration: BoxDecoration(color: cs.secondaryContainer, borderRadius: BorderRadius.circular(12)),
                                          child: Text('${r['users']} usuarios', style: tt.labelMedium?.copyWith(color: cs.onSecondaryContainer, fontWeight: FontWeight.w600)),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          IconButton(icon: const Icon(Icons.settings_outlined, size: 18), onPressed: () {}, tooltip: 'Permisos'),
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

  void _showRoleDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Rol'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              TextField(decoration: InputDecoration(labelText: 'Nombre del Rol')),
              SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(labelText: 'Descripción'),
                maxLines: 3,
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
