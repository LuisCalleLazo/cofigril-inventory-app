import 'dart:async';
import 'package:cofigril_app/models/business/supplier_model.dart';
import 'package:cofigril_app/pages/organizations/dialogs/create_supplier_dialog.dart';
import 'package:cofigril_app/pages/organizations/dialogs/ledger_excel_dialog.dart';
import 'package:cofigril_app/pages/organizations/dialogs/update_supplier_dialog.dart';
import 'package:cofigril_app/pages/organizations/screens/supplier_account_screen.dart';
import 'package:cofigril_app/services/business/supplier_account_service.dart';
import 'package:cofigril_app/services/business/supplier_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/widgets/button/cofi_action_outline_button.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

/// Acciones del menú de más opciones (usado en el header compacto de móvil).
enum _SupplierAction { ledger, add }

class SuppliersPage extends StatefulWidget {
  static String name = 'supplier_page';
  const SuppliersPage({super.key});

  @override
  State<SuppliersPage> createState() => _SuppliersPageState();
}

class _SuppliersPageState extends State<SuppliersPage> {
  // ── Breakpoint móvil (misma lógica que products_page) ────────────────────
  static const double _narrowBreakpoint = 900; // < 900 -> móvil/compacto

  // Keys para conservar el estado de cada filtro al cambiar de layout.
  final List<GlobalKey> _filterKeys = List.generate(1, (_) => GlobalKey());

  bool _showFilters = false; // solo aplica en móvil

  final SupplierService _supplierService = SupplierService();
  final _supplierAccountService = SupplierAccountService();
  final _codeOrNameController = TextEditingController();
  List<SupplierModel> _suppliers = [];
  bool _isLoading = true;
  String? _error;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  Future<void> _loadSuppliers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _supplierService.getAll(
        codeOrName: _codeOrNameController.text,
      );
      setState(() {
        _suppliers = data;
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

  Future<void> _deleteSupplier(SupplierModel s) async {
    final delete = await CofiDialog.confirm(
      context,
      subtitle: "Se eliminará el proveedor: ${s.name}",
    );

    if (delete) {
      await _supplierService.delete(s.id);
      _loadSuppliers();
    }
  }

  Future<void> _showLedgerExcelDialog() => showLedgerExcelDialog(
    context,
    title: 'Debe y haber - Proveedores',
    fileName: 'debe_haber_proveedores.xlsx',
    holdersLabel: 'Proveedores',
    holders: [
      for (final s in _suppliers)
        CofiDropdownItem(id: s.id, label: '${s.supplierCode} - ${s.name}'),
    ],
    onGenerate: _supplierAccountService.getTransactionsExcel,
  );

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
              onPressed: _loadSuppliers,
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
                          tooltip: 'Nuevo Proveedor',
                          icon: const Icon(Icons.add),
                          onPressed: () async {
                            await showDialog(
                              context: context,
                              builder: (_) =>
                                  CreateSupplierDialog(onCreated: _loadSuppliers),
                            );
                          },
                        ),
                        const SizedBox(width: 6),
                        PopupMenuButton<_SupplierAction>(
                          tooltip: 'Más acciones',
                          icon: const Icon(Icons.more_vert),
                          onSelected: (action) =>
                              _runSupplierAction(context, action),
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: _SupplierAction.ledger,
                              child: ListTile(
                                leading: Icon(Icons.table_view_outlined),
                                title: Text('Debe y haber'),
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
                  CofiActionButton(
                    text: "Nuevo Proveedor",
                    icon: Icons.add,
                    onPressed: () async {
                      await showDialog(
                        context: context,
                        builder: (_) =>
                            CreateSupplierDialog(onCreated: _loadSuppliers),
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
                  child: AsaTable<SupplierModel>(
                    data: _suppliers,
                    idGetter: (s) => s.id,
                    striped: false,
                    columns: [
                      AsaTableColumn(
                        key: 'supplierCode',
                        label: 'Código',
                        align: TextAlign.center,
                        textStyle: TextStyle(fontWeight: FontWeight.bold),
                        valueGetter: (s) => s.supplierCode,
                        sortValue: (s) => s.supplierCode,
                      ),
                      AsaTableColumn(
                        key: 'name',
                        label: 'Nombre Comercial',
                        align: TextAlign.center,
                        valueGetter: (s) => s.name,
                        sortValue: (s) => s.name,
                      ),
                      AsaTableColumn(
                        key: 'personName',
                        label: 'Contacto (Persona)',
                        align: TextAlign.center,
                        valueGetter: (s) => s.fullName,
                        sortValue: (s) => s.fullName,
                      ),
                      AsaTableColumn(
                        key: 'rating',
                        label: 'Calificación',
                        align: TextAlign.center,
                        valueGetter: (s) => s.rating.toStringAsFixed(1),
                        sortValue: (s) => s.rating,
                      ),
                      AsaTableColumn(
                        key: 'phone',
                        label: 'Celular',
                        align: TextAlign.center,
                        valueGetter: (s) => s.person.phone.toString(),
                      ),
                    ],
                    actions: [
                      AsaTableAction(
                        label: 'Editar',
                        icon: Icons.edit,
                        onPressed: (s) async {
                          await showDialog(
                            context: context,
                            builder: (_) => UpdateSupplierDialog(
                              supplier: s,
                              onUpdated: _loadSuppliers,
                            ),
                          );
                        },
                      ),
                      AsaTableAction(
                        label: 'Eliminar',
                        icon: Icons.delete,
                        color: Colors.red,
                        onPressed: _deleteSupplier,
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
                                    return SupplierAccountScreen(
                                      supplierId: c.id,
                                      supplierName: c.fullName,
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
                            _loadSuppliers();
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
        hintText: 'Buscar proveedores...',
        prefixIcon: Icon(Icons.search, size: 20),
        isDense: true,
      ),
      onChanged: (v) {
        _codeOrNameController.text = v;
        if (_debounce?.isActive ?? false) _debounce!.cancel();
        _debounce = Timer(
          const Duration(milliseconds: 400),
          () {
            _loadSuppliers();
          },
        );
      },
    );
  }

  /// Ejecuta la acción seleccionada del menú popup (móvil).
  void _runSupplierAction(BuildContext context, _SupplierAction action) {
    switch (action) {
      case _SupplierAction.ledger:
        _showLedgerExcelDialog();
      case _SupplierAction.add:
        showDialog(
          context: context,
          builder: (_) => CreateSupplierDialog(onCreated: _loadSuppliers),
        );
    }
  }
}
