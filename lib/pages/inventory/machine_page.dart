import 'dart:async';

import 'package:cofigril_app/models/inventory/machine_model.dart';
import 'package:cofigril_app/pages/inventory/dialog/create_machine_dialog.dart';
import 'package:cofigril_app/pages/inventory/dialog/update_machine_dialog.dart';
import 'package:cofigril_app/services/inventory/machine_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_text_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

class MachinesPage extends StatefulWidget {
  static String name = 'machines_page';
  const MachinesPage({super.key});

  @override
  State<MachinesPage> createState() => _MachinesPageState();
}

class _MachinesPageState extends State<MachinesPage> {
  final MachineService _machineService = MachineService();
  final _searchController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();

  List<MachineModel> _machines = [];
  List<String> _brands = [];
  List<String> _models = [];

  bool _isLoading = true;
  bool _loadingBrands = true;
  bool _loadingModels = true;
  Timer? _debounce;

  Future<void> _loadMachines() async {
    setState(() {
      _isLoading = true;
    });

    if (!mounted) return;

    final machines = await _machineService.getAll(
      search: _searchController.text.isNotEmpty ? _searchController.text : null,
    );

    if (mounted) {
      setState(() {
        _machines = machines;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadBrands() async {
    setState(() {
      _loadingBrands = true;
    });

    if (!mounted) return;

    final brands = await _machineService.getBrands();

    if (mounted) {
      setState(() {
        _brands = brands;
        _loadingBrands = false;
      });
    }
  }

  Future<void> _loadModels() async {
    setState(() {
      _loadingModels = true;
    });

    if (!mounted) return;

    final models = await _machineService.getModels();

    if (mounted) {
      setState(() {
        _models = models;
        _loadingModels = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadMachines();
    _loadBrands();
    _loadModels();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 768;

              final filters = Wrap(
                spacing: 20,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: isNarrow ? double.infinity : 300,
                    child: CofiTextInput(
                      controller: _searchController,
                      labelText: 'Buscar máquina...',
                      hintText: 'Buscar por código o nombre...',
                      prefixIcon: Icons.search,
                      onChanged: (v) {
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(
                          const Duration(milliseconds: 400),
                          () {
                            _loadMachines();
                          },
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: isNarrow ? double.infinity : 300,
                    child: CofiDropdownTextInput(
                      suggestions: _brands,
                      isLoading: _loadingBrands,
                      label: 'Filtrar por marca',
                      prefixIcon: Icons.branding_watermark,
                      hint: 'Todas las marcas',
                      onChanged: (value) {
                        // Implementar filtro por marca si se desea
                      },
                    ),
                  ),
                  SizedBox(
                    width: isNarrow ? double.infinity : 300,
                    child: CofiDropdownTextInput(
                      suggestions: _models,
                      isLoading: _loadingModels,
                      label: 'Filtrar por modelo',
                      prefixIcon: Icons.model_training,
                      hint: 'Todos los modelos',
                      onChanged: (value) {
                        // Implementar filtro por modelo si se desea
                      },
                    ),
                  ),
                ],
              );

              final actions = Wrap(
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
                        builder: (_) => const CreateMachineDialog(),
                      );

                      await _loadMachines();
                      await _loadBrands();
                      await _loadModels();
                    },
                  ),
                ],
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [filters, const SizedBox(height: 10), actions],
                );
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: filters),
                  actions,
                ],
              );
            },
          ),
        ),

        // Datos de máquinas
        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: AsaPaginatedTable<MachineModel>(
                    data: _machines,
                    maxHeight: 800,
                    idGetter: (m) => m.id,
                    columns: [
                      AsaTableColumn(
                        key: "code",
                        label: "Código",
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        valueGetter: (m) => m.code,
                        sortValue: (m) => m.code,
                        align: TextAlign.center,
                      ),
                      AsaTableColumn(
                        key: "name",
                        label: "Nombre",
                        valueGetter: (m) => m.name,
                        sortValue: (m) => m.name,
                        align: TextAlign.center,
                      ),
                      AsaTableColumn(
                        key: "brand",
                        label: "Marca",
                        valueGetter: (m) => m.brand ?? '-',
                        sortValue: (m) => m.brand ?? '',
                        align: TextAlign.center,
                      ),
                      AsaTableColumn(
                        key: "model",
                        label: "Modelo",
                        valueGetter: (m) => m.model ?? '-',
                        sortValue: (m) => m.model ?? '',
                        align: TextAlign.center,
                      ),
                      AsaTableColumn(
                        key: "serial_number",
                        label: "N° Serie",
                        valueGetter: (m) => m.serialNumber ?? '-',
                        sortValue: (m) => m.serialNumber ?? '',
                        align: TextAlign.center,
                      ),
                      AsaTableColumn(
                        key: "acquisition_date",
                        label: "Fecha Adquisición",
                        valueGetter: (m) {
                          if (m.acquisitionDate == null) return '-';
                          return '${m.acquisitionDate!.day}/${m.acquisitionDate!.month}/${m.acquisitionDate!.year}';
                        },
                        sortValue: (m) => m.acquisitionDate ?? DateTime(1900),
                        align: TextAlign.center,
                      ),
                      AsaTableColumn(
                        key: "decommission_date",
                        label: "Fecha Baja",
                        valueGetter: (m) {
                          if (m.decommissionDate == null) return '-';
                          return '${m.decommissionDate!.day}/${m.decommissionDate!.month}/${m.decommissionDate!.year}';
                        },
                        sortValue: (m) => m.decommissionDate ?? DateTime(1900),
                        align: TextAlign.center,
                      ),
                    ],
                    actions: [
                      AsaTableAction(
                        label: 'Editar',
                        icon: Icons.edit,
                        onPressed: (m) async {
                          await showDialog(
                            context: context,
                            builder: (_) => UpdateMachineDialog(machine: m),
                          );

                          await _loadMachines();
                          await _loadBrands();
                          await _loadModels();
                        },
                      ),
                      AsaTableAction(
                        label: 'Eliminar',
                        icon: Icons.delete,
                        color: Colors.red,
                        onPressed: (m) async {
                          final delete = await CofiDialog.confirm(
                            context,
                            subtitle:
                                "Se eliminará la máquina: ${m.code} - ${m.name}",
                          );

                          if (!delete) return;
                          try {
                            await _machineService.delete(m.id);
                            await _loadMachines();
                            await _loadBrands();
                            await _loadModels();
                          } catch (_) {
                            // El error ya se muestra con un toast desde BaseService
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
