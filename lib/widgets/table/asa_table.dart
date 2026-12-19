import 'dart:math' as math;

import 'package:flutter/material.dart';

// ============================================================
// Definición de columnas y acciones
// ============================================================

class AsaTableColumn<T> {
  /// Identificador único de la columna (útil para keys / referencias).
  final String key;

  /// Texto del encabezado.
  final String label;

  /// Cómo obtener el valor de texto por defecto de la celda.
  final String Function(T item) valueGetter;

  /// Si se quiere un widget custom en la celda (badge, switch, avatar, etc)
  /// en vez del texto plano de [valueGetter].
  final Widget Function(BuildContext context, T item)? cellBuilder;

  /// Si la columna es ordenable, se debe indicar cómo extraer el valor
  /// comparable (num, String, DateTime, etc). Si es null, no es ordenable.
  final Comparable Function(T item)? sortValue;

  final TextAlign align;
  final bool numeric;

  /// Si esta columna se muestra en modo tarjeta (teléfono). Útil para
  /// ocultar columnas secundarias en pantallas chicas.
  final bool showOnMobile;

  /// Ancho fijo de la columna en modo escritorio. Si es null, la columna
  /// es flexible y se reparte el espacio disponible con las demás.
  final double? width;

  /// Estilo fijo para toda la columna (color, negrita, itálica, etc).
  final TextStyle? textStyle;

  /// Estilo calculado según el VALOR de cada fila. Se combina (merge) por
  /// encima de [textStyle], así que solo necesitas indicar lo que cambia.
  /// Ej: (item) => item.stock <= 0
  ///     ? const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)
  ///     : null
  final TextStyle? Function(T item)? textStyleBuilder;

  /// Color tipo "badge" para la celda, según el valor de la fila. Si se
  /// define, el texto se envuelve en un chip con ese color.
  final Color? Function(T item)? backgroundColorGetter;

  const AsaTableColumn({
    required this.key,
    required this.label,
    required this.valueGetter,
    this.cellBuilder,
    this.sortValue,
    this.align = TextAlign.left,
    this.numeric = false,
    this.showOnMobile = true,
    this.width,
    this.textStyle,
    this.textStyleBuilder,
    this.backgroundColorGetter,
  });
}

/// Define una acción disponible por fila (editar, eliminar, ver, etc).
class AsaTableAction<T> {
  final String label;
  final IconData icon;
  final void Function(T item) onPressed;

  /// Color opcional. Si no se define, se usa `colorScheme.onSurfaceVariant`
  /// del theme activo (nunca un color fijo por defecto).
  final Color? color;

  /// Permite ocultar/deshabilitar la acción condicionalmente por fila.
  final bool Function(T item)? enabled;

  const AsaTableAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color,
    this.enabled,
  });
}

// ============================================================
// AsaTable — tabla SIN paginación
// ============================================================

class AsaTable<T> extends StatefulWidget {
  final List<T> data;

  /// Cómo obtener el 'id' de cada registro (para las keys de fila).
  final dynamic Function(T item) idGetter;

  final List<AsaTableColumn<T>> columns;
  final List<AsaTableAction<T>> actions;

  /// Ancho debajo del cual se cambia a modo tarjeta (teléfono).
  /// Por encima de este valor (tablets, desktop) siempre se muestra
  /// como tabla.
  final double cardBreakpoint;

  /// Contenido propio de cada tarjeta en modo tarjeta. Recibe las acciones
  /// de la fila ya armadas. Si es null se listan las columnas.
  final Widget Function(BuildContext context, T item, Widget actions)?
  cardBuilder;

  /// Si las tarjetas tienen su propio scroll (limitado por [maxHeight]). Con
  /// `false` ocupan todo su alto, para pantallas que ya hacen scroll.
  final bool cardsScroll;

  final String actionsLabel;

  /// Si hay más acciones que este número, se agrupan en un menú (⋮).
  final int inlineActionsThreshold;

  final Widget? emptyWidget;

  /// Alterna el color de fondo de las filas para mejorar la lectura.
  final bool striped;

  /// Altura máxima de la tabla (incluye tanto el modo tabla como el modo
  /// tarjetas). Al superarla, aparece scroll VERTICAL interno, propio de
  /// la tabla — independiente del scroll de la pantalla que la contiene.
  /// Si es null, se usa el 60% del alto de pantalla disponible.
  final double? maxHeight;

  // Sorting controlado (opcional). Si no se pasa onSort, AsaTable
  // maneja el ordenamiento internamente sobre los datos recibidos.
  final int? sortColumnIndex;
  final bool sortAscending;
  final void Function(int columnIndex, bool ascending)? onSort;

  const AsaTable({
    super.key,
    required this.data,
    required this.idGetter,
    required this.columns,
    this.actions = const [],
    this.cardBreakpoint = 600,
    this.cardBuilder,
    this.cardsScroll = true,
    this.actionsLabel = 'Acciones',
    this.inlineActionsThreshold = 2,
    this.emptyWidget,
    this.striped = true,
    this.maxHeight,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
  });

  @override
  State<AsaTable<T>> createState() => _AsaTableState<T>();
}

class _AsaTableState<T> extends State<AsaTable<T>> {
  late List<T> _localData;
  int? _localSortColumn;
  bool _localSortAsc = true;

  /// Fila actualmente bajo el mouse (modo escritorio), para el highlight
  /// de hover. Todas las celdas de esa fila comparten este índice.
  int? _hoveredRow;

  // Controllers explícitos: sin esto, Scrollbar intenta usar el
  // PrimaryScrollController y falla cuando hay scrolls anidados
  // (vertical + horizontal) o en ciertos contextos mobile.
  final ScrollController _desktopVerticalController = ScrollController();
  final ScrollController _mobileListController = ScrollController();

  bool get _controlled => widget.onSort != null;

  @override
  void initState() {
    super.initState();
    _localData = List.of(widget.data);
  }

  @override
  void dispose() {
    _desktopVerticalController.dispose();
    _mobileListController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AsaTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_controlled && oldWidget.data != widget.data) {
      _localData = List.of(widget.data);
      if (_localSortColumn != null) {
        _applyLocalSort(_localSortColumn!, _localSortAsc);
      }
    }
  }

  void _applyLocalSort(int columnIndex, bool ascending) {
    final column = widget.columns[columnIndex];
    if (column.sortValue == null) return;
    _localData.sort((a, b) {
      final cmp = Comparable.compare(
        column.sortValue!(a),
        column.sortValue!(b),
      );
      return ascending ? cmp : -cmp;
    });
  }

  void _handleSort(int columnIndex) {
    if (_controlled) {
      final ascending = widget.sortColumnIndex == columnIndex
          ? !widget.sortAscending
          : true;
      widget.onSort!(columnIndex, ascending);
      return;
    }
    setState(() {
      final ascending = _localSortColumn == columnIndex ? !_localSortAsc : true;
      _localSortColumn = columnIndex;
      _localSortAsc = ascending;
      _applyLocalSort(columnIndex, ascending);
    });
  }

  int? get _effectiveSortColumn =>
      _controlled ? widget.sortColumnIndex : _localSortColumn;
  bool get _effectiveSortAsc =>
      _controlled ? widget.sortAscending : _localSortAsc;
  List<T> get _effectiveData => _controlled ? widget.data : _localData;

  @override
  Widget build(BuildContext context) {
    final data = _effectiveData;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (data.isEmpty) {
      return widget.emptyWidget ??
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Center(
              child: Text(
                'Sin registros',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
    }

    final effectiveMaxHeight =
        widget.maxHeight ?? MediaQuery.sizeOf(context).height * 0.6;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCardMode = constraints.maxWidth < widget.cardBreakpoint;
        return isCardMode
            ? _buildMobileList(context, data, effectiveMaxHeight)
            : _buildDesktopTable(
                context,
                data,
                constraints.maxWidth,
                effectiveMaxHeight,
              );
      },
    );
  }

  // ============================================================
  // Helpers de estilo / alineado (compartidos entre desktop y mobile)
  // ============================================================

  Alignment _alignmentFromTextAlign(TextAlign align) {
    switch (align) {
      case TextAlign.right:
      case TextAlign.end:
        return Alignment.centerRight;
      case TextAlign.center:
        return Alignment.center;
      default:
        return Alignment.centerLeft;
    }
  }

  TextStyle? _resolveCellStyle(
    BuildContext context,
    AsaTableColumn<T> col,
    T item, {
    TextStyle? base,
  }) {
    var style = base ?? DefaultTextStyle.of(context).style;
    if (col.textStyle != null) style = style.merge(col.textStyle);
    final dynamicStyle = col.textStyleBuilder?.call(item);
    if (dynamicStyle != null) style = style.merge(dynamicStyle);
    return style;
  }

  Widget _buildCellValue(
    BuildContext context,
    AsaTableColumn<T> col,
    T item, {
    TextStyle? baseStyle,
  }) {
    if (col.cellBuilder != null) return col.cellBuilder!(context, item);

    Widget text = Text(
      col.valueGetter(item),
      style: _resolveCellStyle(context, col, item, base: baseStyle),
    );

    final bgColor = col.backgroundColorGetter?.call(item);
    if (bgColor != null) {
      text = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: bgColor.withValues(alpha: 0.15),
          border: Border.all(color: bgColor.withValues(alpha: 0.4)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: text,
      );
    }
    return text;
  }

  // ============================================================
  // Tablet / Desktop — Table propio (NO DataTable)
  //
  // DataTable de Flutter le pasa a sus celdas anchos poco confiables
  // (a veces infinitos), por lo que el alineado / estilos por celda no
  // se pueden controlar bien. Table sí nos deja fijar el ancho real de
  // cada columna, así que el Align funciona sin trucos.
  // ============================================================

  Widget _buildDesktopTable(
    BuildContext context,
    List<T> data,
    double availableWidth,
    double maxHeight,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final columnWidths = <int, TableColumnWidth>{
      for (var i = 0; i < widget.columns.length; i++)
        i: widget.columns[i].width != null
            ? FixedColumnWidth(widget.columns[i].width!)
            : const FlexColumnWidth(1),
    };
    if (widget.actions.isNotEmpty) {
      columnWidths[widget.columns.length] = const IntrinsicColumnWidth();
    }

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Scrollbar(
        controller: _desktopVerticalController,
        child: SingleChildScrollView(
          controller: _desktopVerticalController,
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: availableWidth),
              child: Table(
                columnWidths: columnWidths,
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                border: TableBorder(
                  horizontalInside: BorderSide(
                    color: colorScheme.outlineVariant,
                  ),
                ),
                children: [
                  _buildHeaderRow(context),
                  for (var r = 0; r < data.length; r++)
                    _buildDataRow(context, data[r], r),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  TableRow _buildHeaderRow(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return TableRow(
      decoration: BoxDecoration(color: colorScheme.surfaceContainerHigh),
      children: [
        for (var i = 0; i < widget.columns.length; i++)
          _buildHeaderCell(context, widget.columns[i], i),
        if (widget.actions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Center(
              child: Text(
                widget.actionsLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // El título de la columna SIEMPRE va centrado — lo único que puede
  // variar por columna es el alineado del VALOR (col.align).
  Widget _buildHeaderCell(
    BuildContext context,
    AsaTableColumn<T> col,
    int index,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final sortable = col.sortValue != null;
    final isSorted = _effectiveSortColumn == index;

    return InkWell(
      onTap: sortable ? () => _handleSort(index) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                col.label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (sortable) ...[
              const SizedBox(width: 4),
              Icon(
                isSorted
                    ? (_effectiveSortAsc
                          ? Icons.arrow_upward
                          : Icons.arrow_downward)
                    : Icons.unfold_more,
                size: 14,
                color: isSorted
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ],
          ],
        ),
      ),
    );
  }

  TableRow _buildDataRow(BuildContext context, T item, int r) {
    final colorScheme = Theme.of(context).colorScheme;
    final isHovered = _hoveredRow == r;
    final isStriped = widget.striped && r.isOdd;

    Color? rowColor;
    if (isHovered) {
      rowColor = colorScheme.surfaceContainerHighest;
    } else if (isStriped) {
      rowColor = colorScheme.surfaceContainerLowest;
    }

    return TableRow(
      key: ValueKey(widget.idGetter(item)),
      decoration: rowColor != null ? BoxDecoration(color: rowColor) : null,
      children: [
        for (final col in widget.columns) _buildDataCell(context, col, item, r),
        if (widget.actions.isNotEmpty)
          _wrapWithHover(
            r,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _buildActions(context, item),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDataCell(
    BuildContext context,
    AsaTableColumn<T> col,
    T item,
    int r,
  ) {
    return _wrapWithHover(
      r,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Align(
          alignment: _alignmentFromTextAlign(col.align),
          child: _buildCellValue(context, col, item),
        ),
      ),
    );
  }

  Widget _wrapWithHover(int r, Widget child) {
    return MouseRegion(
      onEnter: (_) {
        if (_hoveredRow != r) setState(() => _hoveredRow = r);
      },
      onExit: (_) {
        if (_hoveredRow == r) setState(() => _hoveredRow = null);
      },
      child: child,
    );
  }

  // ----- Teléfono: tarjetas -----
  Widget _buildMobileList(
    BuildContext context,
    List<T> data,
    double maxHeight,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final visibleColumns = widget.columns.where((c) => c.showOnMobile).toList();

    Widget buildCard(T item) => Card(
      key: ValueKey(widget.idGetter(item)),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child:
            widget.cardBuilder?.call(
              context,
              item,
              _buildActions(context, item),
            ) ??
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final col in visibleColumns)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 120,
                          child: Text(
                            col.label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Align(
                            alignment: _alignmentFromTextAlign(col.align),
                            child: _buildCellValue(
                              context,
                              col,
                              item,
                              baseStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (widget.actions.isNotEmpty) ...[
                  Divider(height: 20, color: colorScheme.outlineVariant),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _buildActions(context, item),
                  ),
                ],
              ],
            ),
      ),
    );

    if (!widget.cardsScroll) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [for (final item in data) buildCard(item)],
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Scrollbar(
        controller: _mobileListController,
        child: ListView.separated(
          controller: _mobileListController,
          itemCount: data.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) => buildCard(data[index]),
        ),
      ),
    );
  }

  // ----- Acciones: n acciones, inline o agrupadas en menú -----
  Widget _buildActions(BuildContext context, T item) {
    final colorScheme = Theme.of(context).colorScheme;
    final visibleActions = widget.actions
        .where((a) => a.enabled?.call(item) ?? true)
        .toList();
    if (visibleActions.isEmpty) return const SizedBox.shrink();

    if (visibleActions.length <= widget.inlineActionsThreshold) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final action in visibleActions)
            IconButton(
              tooltip: action.label,
              visualDensity: VisualDensity.compact,
              icon: Icon(action.icon, size: 20),
              color: action.color ?? colorScheme.onSurfaceVariant,
              onPressed: () => action.onPressed(item),
            ),
        ],
      );
    }

    return PopupMenuButton<AsaTableAction<T>>(
      icon: Icon(Icons.more_vert, color: colorScheme.onSurfaceVariant),
      tooltip: widget.actionsLabel,
      onSelected: (action) => action.onPressed(item),
      itemBuilder: (context) => [
        for (final action in visibleActions)
          PopupMenuItem(
            value: action,
            child: Row(
              children: [
                Icon(
                  action.icon,
                  size: 18,
                  color: action.color ?? colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(action.label),
              ],
            ),
          ),
      ],
    );
  }
}

// ============================================================
// AsaPaginatedTable — misma tabla, CON paginación
// ============================================================

class AsaPaginatedTable<T> extends StatefulWidget {
  final List<T> data;
  final dynamic Function(T item) idGetter;
  final List<AsaTableColumn<T>> columns;
  final List<AsaTableAction<T>> actions;
  final double cardBreakpoint;

  /// Contenido propio de cada tarjeta en modo tarjeta. Recibe las acciones
  /// de la fila ya armadas. Si es null se listan las columnas.
  final Widget Function(BuildContext context, T item, Widget actions)?
  cardBuilder;

  /// Si las tarjetas tienen su propio scroll (limitado por [maxHeight]). Con
  /// `false` ocupan todo su alto, para pantallas que ya hacen scroll.
  final bool cardsScroll;

  final String actionsLabel;
  final int inlineActionsThreshold;
  final Widget? emptyWidget;
  final bool striped;

  /// Altura máxima SOLO del área de la tabla (tabla o tarjetas, con scroll
  /// interno). El pie de paginación queda siempre visible, fuera de esta
  /// altura. Si es null, se usa el 60% del alto de pantalla disponible.
  final double? maxHeight;

  final List<int> rowsPerPageOptions;
  final int initialRowsPerPage;
  final int? currentPage;
  final int? pageSize;
  final int? totalRecords;
  final int? totalPages;
  final bool? hasPreviousPage;
  final bool? hasNextPage;
  final ValueChanged<int>? onPageChanged;
  final ValueChanged<int>? onPageSizeChanged;
  final int? sortColumnIndex;
  final bool sortAscending;
  final void Function(int columnIndex, bool ascending)? onSort;

  const AsaPaginatedTable({
    super.key,
    required this.data,
    required this.idGetter,
    required this.columns,
    this.actions = const [],
    this.cardBreakpoint = 600,
    this.cardBuilder,
    this.cardsScroll = true,
    this.actionsLabel = 'Acciones',
    this.inlineActionsThreshold = 2,
    this.emptyWidget,
    this.striped = true,
    this.maxHeight,
    this.rowsPerPageOptions = const [10, 25, 50],
    this.initialRowsPerPage = 10,
    this.currentPage,
    this.pageSize,
    this.totalRecords,
    this.totalPages,
    this.hasPreviousPage,
    this.hasNextPage,
    this.onPageChanged,
    this.onPageSizeChanged,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
  });

  @override
  State<AsaPaginatedTable<T>> createState() => _AsaPaginatedTableState<T>();
}

class _AsaPaginatedTableState<T> extends State<AsaPaginatedTable<T>> {
  late int _rowsPerPage;
  int _page = 0;
  late List<T> _sorted;
  int? _sortColumn;
  bool _sortAsc = true;

  bool get _isServerPaginated => widget.onPageChanged != null;

  @override
  void initState() {
    super.initState();
    _rowsPerPage = widget.initialRowsPerPage;
    _sorted = List.of(widget.data);
  }

  @override
  void didUpdateWidget(covariant AsaPaginatedTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isServerPaginated && oldWidget.data != widget.data) {
      _sorted = List.of(widget.data);
      if (_sortColumn != null) _applySort(_sortColumn!, _sortAsc);
      if (_page > _maxPage) _page = _maxPage;
    }
  }

  void _applySort(int columnIndex, bool ascending) {
    final column = widget.columns[columnIndex];
    if (column.sortValue == null) return;
    _sorted.sort((a, b) {
      final cmp = Comparable.compare(
        column.sortValue!(a),
        column.sortValue!(b),
      );
      return ascending ? cmp : -cmp;
    });
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() {
      _sortColumn = columnIndex;
      _sortAsc = ascending;
      _applySort(columnIndex, ascending);
    });
  }

  int get _maxPage =>
      _sorted.isEmpty ? 0 : (_sorted.length - 1) ~/ _rowsPerPage;

  List<T> get _pageData {
    if (_sorted.isEmpty) return [];
    final start = _page * _rowsPerPage;
    if (start >= _sorted.length) return [];
    final end = (start + _rowsPerPage).clamp(0, _sorted.length);
    return _sorted.sublist(start, end);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final serverPaginated = _isServerPaginated;
    final page = serverPaginated ? widget.currentPage ?? 1 : _page + 1;
    final rowsPerPage = serverPaginated
        ? widget.pageSize ?? _rowsPerPage
        : _rowsPerPage;
    final total = serverPaginated ? widget.totalRecords ?? 0 : _sorted.length;
    final totalPages = serverPaginated ? widget.totalPages ?? 0 : _maxPage + 1;
    final start = total == 0 ? 0 : (page - 1) * rowsPerPage + 1;
    final end = (page * rowsPerPage).clamp(0, total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AsaTable<T>(
          data: serverPaginated ? widget.data : _pageData,
          idGetter: widget.idGetter,
          columns: widget.columns,
          actions: widget.actions,
          cardBreakpoint: widget.cardBreakpoint,
          cardBuilder: widget.cardBuilder,
          cardsScroll: widget.cardsScroll,
          actionsLabel: widget.actionsLabel,
          inlineActionsThreshold: widget.inlineActionsThreshold,
          emptyWidget: widget.emptyWidget,
          striped: widget.striped,
          maxHeight: widget.maxHeight,
          sortColumnIndex: widget.onSort != null
              ? widget.sortColumnIndex
              : _sortColumn,
          sortAscending: widget.onSort != null
              ? widget.sortAscending
              : _sortAsc,
          onSort: widget.onSort ?? _onSort,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            // En teléfono se oculta; en tablet se muestra aunque haya tarjetas
            final showPageSize =
                constraints.maxWidth >= math.min(widget.cardBreakpoint, 600);
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                if (showPageSize)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Filas por página:',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<int>(
                        value: rowsPerPage,
                        underline: Container(
                          height: 1,
                          color: colorScheme.outlineVariant,
                        ),
                        items: [
                          for (final n in widget.rowsPerPageOptions)
                            DropdownMenuItem(value: n, child: Text('$n')),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          if (serverPaginated) {
                            widget.onPageSizeChanged?.call(value);
                          } else {
                            setState(() {
                              _rowsPerPage = value;
                              _page = 0;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        serverPaginated
                            ? 'Página $page de $totalPages · $total registros'
                            : total == 0
                            ? '0 de 0'
                            : '$start–$end de $total',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      color: colorScheme.onSurfaceVariant,
                      onPressed: serverPaginated
                          ? widget.hasPreviousPage == true
                                ? () => widget.onPageChanged!(page - 1)
                                : null
                          : _page > 0
                          ? () => setState(() => _page--)
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      color: colorScheme.onSurfaceVariant,
                      onPressed: serverPaginated
                          ? widget.hasNextPage == true
                                ? () => widget.onPageChanged!(page + 1)
                                : null
                          : _page < _maxPage
                          ? () => setState(() => _page++)
                          : null,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
