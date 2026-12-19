import 'package:cofigril_app/models/business/transaction.dart';
import 'package:cofigril_app/models/business/transaction_model.dart';
// import 'package:cofigril_app/utils/transaction_type_extension.dart';
import 'package:flutter/material.dart';

/// Filtros aplicados al historial de movimientos de una cuenta.
class AccountFilters {
  final DateTimeRange? dateRange;
  final TransactionEnum? transactionType;
  final String searchText;

  const AccountFilters({
    this.dateRange,
    this.transactionType,
    this.searchText = '',
  });

  AccountFilters copyWith({
    DateTimeRange? dateRange,
    bool clearDateRange = false,
    TransactionEnum? transactionType,
    bool clearType = false,
    String? searchText,
  }) {
    return AccountFilters(
      dateRange: clearDateRange ? null : (dateRange ?? this.dateRange),
      transactionType: clearType
          ? null
          : (transactionType ?? this.transactionType),
      searchText: searchText ?? this.searchText,
    );
  }

  bool get isEmpty =>
      dateRange == null && transactionType == null && searchText.isEmpty;

  bool matches(TransactionModel t) {
    if (dateRange != null) {
      final d = DateTime(
        t.transactionDate.year,
        t.transactionDate.month,
        t.transactionDate.day,
      );
      final start = DateTime(
        dateRange!.start.year,
        dateRange!.start.month,
        dateRange!.start.day,
      );
      final end = DateTime(
        dateRange!.end.year,
        dateRange!.end.month,
        dateRange!.end.day,
      );
      if (d.isBefore(start) || d.isAfter(end)) return false;
    }
    if (transactionType != null && t.transactionType != transactionType) {
      return false;
    }
    if (searchText.isNotEmpty) {
      final query = searchText.toLowerCase();
      final matchesDescription = (t.description ?? '').toLowerCase().contains(
        query,
      );
      if (!matchesDescription) return false;
    }
    return true;
  }
}

/// Barra de filtros reutilizable para pantallas de cuenta (cliente o
/// proveedor). El layout usa [Wrap] para no desbordar en pantallas
/// angostas y deja espacio para agregar más filtros a futuro
/// (por documento, por rango de monto, etc.) sin reestructurar el widget.
class AccountFiltersBar extends StatefulWidget {
  final AccountFilters initialFilters;
  final ValueChanged<AccountFilters> onChanged;

  /// Muestra el filtro por tipo de movimiento. Solo aplica a la vista de
  /// transacciones; en documentos no existe ese campo, así que se oculta.
  final bool showTypeFilter;

  const AccountFiltersBar({
    super.key,
    this.initialFilters = const AccountFilters(),
    required this.onChanged,
    this.showTypeFilter = true,
  });

  @override
  State<AccountFiltersBar> createState() => _AccountFiltersBarState();
}

class _AccountFiltersBarState extends State<AccountFiltersBar> {
  late AccountFilters _filters;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filters = widget.initialFilters;
    _searchController.text = _filters.searchText;
  }

  @override
  void didUpdateWidget(covariant AccountFiltersBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si el tipo de movimiento queda oculto (p. ej. al cambiar a la vista
    // de documentos) y había un filtro de tipo activo, lo limpiamos.
    if (!widget.showTypeFilter && _filters.transactionType != null) {
      _filters = _filters.copyWith(clearType: true);
      widget.onChanged(_filters);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _emit(AccountFilters next) {
    setState(() => _filters = next);
    widget.onChanged(next);
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _filters.dateRange,
    );
    if (picked != null) {
      _emit(_filters.copyWith(dateRange: picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // En teléfono cada filtro ocupa todo el ancho
          final fullWidth = constraints.maxWidth < 440
              ? constraints.maxWidth
              : null;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: fullWidth ?? 240,
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search, size: 20),
                    hintText: 'Buscar en la descripción...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (value) {
                    _emit(_filters.copyWith(searchText: value));
                  },
                ),
              ),
              // if (widget.showTypeFilter)
              //   SizedBox(
              //     width: 220,
              //     child: DropdownButtonFormField<TransactionEnum?>(
              //       initialValue: _filters.transactionType,
              //       isExpanded: true,
              //       decoration: InputDecoration(
              //         isDense: true,
              //         labelText: 'Tipo de movimiento',
              //         border: OutlineInputBorder(
              //           borderRadius: BorderRadius.circular(10),
              //         ),
              //       ),
              //       items: [
              //         const DropdownMenuItem<TransactionEnum?>(
              //           value: null,
              //           child: Text('Todos'),
              //         ),
              //         ...TransactionEnum.values.map(
              //           (type) => DropdownMenuItem<TransactionEnum?>(
              //             value: type,
              //             child: Text(type.label),
              //           ),
              //         ),
              //       ],
              //       onChanged: (value) {
              //         if (value == null) {
              //           _emit(_filters.copyWith(clearType: true));
              //         } else {
              //           _emit(_filters.copyWith(transactionType: value));
              //         }
              //       },
              //     ),
              //   ),
              SizedBox(
                width: fullWidth,
                child: OutlinedButton.icon(
                  onPressed: _pickDateRange,
                  icon: const Icon(Icons.date_range, size: 18),
                  label: Text(
                    _filters.dateRange == null
                        ? 'Rango de fechas'
                        : '${_formatShort(_filters.dateRange!.start)} - ${_formatShort(_filters.dateRange!.end)}',
                  ),
                ),
              ),
              if (!_filters.isEmpty)
                TextButton.icon(
                  onPressed: () {
                    _searchController.clear();
                    _emit(const AccountFilters());
                  },
                  icon: const Icon(Icons.close, size: 18),
                  label: const Text('Limpiar filtros'),
                ),
              // Espacio reservado para futuros filtros (monto, documento, etc.)
            ],
          );
        },
      ),
    );
  }

  String _formatShort(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }
}
