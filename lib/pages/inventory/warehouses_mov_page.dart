import 'dart:async';
import 'package:cofigril_app/models/inventory/movement_model.dart';
import 'package:cofigril_app/models/inventory/voucher_type_model.dart';
// import 'package:cofigril_app/pages/inventory/screens/historic_mov/historic_mov_screen.dart';
import 'package:cofigril_app/pages/inventory/screens/update_mov/update_mov_screen.dart';
import './screens/generate_mov/generate_mov_screen.dart';
import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/services/inventory/voucher_type_service.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:cofigril_app/services/inventory/unit_measure_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/dialog/pdf_filter_viewer_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_multi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_object_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_object_dropdown_input.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

class WarehousesMovPage extends StatefulWidget {
  static String name = 'warehouse_mov_page';

  const WarehousesMovPage({super.key});

  @override
  State<WarehousesMovPage> createState() => _WarehousesMovPageState();
}

class _WarehousesMovPageState extends State<WarehousesMovPage> {
  // ── Servicios ────────────────────────────────────────────────────────────
  final _movementService = MovementService();
  final _employeeService = EmployeeService();
  final _voucherTypeService = VoucherTypeService();
  final _unitMeasureService = UnitMeasureService();

  List<CofiDropdownItem> _unitMeasures = [];

  // ── Estado de la lista ───────────────────────────────────────────────────
  List<MovementModel> _movements = [];
  bool _isLoading = true;

  // ── Filtros ──────────────────────────────────────────────────────────────
  final _searchController = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;
  int? _selectedEmployeeId;
  int _selectedVoucherId = 1;
  List<CofiDropdownItem> _employees = [];
  List<VoucherTypeModel> _voucherTypes = [];
  bool _employeesLoading = true;
  bool _voucherTypesLoading = true;

  Timer? _debounce;

  // ── Ciclo de vida ────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _loadUnitMeasures();
    _loadMovements();
    _loadVoucherTypes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // ── Carga de empleados ───────────────────────────────────────────────────
  Future<void> _loadEmployees() async {
    try {
      final list = await _employeeService.getList(null);
      if (mounted) setState(() => _employees = list);
    } finally {
      if (mounted) setState(() => _employeesLoading = false);
    }
  }

  Future<void> _loadVoucherTypes() async {
    try {
      final list = await _voucherTypeService.getAll();
      if (mounted) setState(() => _voucherTypes = list);
    } finally {
      if (mounted) setState(() => _voucherTypesLoading = false);
    }
  }

  // ── Carga de unidades de medida ──────────────────────────────────────────
  Future<void> _loadUnitMeasures() async {
    try {
      final list = await _unitMeasureService.getList();
      if (mounted) setState(() => _unitMeasures = list);
    } catch (_) {}
  }

  // ── Carga de movimientos (con filtros) ───────────────────────────────────
  Future<void> _loadMovements() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await _movementService.getMovements(
        search: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        from: _fromDate,
        to: _toDate,
        employeeId: _selectedEmployeeId,
        voucherTypeId: _selectedVoucherId,
      );
      if (mounted) setState(() => _movements = data);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Debounce para el campo de búsqueda ───────────────────────────────────
  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _loadMovements);
  }

  void _onVoucherTypeChanged(VoucherTypeModel voucherType) {
    setState(() {
      _selectedVoucherId = voucherType.id;
    });
  }

  // ── Selector de fecha ────────────────────────────────────────────────────
  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? _fromDate : _toDate) ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _fromDate = picked;
      } else {
        _toDate = picked;
      }
    });
    _loadMovements();
  }

  String _fmtDate(DateTime? d) {
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }

  // ── UI ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: ListView(
        children: [
          // ── Barra de filtros ──────────────────────────────────────────
          _buildFilterBar(cs),
          const SizedBox(height: 20),

          // ── Tabla ─────────────────────────────────────────────────────
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : AsaTable<MovementModel>(
                  data: _movements,
                  idGetter: (p) => p.id,
                  columns: [
                    AsaTableColumn(
                      key: 'number',
                      label: 'Número',
                      align: TextAlign.center,
                      valueGetter: (p) => p.number.toString(),
                      sortValue: (p) => p.number,
                    ),
                    AsaTableColumn(
                      key: 'warehouse',
                      label: 'Almacen',
                      align: TextAlign.center,
                      valueGetter: (p) => p.warehouse,
                      sortValue: (p) => p.warehouse,
                    ),
                    AsaTableColumn(
                      key: 'voucherType',
                      label: 'Tipo de documento',
                      align: TextAlign.center,
                      valueGetter: (p) => p.voucherType,
                      sortValue: (p) => p.voucherType,
                    ),
                    AsaTableColumn(
                      key: 'documentDate',
                      label: 'Fecha de documento',
                      align: TextAlign.center,
                      valueGetter: (p) => p.documentDate,
                      sortValue: (p) => p.documentDate,
                    ),
                    AsaTableColumn(
                      key: 'employee',
                      label: 'Empleado encargado',
                      align: TextAlign.center,
                      valueGetter: (p) => p.employee,
                      sortValue: (p) => p.employee,
                    ),
                    AsaTableColumn(
                      key: 'refMovement',
                      label: 'Referencia',
                      align: TextAlign.center,
                      valueGetter: (p) => p.refMovement,
                      sortValue: (p) => p.refMovement,
                    ),
                    AsaTableColumn(
                      key: 'quantity',
                      label: 'Cantidad [ KG / GRS ]',
                      align: TextAlign.center,
                      valueGetter: (p) => p.quantity.toString(),
                      sortValue: (p) => p.quantity,
                    ),
                    if (_selectedVoucherId != 1)
                      AsaTableColumn(
                        key: 'total',
                        label: 'Monto total [Bs]',
                        align: TextAlign.center,
                        valueGetter: (p) => p.totalAmount.toString(),
                        sortValue: (p) => p.totalAmount,
                      ),
                  ],
                  actions: [
                    AsaTableAction(
                      label: 'Ver Documento',
                      icon: Icons.picture_as_pdf,
                      color: Colors.orange,
                      onPressed: (p) async {
                        // Si aún no se cargaron las unidades, cargar ahora
                        if (_unitMeasures.isEmpty) {
                          await _loadUnitMeasures();
                        }
                        if (!context.mounted) return;

                        Set<int> selectedUnits = {};
                        // Capturamos la lista en este momento (ya cargada)
                        final unitItems = List.of(_unitMeasures);

                        PdfFilterViewerDialog.show(
                          context,
                          title: 'Movimiento N° ${p.number}',
                          fileName: 'movimiento_${p.number}.pdf',
                          visualizeButtonText: 'Generar PDF',
                          filterChild: StatefulBuilder(
                            builder: (ctx, setFilterState) {
                              return CofiMultiDropdownInput(
                                items: unitItems,
                                label: 'Unidades de medida',
                                hint: 'Todas las unidades',
                                prefixIcon: Icons.straighten_outlined,
                                initialValue: selectedUnits,
                                onChanged: (val) {
                                  setFilterState(
                                    () => selectedUnits = val ?? {},
                                  );
                                },
                              );
                            },
                          ),
                          onGeneratePdf: () async {
                            return await _movementService.getPdf(
                              p.id,
                              unitMeasures: selectedUnits.isEmpty
                                  ? null
                                  : selectedUnits.toList(),
                            );
                          },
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
                          subtitle: "Se eliminara el documento: ${p.number}",
                        );

                        if (delete) {
                          await _movementService.delete(p.id);
                        }
                        await _loadMovements();
                      },
                    ),
                    AsaTableAction(
                      label: 'Editar',
                      icon: Icons.edit,
                      color: Colors.blueAccent,
                      onPressed: (p) async {
                        final result = await Navigator.of(context).push<bool>(
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) {
                                  return UpdateMovScreen(
                                    movementId: p.id,
                                    number: p.number,
                                    voucherType: p.voucherType,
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
                                  final tween = Tween(
                                    begin: begin,
                                    end: end,
                                  ).chain(CurveTween(curve: Curves.easeInOut));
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
                          _loadMovements();
                        }
                      },
                    ),
                    // AsaTableAction(
                    //   label: 'Ver historicos',
                    //   icon: Icons.history,
                    //   onPressed: (p) async {
                    //     final result = await Navigator.of(context).push<bool>(
                    //       PageRouteBuilder(
                    //         pageBuilder:
                    //             (context, animation, secondaryAnimation) {
                    //               return HistoricMovScreen(
                    //                 movementId: p.id,
                    //                 number: p.number,
                    //                 voucherType: p.voucherType,
                    //               );
                    //             },
                    //         transitionsBuilder:
                    //             (
                    //               context,
                    //               animation,
                    //               secondaryAnimation,
                    //               child,
                    //             ) {
                    //               const begin = Offset(1.0, 0.0);
                    //               const end = Offset.zero;
                    //               final tween = Tween(
                    //                 begin: begin,
                    //                 end: end,
                    //               ).chain(CurveTween(curve: Curves.easeInOut));
                    //               return SlideTransition(
                    //                 position: animation.drive(tween),
                    //                 child: child,
                    //               );
                    //             },
                    //         transitionDuration: const Duration(
                    //           milliseconds: 350,
                    //         ),
                    //       ),
                    //     );
                    //     if (result == true) {
                    //       _loadMovements();
                    //     }
                    //   },
                    // ),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(ColorScheme cs) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 768;
        return isWide ? _buildWideFilterBar(cs) : _buildNarrowFilterBar(cs);
      },
    );
  }

  // ── Versión ancha (desktop) ──────────────────────────────────────────────
  Widget _buildWideFilterBar(ColorScheme cs) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 2, child: _searchField()),
        const SizedBox(width: 10),
        SizedBox(width: 300, child: _voucherTypeDropdown()),
        const SizedBox(width: 10),
        Expanded(flex: 1, child: _fromDateChip(cs)),
        const SizedBox(width: 8),
        Expanded(flex: 1, child: _toDateChip(cs)),
        const SizedBox(width: 10),
        SizedBox(width: 300, child: _employeeDropdown()),
        const SizedBox(width: 10),
        _addButton(),
      ],
    );
  }

  Widget _buildNarrowFilterBar(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _searchField(),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SizedBox(width: 260, child: _voucherTypeDropdown()),
            SizedBox(width: 160, child: _fromDateChip(cs)),
            SizedBox(width: 160, child: _toDateChip(cs)),
            SizedBox(width: 260, child: _employeeDropdown()),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: _addButton()),
      ],
    );
  }

  // ── Sub-widgets extraídos para reusar en ambos layouts ───────────────────
  Widget _searchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Buscar movimiento...',
        prefixIcon: const Icon(Icons.search, size: 20),
        isDense: true,
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, size: 18),
                onPressed: () {
                  _searchController.clear();
                  _loadMovements();
                },
              )
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
      onChanged: _onSearchChanged,
    );
  }

  Widget _voucherTypeDropdown() {
    return CofiObjectDropdownInput<VoucherTypeModel>(
      items: CofiObjectDropdownItem.fromObjectList<VoucherTypeModel>(
        _voucherTypes,
        idSelector: (p) => p.id,
        labelSelector: (p) => "${p.code} - ${p.name}",
        subtitleSelector: (p) => p.voucherCategory == VoucherCategoryEnum.income
            ? "INGRESO"
            : "SALIDA",
      ),
      label: 'Tipo de movimiento *',
      isLoading: _voucherTypesLoading,
      onChanged: (item) {
        _onVoucherTypeChanged(item!.object);
        _loadMovements();
      },
    );
  }

  Widget _fromDateChip(ColorScheme cs) {
    return _DateFilterChip(
      label: 'Desde',
      value: _fmtDate(_fromDate),
      icon: Icons.calendar_today_outlined,
      onTap: () => _pickDate(isFrom: true),
      onClear: _fromDate != null
          ? () {
              setState(() => _fromDate = null);
              _loadMovements();
            }
          : null,
      cs: cs,
    );
  }

  Widget _toDateChip(ColorScheme cs) {
    return _DateFilterChip(
      label: 'Hasta',
      value: _fmtDate(_toDate),
      icon: Icons.calendar_month_outlined,
      onTap: () => _pickDate(isFrom: false),
      onClear: _toDate != null
          ? () {
              setState(() => _toDate = null);
              _loadMovements();
            }
          : null,
      cs: cs,
    );
  }

  Widget _employeeDropdown() {
    return CofiDropdownInput(
      isLoading: _employeesLoading,
      items: _employees,
      label: 'Empleado',
      prefixIcon: Icons.person_outline,
      showClearButton: true,
      onChanged: (v) {
        setState(() => _selectedEmployeeId = v);
        _loadMovements();
      },
    );
  }

  Widget _addButton() {
    return CofiActionButton(
      icon: Icons.add,
      text: 'Agregar',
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
                  final tween = Tween(
                    begin: begin,
                    end: end,
                  ).chain(CurveTween(curve: Curves.easeInOut));
                  return SlideTransition(
                    position: animation.drive(tween),
                    child: child,
                  );
                },
            transitionDuration: const Duration(milliseconds: 350),
          ),
        );
        if (result == true) {
          _loadMovements();
        }
      },
    );
  }
}

// ── Widget auxiliar para chips de filtro de fecha ────────────────────────────
class _DateFilterChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final ColorScheme cs;

  const _DateFilterChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    required this.cs,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value.isNotEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          border: Border.all(
            color: hasValue
                ? cs.primary.withValues(alpha: 0.6)
                : cs.outline.withValues(alpha: 0.5),
            width: hasValue ? 1.4 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: hasValue ? cs.primary.withValues(alpha: 0.07) : cs.surface,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: hasValue ? cs.primary : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              hasValue ? value : label,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: hasValue ? cs.primary : cs.onSurfaceVariant,
                fontWeight: hasValue ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (onClear != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onClear,
                child: Icon(Icons.close, size: 14, color: cs.primary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
