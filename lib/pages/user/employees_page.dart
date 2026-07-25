import 'package:flutter/material.dart';

class EmployeesPage extends StatefulWidget {
  static String name = 'employees_page';
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  String _search = '';

  final List<Map<String, dynamic>> _employees = [
    {'code': 'EMP-001', 'name': 'Luis Alberto Flores', 'doc': '4532890 LP', 'position': 'Gerente Sucursal', 'department': 'Administración', 'sucursal': 'LPZ'},
    {'code': 'EMP-002', 'name': 'Carlos Salinas', 'doc': '8743120 SC', 'position': 'Ejecutivo de Ventas', 'department': 'Comercial', 'sucursal': 'LPZ'},
    {'code': 'EMP-003', 'name': 'Pedro Gomez', 'doc': '6543210 LP', 'position': 'Almacenero', 'department': 'Operaciones', 'sucursal': 'LPZ'},
    {'code': 'EMP-004', 'name': 'Maria Laura', 'doc': '9988776 CB', 'position': 'Cajera', 'department': 'Finanzas', 'sucursal': 'LPZ'},
  ];

  List<Map<String, dynamic>> get _filtered => _employees
      .where((e) =>
          e['name']!.toLowerCase().contains(_search.toLowerCase()) ||
          e['code']!.toLowerCase().contains(_search.toLowerCase()))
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
                      Text('Empleados', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text('Registro del personal y colaboradores', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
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
                  onPressed: () => _showEmployeeDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nuevo Empleado'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 320,
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre o código...',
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
                              _Th('Código', flex: 1),
                              _Th('Nombre Completo', flex: 3),
                              _Th('C.I.', flex: 1),
                              _Th('Cargo', flex: 2),
                              _Th('Departamento', flex: 2),
                              _Th('Sucursal', flex: 1),
                              _Th('Acciones', flex: 1, center: true),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        ..._filtered.asMap().entries.map((entry) {
                          final i = entry.key;
                          final e = entry.value;

                          return Column(
                            children: [
                              Container(
                                color: i.isOdd ? cs.surfaceContainerLowest : cs.surface,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(flex: 1, child: Text(e['code']!, style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: cs.primary))),
                                    Expanded(
                                      flex: 3,
                                      child: Row(
                                        children: [
                                          Icon(Icons.person_outline, size: 18, color: cs.onSurfaceVariant),
                                          const SizedBox(width: 8),
                                          Expanded(child: Text(e['name']!, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w500))),
                                        ],
                                      ),
                                    ),
                                    Expanded(flex: 1, child: Text(e['doc']!, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
                                    Expanded(flex: 2, child: Text(e['position']!, style: tt.bodySmall)),
                                    Expanded(flex: 2, child: Text(e['department']!, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
                                    Expanded(
                                      flex: 1,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(4)),
                                        child: Text(e['sucursal']!, style: tt.labelSmall, textAlign: TextAlign.center),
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

  void _showEmployeeDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Empleado'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(flex: 1, child: TextField(decoration: InputDecoration(labelText: 'Código'))),
                  const SizedBox(width: 12),
                  const Expanded(flex: 2, child: TextField(decoration: InputDecoration(labelText: 'Documento C.I.'))),
                ],
              ),
              const SizedBox(height: 12),
              const TextField(decoration: InputDecoration(labelText: 'Nombre Completo')),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(child: TextField(decoration: InputDecoration(labelText: 'Cargo'))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Departamento'),
                      items: const [
                        DropdownMenuItem(value: 'Administración', child: Text('Administración')),
                        DropdownMenuItem(value: 'Comercial', child: Text('Comercial')),
                        DropdownMenuItem(value: 'Operaciones', child: Text('Operaciones')),
                      ],
                      onChanged: (_) {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Sucursal'),
                items: const [
                  DropdownMenuItem(value: 'LPZ', child: Text('La Paz (LPZ)')),
                ],
                onChanged: (_) {},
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
