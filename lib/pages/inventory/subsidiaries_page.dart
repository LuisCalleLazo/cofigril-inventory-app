import 'package:cofigril_app/models/inventory/subsidiary_model.dart';
import 'package:cofigril_app/pages/inventory/dialog/create_subsidiary_dialog.dart';
import 'package:cofigril_app/pages/inventory/dialog/update_subsidiary_dialog.dart';
import 'package:cofigril_app/services/inventory/subsidiary_service.dart';
import 'package:cofigril_app/utils/currency_helper.dart';
import 'package:cofigril_app/utils/location_helper.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

class SubsidiariesPage extends StatefulWidget {
  static String name = "subsidiaries_page";
  const SubsidiariesPage({super.key});

  @override
  State<SubsidiariesPage> createState() => _SubsidiariesPageState();
}

class _SubsidiariesPageState extends State<SubsidiariesPage> {
  final _subsidiaryService = SubsidiaryService();
  List<SubsidiaryModel> _subsidiaries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSubsidiaries();
  }

  Future<void> _loadSubsidiaries() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final data = await _subsidiaryService.getAll();
      setState(() {
        _subsidiaries = data;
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
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CofiActionButton(
                text: "Agregar sucursal",
                icon: Icons.add,
                onPressed: () async {
                  final created = await showDialog<bool>(
                    context: context,
                    builder: (_) => const CreateSubsidiaryDialog(),
                  );
                  if (created == true) await _loadSubsidiaries();
                },
              ),
            ],
          ),
        ),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: AsaTable<SubsidiaryModel>(
              data: _subsidiaries,
              idGetter: (p) => p.id,
              columns: [
                AsaTableColumn(
                  key: 'address',
                  label: 'Direccion',
                  align: TextAlign.center,
                  valueGetter: (p) => p.address ?? "SIN DIRECCION",
                  sortValue: (p) => p.address ?? "SIN DIRECCION",
                ),
                AsaTableColumn(
                  key: 'city',
                  label: 'Ciudad',
                  align: TextAlign.center,
                  valueGetter: (p) => p.cityName,
                  sortValue: (p) => p.cityName,
                ),
                AsaTableColumn(
                  key: 'country',
                  label: 'Pais',
                  align: TextAlign.center,
                  valueGetter: (p) => CurrencyHelper.getCountryName(p.country),
                  backgroundColorGetter: (p) =>
                      CurrencyHelper.getCountryColor(p.country),
                  sortValue: (p) => p.country,
                ),
              ],
              actions: [
                AsaTableAction(
                  label: 'Editar',
                  icon: Icons.edit,
                  onPressed: (p) async {
                    final updated = await showDialog<bool>(
                      context: context,
                      builder: (_) => UpdateSubsidiaryDialog(
                        id: p.id,
                        address: p.address ?? "",
                        country: LocationHelper.getCountryId(p.country) ?? 1,
                        city: LocationHelper.getDepartmentId(p.city) ?? 1,
                        latitude: p.latitude,
                        longitude: p.longitude,
                      ),
                    );
                    if (updated == true) await _loadSubsidiaries();
                  },
                ),
                AsaTableAction(
                  label: 'Eliminar',
                  icon: Icons.delete,
                  color: Colors.red,
                  onPressed: (p) async {
                    final delete = await CofiDialog.confirm(
                      context,
                      subtitle: "Se eliminara la sucursal: ${p.address}",
                    );

                    if (!delete) return;
                    try {
                      await _subsidiaryService.delete(p.id);
                      await _loadSubsidiaries();
                    } catch (_) {
                      // El error (ej. tiene almacenes activos) ya se muestra con un toast
                    }
                  },
                ),
                // AsaTableAction(
                //   label: 'Relaciones',
                //   icon: Icons.account_tree,
                //   color: Colors.green,
                //   onPressed: (p) => print('ver ${p.id}'),
                // ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
