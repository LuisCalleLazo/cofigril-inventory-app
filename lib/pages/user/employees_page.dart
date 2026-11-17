import 'dart:async';
import 'package:cofigril_app/models/business/employee_model.dart';
import 'package:cofigril_app/pages/user/dialogs/create_employee_dialog.dart';
import 'package:cofigril_app/pages/user/dialogs/update_employee_dialog.dart';
import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

class EmployeesPage extends StatefulWidget {
  static String name = "employees_page";
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  final EmployeeService _employeeService = EmployeeService();
  final _nameController = TextEditingController();
  List<EmployeeModel> _employees = [];
  bool _isLoading = true;
  String? _error;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadEmployees() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _employeeService.getAll(_nameController.text);
      if (!mounted) return;
      setState(() {
        _employees = data;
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

  Future<void> _deleteEmployee(EmployeeModel e) async {
    final deleted = await CofiDialog.confirmAsync(
      context,
      subtitle: "Se eliminará el empleado: ${e.fullName}",
      confirmText: 'Eliminar',
      onConfirm: () => _employeeService.delete(e.id),
    );

    if (deleted) await _loadEmployees();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error: $_error', style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadEmployees,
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 768;

              final filters = Wrap(
                spacing: 20,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: isNarrow ? double.infinity : 300,
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        hintText: 'Buscar Empleados ...',
                        prefixIcon: Icon(Icons.search, size: 20),
                        isDense: true,
                      ),
                      onChanged: (v) {
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(
                          const Duration(milliseconds: 400),
                          () {
                            _loadEmployees();
                          },
                        );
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
                    text: "Nuevo Empleado",
                    icon: Icons.add,
                    onPressed: () async {
                      final created = await showDialog<bool>(
                        context: context,
                        builder: (_) => const CreateEmployeeDialog(),
                      );
                      if (created == true) {
                        _nameController.clear();
                        await _loadEmployees();
                      }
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

        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: AsaTable<EmployeeModel>(
                    data: _employees,
                    idGetter: (e) => e.id,
                    columns: [
                      AsaTableColumn(
                        key: 'fullName',
                        label: 'Nombre Completo',
                        align: TextAlign.center,
                        valueGetter: (e) => e.fullName,
                        sortValue: (e) => e.fullName,
                      ),
                      AsaTableColumn(
                        key: 'ci',
                        label: 'CI',
                        align: TextAlign.center,
                        valueGetter: (e) => e.person.ci,
                        sortValue: (e) => e.person.ci,
                      ),
                      AsaTableColumn(
                        key: 'position',
                        label: 'Cargo',
                        align: TextAlign.center,
                        valueGetter: (e) => e.position,
                        sortValue: (e) => e.position,
                      ),
                      AsaTableColumn(
                        key: 'departament',
                        label: 'Departamento',
                        align: TextAlign.center,
                        valueGetter: (e) => e.departament,
                        sortValue: (e) => e.departament,
                      ),
                      AsaTableColumn(
                        key: 'hireDate',
                        label: 'Fecha Contratación',
                        align: TextAlign.center,
                        valueGetter: (e) =>
                            "${e.hireDate.day}/${e.hireDate.month}/${e.hireDate.year}",
                        sortValue: (e) => e.hireDate,
                      ),
                    ],
                    actions: [
                      AsaTableAction(
                        label: 'Editar',
                        icon: Icons.edit,
                        onPressed: (e) async {
                          await showDialog(
                            context: context,
                            builder: (_) => UpdateEmployeeDialog(
                              employee: e,
                              onUpdated: _loadEmployees,
                            ),
                          );
                        },
                      ),
                      AsaTableAction(
                        label: 'Eliminar',
                        icon: Icons.delete,
                        color: Colors.red,
                        onPressed: _deleteEmployee,
                      ),
                    ],
                  ),
                ),
              ),
      ],
    );
  }
}
