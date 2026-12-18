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
import 'package:cofigril_app/pages/organizations/dialogs/ledger_excel_dialog.dart';
import 'package:cofigril_app/widgets/dialog/pdf_filter_viewer_dialog.dart';
import 'package:cofigril_app/widgets/input/date_range_field.dart';
import 'package:cofigril_app/widgets/dialog/pdf_viewer_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_multi_dropdown_input.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

/// Acciones del menú de más opciones (usado en el header compacto de móvil).
enum _CustomerAction { ledger, balance, accountState, add }

class CustomersPage extends StatefulWidget {
  static String name = "customers_page";
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  // ── Breakpoint móvil (misma lógica que products_page) ────────────────────
  static const double _narrowBreakpoint = 900; // < 900 -> móvil/compacto

  // Keys para conservar el estado de cada filtro al cambiar de layout.
  final List<GlobalKey> _filterKeys = List.generate(1, (_) => GlobalKey());

  bool _showFilters = false; // solo aplica en móvil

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
              DateRangeField(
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

  /// Reporte de pagos por movimiento del cliente (total, pagado y saldo de cada uno).
  void _showTransactionsReportPdfDialog(BuildContext context, CustomerModel c) {
    DateTimeRange? dateRange;

    PdfFilterViewerDialog.show(
      context,
      title: 'Pagos por movimiento - ${c.customerCode} ${c.name}',
      fileName: 'pagos_por_movimiento_${c.customerCode}.pdf',
      filterChild: StatefulBuilder(
        builder: (context, setFilterState) {
          return DateRangeField(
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

  Future<void> _showLedgerExcelDialog() => showLedgerExcelDialog(
    context,
    title: 'Debe y haber - Clientes',
    fileName: 'debe_haber_clientes.xlsx',
    holdersLabel: 'Clientes',
    holders: [
      for (final c in _customers)
        CofiDropdownItem(id: c.id, label: '${c.customerCode} - ${c.name}'),
    ],
    onGenerate: _customerAccountService.getTransactionsExcel,
  );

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
              final width = constraints.maxWidth;

              // ── Mobile: búsqueda + botones al lado (misma fila) ─────
              if (width < _narrowBreakpoint) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: KeyedSubtree(
                            key: _filterKeys[0],
                            child: _buildSearchField(),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton.filledTonal(
                          tooltip: _showFilters
                              ? 'Ocultar filtros'
                              : 'Mostrar filtros',
                          onPressed: () =>
                              setState(() => _showFilters = !_showFilters),
                          icon: Icon(
                            _showFilters
                                ? Icons.filter_list_off
                                : Icons.filter_list,
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton.filled(
                          tooltip: 'Nuevo Cliente',
                          icon: const Icon(Icons.add),
                          onPressed: () async {
                            await showDialog(
                              context: context,
                              builder: (_) =>
                                  CreateCustomerDialog(onCreated: _loadCustomers),
                            );
                          },
                        ),
                        const SizedBox(width: 6),
                        PopupMenuButton<_CustomerAction>(
                          tooltip: 'Más acciones',
                          icon: const Icon(Icons.more_vert),
                          onSelected: (action) =>
                              _runCustomerAction(context, action),
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: _CustomerAction.ledger,
                              child: ListTile(
                                leading: Icon(Icons.table_view_outlined),
                                title: Text('Debe y haber'),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                            PopupMenuItem(
                              value: _CustomerAction.balance,
                              child: ListTile(
                                leading: Icon(Icons.picture_as_pdf),
                                title: Text('Balance de cuentas'),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                            PopupMenuItem(
                              value: _CustomerAction.accountState,
                              child: ListTile(
                                leading: Icon(Icons.picture_as_pdf),
                                title: Text('Estado de cuenta'),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Panel de filtros colapsable (solo el search en mobile)
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      alignment: Alignment.topCenter,
                      child: Visibility(
                        visible: _showFilters,
                        maintainState: true,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: _buildSearchField(),
                        ),
                      ),
                    ),
                  ],
                );
              }

              // ── Tablet / Escritorio ───────────────────────────────────────
              final filters = Wrap(
                spacing: 20,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: 300,
                    child: _buildSearchField(),
                  ),
                ],
              );

              final actions = Wrap(
                alignment: WrapAlignment.end,
                spacing: 20,
                runSpacing: 10,
                children: [
                  CofiActionOutlineButton(
                    text: "Debe y haber",
                    icon: Icons.table_view_outlined,
                    onPressed: _showLedgerExcelDialog,
                  ),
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

  /// Campo de búsqueda reutilizable (mobile y desktop).
  Widget _buildSearchField() {
    return TextField(
      controller: _codeOrNameController,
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
    );
  }

  /// Ejecuta la acción seleccionada del menú popup (móvil).
  void _runCustomerAction(BuildContext context, _CustomerAction action) {
    switch (action) {
      case _CustomerAction.ledger:
        _showLedgerExcelDialog();
      case _CustomerAction.balance:
        _showAccountBalancePdfDialog(context);
      case _CustomerAction.accountState:
        _showAccountStatePdfDialog(context);
      case _CustomerAction.add:
        showDialog(
          context: context,
          builder: (_) => CreateCustomerDialog(onCreated: _loadCustomers),
        );
    }
  }
}
