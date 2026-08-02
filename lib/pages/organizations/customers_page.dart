import 'package:cofigril_app/models/business/customer_model.dart';
import 'package:cofigril_app/pages/organizations/dialogs/create_customer_dialog.dart';
import 'package:cofigril_app/pages/organizations/dialogs/update_customer_dialog.dart';
import 'package:cofigril_app/services/business/customer_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

class CustomersPage extends StatefulWidget {
  static String name = "customers_page";
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final CustomerService _customerService = CustomerService();
  List<CustomerModel> _customers = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _customerService.getAll();
      setState(() {
        _customers = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        debugPrint(e.toString());
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteCustomer(CustomerModel c) async {
    final delete = await CofiDialog.confirm(
      context,
      subtitle: "Se eliminará el cliente: ${c.name}",
    );

    if (delete) {
      await _customerService.delete(c.id);
      _loadCustomers();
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
              onPressed: _loadCustomers,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Clientes (${_customers.length})',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              CofiActionButton(
                text: "Nuevo Cliente",
                icon: Icons.add,
                onPressed: () async {
                  await showDialog(
                    context: context,
                    builder: (_) =>
                        CreateCustomerDialog(onCreated: _loadCustomers),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: AsaTable<CustomerModel>(
              data: _customers,
              idGetter: (c) => c.id,
              striped: false,
              columns: [
                AsaTableColumn(
                  key: 'customerCode',
                  label: 'Código',
                  align: TextAlign.center,
                  textStyle: TextStyle(fontWeight: FontWeight.bold),
                  valueGetter: (c) => c.customerCode,
                  sortValue: (c) => c.customerCode,
                ),
                AsaTableColumn(
                  key: 'name',
                  label: 'Nombre Comercial',
                  align: TextAlign.center,
                  valueGetter: (c) => c.name,
                  sortValue: (c) => c.name,
                ),
                AsaTableColumn(
                  key: 'personName',
                  label: 'Contacto (Persona)',
                  align: TextAlign.center,
                  valueGetter: (c) => c.fullName,
                  sortValue: (c) => c.fullName,
                ),
                AsaTableColumn(
                  key: 'taxNumber',
                  label: 'NIT / Nro. Impuesto',
                  align: TextAlign.center,
                  valueGetter: (c) => c.taxNumber,
                  sortValue: (c) => c.taxNumber,
                ),
                AsaTableColumn(
                  key: 'phone',
                  label: 'Celular',
                  align: TextAlign.center,
                  valueGetter: (c) => c.person.phone.toString(),
                ),
              ],
              actions: [
                AsaTableAction(
                  label: 'Editar',
                  icon: Icons.edit,
                  onPressed: (c) async {
                    await showDialog(
                      context: context,
                      builder: (_) => UpdateCustomerDialog(
                        customer: c,
                        onUpdated: _loadCustomers,
                      ),
                    );
                  },
                ),
                AsaTableAction(
                  label: 'Eliminar',
                  icon: Icons.delete,
                  color: Colors.red,
                  onPressed: _deleteCustomer,
                ),
                AsaTableAction(
                  label: 'Ver cuenta',
                  icon: Icons.account_balance,
                  color: Colors.greenAccent,
                  onPressed: _deleteCustomer,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
