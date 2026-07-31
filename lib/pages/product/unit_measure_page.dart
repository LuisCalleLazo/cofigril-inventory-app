import 'package:cofigril_app/models/inventory/unit_measure_model.dart';
import 'package:cofigril_app/pages/product/dialogs/create_unit_measure_dialog.dart';
import 'package:cofigril_app/pages/product/dialogs/update_unit_measure_dialog.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

class UnitMeasurePage extends StatefulWidget {
  static String name = 'unit_measure_page';

  const UnitMeasurePage({super.key});

  @override
  State<UnitMeasurePage> createState() => _UnitMeasurePageState();
}

class _UnitMeasurePageState extends State<UnitMeasurePage> {
  final UnitMeasureService _unitMeasureService = UnitMeasureService();
  List<UnitMeasureModel> _unitMeasures = [];
  bool _isLoading = true;

  Future<void> _loadUnitMeasures() async {
    setState(() {
      _isLoading = true;
    });
    if (!mounted) return;

    final products = await _unitMeasureService.getAll();

    if (mounted) {
      setState(() {
        _unitMeasures = products;
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUnitMeasures();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 20,
                    runSpacing: 10,
                    children: [
                      CofiActionButton(
                        icon: Icons.add,
                        text: "Agregar",
                        onPressed: () async {
                          await showDialog(
                            context: context,
                            builder: (_) => const CreateUnitMeasureDialog(),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(10),
            child: AsaTable<UnitMeasureModel>(
              data: _unitMeasures,
              idGetter: (p) => p.id,
              columns: [
                AsaTableColumn(
                  key: "name",
                  label: "Nombre",
                  valueGetter: (p) => p.name,
                  sortValue: (p) => p.name,
                  align: TextAlign.center,
                ),
                AsaTableColumn(
                  key: "abbreviation",
                  label: "Abreviacion",
                  valueGetter: (p) => p.abbreviation,
                  sortValue: (p) => p.abbreviation,
                  align: TextAlign.center,
                  backgroundColorGetter: (p) => Colors.purple,
                ),
                AsaTableColumn(
                  key: "products",
                  label: "Productos Involucrados",
                  valueGetter: (p) => p.products.toString(),
                  sortValue: (p) => p.products,
                  align: TextAlign.center,
                ),
              ],

              actions: [
                AsaTableAction(
                  label: 'Editar',
                  icon: Icons.edit,
                  onPressed: (p) async {
                    await showDialog(
                      context: context,
                      builder: (_) => UpdateUnitMeasureDialog(
                        id: p.id,
                        name: p.name,
                        abbreviation: p.abbreviation,
                      ),
                    );
                  },
                ),
                AsaTableAction(
                  label: 'Eliminar',
                  icon: Icons.delete,
                  color: Colors.red,
                  onPressed: (p) async {
                    final delete = await CofiDialog.confirm(
                      context,
                      subtitle: "Se eliminara la unidad de medida: ${p.name}",
                    );

                    if (delete) {
                      await _unitMeasureService.delete(p.id);
                    }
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
