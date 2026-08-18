import 'package:cofigril_app/models/inventory/movement_model.dart';
import 'package:cofigril_app/pages/inventory/screens/generate_mov_screen.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

class WarehousesMovPage extends StatefulWidget {
  static String name = 'warehouse_mov_page';

  const WarehousesMovPage({super.key});

  @override
  State<WarehousesMovPage> createState() => _WarehousesMovPageState();
}

class _WarehousesMovPageState extends State<WarehousesMovPage> {
  final _movementService = MovementService();
  List<MovementModel> _movements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMovements();
  }

  Future<void> _loadMovements() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final data = await _movementService.getMovements();
      setState(() {
        _movements = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: ListView(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 300,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Buscar nota de movimiento...',
                    prefixIcon: Icon(Icons.search, size: 20),
                    isDense: true,
                  ),
                  onChanged: (v) {},
                ),
              ),

              CofiActionButton(
                icon: Icons.add,
                text: "Agregar",
                onPressed: () async {
                  final result = await Navigator.of(context).push<bool>(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) {
                        return const GenerateMovScreen();
                      },
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                            const begin = Offset(1.0, 0.0);
                            const end = Offset.zero;
                            const curve = Curves.easeInOut;

                            final tween = Tween(
                              begin: begin,
                              end: end,
                            ).chain(CurveTween(curve: curve));

                            return SlideTransition(
                              position: animation.drive(tween),
                              child: child,
                            );
                          },
                      transitionDuration: const Duration(milliseconds: 350),
                    ),
                  );

                  if (result == true) {
                    // TODO: recargar lista cuando esté implementada la API de listar movimientos
                  }
                },
              ),
            ],
          ),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: AsaTable<MovementModel>(
                      data: _movements,
                      idGetter: (p) => p.id,
                      columns: [
                        AsaTableColumn(
                          key: 'number',
                          label: 'Numero',
                          align: TextAlign.center,
                          valueGetter: (p) => p.number.toString(),
                          sortValue: (p) => p.number,
                        ),
                        AsaTableColumn(
                          key: 'reason',
                          label: 'Observaciones',
                          align: TextAlign.center,
                          valueGetter: (p) => p.reason,
                          sortValue: (p) => p.reason,
                        ),
                        AsaTableColumn(
                          key: 'documentDate',
                          label: 'Fecha de documento',
                          align: TextAlign.center,
                          valueGetter: (p) => p.documentDate,
                          sortValue: (p) => p.documentDate,
                        ),
                        AsaTableColumn(
                          key: 'voucherType',
                          label: 'Tipo de documento',
                          align: TextAlign.center,
                          valueGetter: (p) => p.voucherType,
                          sortValue: (p) => p.voucherType,
                        ),
                        AsaTableColumn(
                          key: 'employee',
                          label: 'Empleado',
                          align: TextAlign.center,
                          valueGetter: (p) => p.employee,
                          sortValue: (p) => p.employee,
                        ),
                      ],
                      actions: [
                        // AsaTableAction(
                        //   label: 'Editar',
                        //   icon: Icons.edit,
                        //   onPressed: (p) async {
                        //     await showDialog(
                        //       context: context,
                        //       builder: (_) => UpdateSubsidiaryDialog(
                        //         id: p.id,
                        //         address: p.address ?? "",
                        //         country: LocationHelper.getCountryId(p.country) ?? 1,
                        //         city: LocationHelper.getDepartmentId(p.city) ?? 1,
                        //       ),
                        //     );
                        //     await _loadSubsidiaries();
                        //   },
                        // ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
