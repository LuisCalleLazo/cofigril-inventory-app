import 'dart:async';

import 'package:cofigril_app/models/business/customer_model.dart';
import 'package:cofigril_app/pages/organizations/dialogs/create_customer_dialog.dart';
import 'package:cofigril_app/pages/organizations/dialogs/update_customer_dialog.dart';
import 'package:cofigril_app/pages/organizations/screens/customer_account_screen.dart';
import 'package:cofigril_app/services/business/customer_account_service.dart';
import 'package:cofigril_app/services/business/customer_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/button/cofi_action_outline_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/dialog/pdf_filter_viewer_dialog.dart';
import 'package:cofigril_app/widgets/dialog/pdf_viewer_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_multi_dropdown_input.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomersPage extends StatefulWidget {
  static String name = "customers_page";
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final CustomerService _customerService = CustomerService();
  final _customerAccountService = CustomerAccountService();
  final _codeOrNameController = TextEditingController();
  List<CustomerModel> _customers = [];
  bool _isLoading = true;
  String? _error;
  Timer? _debounce;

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
      final data = await _customerService.getAll(
        name: _codeOrNameController.text,
      );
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

  void _showAccountStatePdfDialog(BuildContext context) {
    Set<int> selectedCustomers = {};
    DateTimeRange? dateRange;

    final customerItems = _customers
        .map(
          (c) => CofiDropdownItem(
            id: c.id,
            label: '${c.customerCode} - ${c.name}',
          ),
        )
        .toList();

    PdfFilterViewerDialog.show(
      context,
      title: 'Estado de Cuenta - Clientes',
      fileName: 'estado_de_cuenta_clientes.pdf',
      filterChild: StatefulBuilder(
        builder: (context, setFilterState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CofiMultiDropdownInput(
                items: customerItems,
                label: 'Clientes',
                hint: 'Todos los clientes',
                prefixIcon: Icons.people_outline,
                initialValue: selectedCustomers,
                onChanged: (val) {
                  setFilterState(() => selectedCustomers = val ?? {});
                },
              ),
              const SizedBox(height: 16),
              _buildDateRangeField(
                context,
                dateRange: dateRange,
                onChanged: (val) => setFilterState(() => dateRange = val),
              ),
            ],
          );
        },
      ),
      onGeneratePdf: () async {
        return await _customerAccountService.getAccountStatePdf(
          customersId: selectedCustomers.isEmpty
              ? null
              : selectedCustomers.toList(),
          startDate: dateRange?.start,
          endDate: dateRange?.end,
        );
      },
    );
  }

  /// Campo "Rango de fechas" reutilizado por los dialogs de reportes.
  Widget _buildDateRangeField(
    BuildContext context, {
    required DateTimeRange? dateRange,
    required ValueChanged<DateTimeRange?> onChanged,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    String dateText = 'Todas las fechas';
    if (dateRange != null) {
      final start = DateFormat('dd/MM/yyyy').format(dateRange.start);
      final end = DateFormat('dd/MM/yyyy').format(dateRange.end);
      dateText = '$start - $end';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rango de fechas',
          style: theme.textTheme.labelMedium?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final now = DateTime.now();
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(now.year - 10),
              lastDate: DateTime(now.year + 2),
              initialDateRange: dateRange,
            );
            if (picked != null) onChanged(picked);
          },
          borderRadius: BorderRadius.circular(10),
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.date_range_outlined, size: 20),
              suffixIcon: dateRange != null
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () => onChanged(null),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(dateText),
          ),
        ),
      ],
    );
  }

  /// Reporte de pagos por movimiento del cliente (total, pagado y saldo de cada uno).
  void _showTransactionsReportPdfDialog(BuildContext context, CustomerModel c) {
    DateTimeRange? dateRange;

    PdfFilterViewerDialog.show(
      context,
      title: 'Pagos por movimiento - ${c.customerCode} ${c.name}',
      fileName: 'pagos_por_movimiento_${c.customerCode}.pdf',
      filterChild: StatefulBuilder(
        builder: (context, setFilterState) {
          return _buildDateRangeField(
            context,
            dateRange: dateRange,
            onChanged: (val) => setFilterState(() => dateRange = val),
          );
        },
      ),
      onGeneratePdf: () async {
        return await _customerAccountService.getTransactionsReportPdf(
          c.id,
          startDate: dateRange?.start,
          endDate: dateRange?.end,
        );
      },
    );
  }

  Future<void> _showAccountBalancePdfDialog(BuildContext context) async {
    await PdfViewerDialog.show(
      context,
      loadPdf: () => _customerAccountService.getAccountBalancePdf(),
      title: 'Balance de cuentas',
      fileName: 'balance_de_cuentas.pdf',
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _codeOrNameController.dispose();
    super.dispose();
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
                      decoration: const InputDecoration(
                        hintText: 'Buscar clientes...',
                        prefixIcon: Icon(Icons.search, size: 20),
                        isDense: true,
                      ),
                      onChanged: (v) {
                        _codeOrNameController.text = v;
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(
                          const Duration(milliseconds: 400),
                          () {
                            _loadCustomers();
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
                  CofiActionOutlineButton(
                    text: "Balance de cuentas",
                    icon: Icons.picture_as_pdf,
                    onPressed: () async {
                      await _showAccountBalancePdfDialog(context);
                    },
                  ),
                  CofiActionOutlineButton(
                    text: "Estado de cuenta",
                    icon: Icons.picture_as_pdf,
                    onPressed: () => _showAccountStatePdfDialog(context),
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
                        label: 'Pagos por movimiento',
                        icon: Icons.receipt_long,
                        onPressed: (c) =>
                            _showTransactionsReportPdfDialog(context, c),
                      ),

                      AsaTableAction(
                        label: 'Ver cuenta',
                        icon: Icons.account_balance,
                        color: Colors.greenAccent,
                        onPressed: (c) async {
                          final result = await Navigator.of(context).push<bool>(
                            PageRouteBuilder(
                              pageBuilder:
                                  (context, animation, secondaryAnimation) {
                                    return CustomerAccountScreen(
                                      customerId: c.id,
                                      customerName: c.fullName,
                                    );
                                  },
                              transitionsBuilder:
                                  (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    const begin = Offset(1.0, 0.0);
                                    const end = Offset.zero;
                                    final tween = Tween(begin: begin, end: end)
                                        .chain(
                                          CurveTween(curve: Curves.easeInOut),
                                        );
                                    return SlideTransition(
                                      position: animation.drive(tween),
                                      child: child,
                                    );
                                  },
                              transitionDuration: const Duration(
                                milliseconds: 350,
                              ),
                            ),
                          );

                          if (result == true) {
                            _loadCustomers();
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
