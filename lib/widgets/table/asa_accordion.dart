import 'package:flutter/material.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';

// ============================================================
// AsaAccordion — acordeón genérico y recursivo
// ============================================================
//
// Uso mínimo:
//
//   AsaAccordion<CategoryModel>(
//     data: _categories,
//     idGetter: (c) => c.id,
//     childrenGetter: (c) => c.children,
//     columns: [ AsaTableColumn(...), ... ],
//     actions: [ AsaTableAction(...), ... ],
//   )
//
// Características:
//   • Completamente recursivo — cualquier nodo puede tener hijos.
//   • Indentación visual proporcional al nivel.
//   • Filtrado por texto con auto-expansión de nodos con coincidencias.
//   • Acciones inline (≤ threshold) o menú ⋮.
//   • Solo colores del Theme — sin valores fijos.
//   • Modo tarjeta para pantallas < cardBreakpoint.

class AsaAccordion<T> extends StatefulWidget {
  /// Lista raíz de elementos.
  final List<T> data;

  /// Identificador único del elemento (para ValueKey).
  final dynamic Function(T item) idGetter;

  /// Cómo obtener los hijos de un elemento (lista vacía = hoja).
  final List<T> Function(T item) childrenGetter;

  /// Columnas (misma clase que AsaTable).
  final List<AsaTableColumn<T>> columns;

  /// Acciones disponibles en cada fila.
  final List<AsaTableAction<T>> actions;

  /// Si hay más acciones que este umbral, se agrupan en menú ⋮.
  final int inlineActionsThreshold;

  /// Ancho debajo del cual se usa modo tarjeta (móvil).
  final double cardBreakpoint;

  /// Texto de búsqueda externo. Si no es vacío, auto-expande nodos con
  /// coincidencias y opaca los que no coinciden.
  final String searchQuery;

  /// Label de la columna de acciones (tooltip del menú ⋮).
  final String actionsLabel;

  /// Máxima altura antes de aparecer scroll interno.
  final double? maxHeight;

  /// Widget vacío cuando data está vacía.
  final Widget? emptyWidget;

  const AsaAccordion({
    super.key,
    required this.data,
    required this.idGetter,
    required this.childrenGetter,
    required this.columns,
    this.actions = const [],
    this.inlineActionsThreshold = 2,
    this.cardBreakpoint = 600,
    this.searchQuery = '',
    this.actionsLabel = 'Acciones',
    this.maxHeight,
    this.emptyWidget,
  });

  @override
  State<AsaAccordion<T>> createState() => _AsaAccordionState<T>();
}

class _AsaAccordionState<T> extends State<AsaAccordion<T>> {
  // Conjunto de ids expandidos (todos colapsados por defecto).
  final Set<dynamic> _expandedIds = {};

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ── Helpers de filtrado / búsqueda ─────────────────────────────────────

  bool _matchesSearch(T item) {
    if (widget.searchQuery.isEmpty) return true;
    final q = widget.searchQuery.toLowerCase();
    for (final col in widget.columns) {
      if (col.valueGetter(item).toLowerCase().contains(q)) return true;
    }
    return false;
  }

  /// Retorna true si este item O algún descendiente coincide con la búsqueda.
  bool _subtreeMatches(T item) {
    if (_matchesSearch(item)) return true;
    for (final child in widget.childrenGetter(item)) {
      if (_subtreeMatches(child)) return true;
    }
    return false;
  }

  // ── Construcción ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final visibleData = widget.data
        .where((item) => _subtreeMatches(item))
        .toList();

    if (visibleData.isEmpty) {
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
        widget.maxHeight ?? MediaQuery.sizeOf(context).height * 0.65;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < widget.cardBreakpoint;
        return Container(
          constraints: BoxConstraints(maxHeight: effectiveMaxHeight),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Scrollbar(
            controller: _scrollController,
            child: ListView(
              controller: _scrollController,
              padding: EdgeInsets.zero,
              children: [
                if (!isMobile) _buildHeader(context),
                ...visibleData.asMap().entries.map((entry) {
                  return _AccordionNode<T>(
                    key: ValueKey(widget.idGetter(entry.value)),
                    item: entry.value,
                    depth: 0,
                    isLast: entry.key == visibleData.length - 1,
                    idGetter: widget.idGetter,
                    childrenGetter: widget.childrenGetter,
                    columns: widget.columns,
                    actions: widget.actions,
                    inlineActionsThreshold: widget.inlineActionsThreshold,
                    actionsLabel: widget.actionsLabel,
                    searchQuery: widget.searchQuery,
                    expandedIds: _expandedIds,
                    onToggle: (id) => setState(() {
                      if (_expandedIds.contains(id)) {
                        _expandedIds.remove(id);
                      } else {
                        _expandedIds.add(id);
                      }
                    }),
                    isMobile: isMobile,
                    subtreeMatches: _subtreeMatches,
                    matchesSearch: _matchesSearch,
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Encabezado (solo desktop) ─────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        border: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          // Espacio para el ícono de expand/collapse
          const SizedBox(width: 48),
          ...widget.columns.map(
            (col) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Text(
                  col.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          if (widget.actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Text(
                widget.actionsLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================
// _AccordionNode — un nodo del árbol (fila + hijos recursivos)
// ============================================================

class _AccordionNode<T> extends StatelessWidget {
  final T item;
  final int depth;
  final bool isLast;
  final dynamic Function(T) idGetter;
  final List<T> Function(T) childrenGetter;
  final List<AsaTableColumn<T>> columns;
  final List<AsaTableAction<T>> actions;
  final int inlineActionsThreshold;
  final String actionsLabel;
  final String searchQuery;
  final Set<dynamic> expandedIds;
  final void Function(dynamic id) onToggle;
  final bool isMobile;
  final bool Function(T) subtreeMatches;
  final bool Function(T) matchesSearch;

  const _AccordionNode({
    super.key,
    required this.item,
    required this.depth,
    required this.isLast,
    required this.idGetter,
    required this.childrenGetter,
    required this.columns,
    required this.actions,
    required this.inlineActionsThreshold,
    required this.actionsLabel,
    required this.searchQuery,
    required this.expandedIds,
    required this.onToggle,
    required this.isMobile,
    required this.subtreeMatches,
    required this.matchesSearch,
  });

  @override
  Widget build(BuildContext context) {
    final id = idGetter(item);
    final children = childrenGetter(item)
        .where((c) => subtreeMatches(c))
        .toList();
    final hasChildren = children.isNotEmpty;
    final isExpanded = expandedIds.contains(id);

    // Auto-expandir si hay búsqueda activa y el nodo tiene coincidencias en hijos
    final shouldAutoExpand = searchQuery.isNotEmpty && hasChildren;
    final effectiveExpanded = shouldAutoExpand || isExpanded;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        isMobile
            ? _buildMobileRow(context, id, hasChildren, effectiveExpanded)
            : _buildDesktopRow(context, id, hasChildren, effectiveExpanded),
        // Hijos expandidos
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: effectiveExpanded && hasChildren
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: children.asMap().entries.map((entry) {
                    return _AccordionNode<T>(
                      key: ValueKey(idGetter(entry.value)),
                      item: entry.value,
                      depth: depth + 1,
                      isLast: entry.key == children.length - 1,
                      idGetter: idGetter,
                      childrenGetter: childrenGetter,
                      columns: columns,
                      actions: actions,
                      inlineActionsThreshold: inlineActionsThreshold,
                      actionsLabel: actionsLabel,
                      searchQuery: searchQuery,
                      expandedIds: expandedIds,
                      onToggle: onToggle,
                      isMobile: isMobile,
                      subtreeMatches: subtreeMatches,
                      matchesSearch: matchesSearch,
                    );
                  }).toList(),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  // ── Fila desktop ────────────────────────────────────────────────────────

  Widget _buildDesktopRow(
    BuildContext context,
    dynamic id,
    bool hasChildren,
    bool isExpanded,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isMatch = matchesSearch(item);
    final isRoot = depth == 0;

    // Color de fondo según profundidad
    Color rowBg;
    if (isRoot) {
      rowBg = colorScheme.surfaceContainerLow;
    } else if (depth == 1) {
      rowBg = colorScheme.surface;
    } else {
      rowBg = colorScheme.surfaceContainerLowest;
    }

    // Opacidad reducida si no coincide con búsqueda (pero algún hijo sí)
    final opacity = (searchQuery.isNotEmpty && !isMatch) ? 0.5 : 1.0;

    return _HoverRow(
      child: Container(
        decoration: BoxDecoration(
          color: rowBg,
          border: Border(
            bottom: BorderSide(color: colorScheme.outlineVariant),
            left: depth > 0
                ? BorderSide(
                    color: colorScheme.primary.withValues(alpha: 0.3),
                    width: 2,
                  )
                : BorderSide.none,
          ),
        ),
        child: Opacity(
          opacity: opacity,
          child: Row(
            children: [
              // Ícono expand / collapse con indentación
              SizedBox(
                width: (48 + depth * 16).toDouble(),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: hasChildren
                      ? IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: AnimatedRotation(
                            turns: isExpanded ? 0.25 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          onPressed: () => onToggle(id),
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(
                            Icons.remove,
                            size: 14,
                            color: colorScheme.outlineVariant,
                          ),
                        ),
                ),
              ),
              // Celdas de columnas
              ...columns.map(
                (col) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: _buildCellValue(context, col, theme),
                  ),
                ),
              ),
              // Acciones
              if (actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: _buildActions(context),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Fila móvil (tarjeta) ─────────────────────────────────────────────────

  Widget _buildMobileRow(
    BuildContext context,
    dynamic id,
    bool hasChildren,
    bool isExpanded,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isMatch = matchesSearch(item);
    final opacity = (searchQuery.isNotEmpty && !isMatch) ? 0.5 : 1.0;

    return Opacity(
      opacity: opacity,
      child: Card(
        margin: EdgeInsets.only(
          left: (depth * 12.0),
          right: 0,
          top: 4,
          bottom: 4,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Cabecera de la tarjeta (nombre + botón expand)
            InkWell(
              onTap: hasChildren ? () => onToggle(id) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    if (hasChildren)
                      AnimatedRotation(
                        turns: isExpanded ? 0.25 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      Icon(
                        Icons.remove,
                        size: 14,
                        color: colorScheme.outlineVariant,
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        columns.isNotEmpty ? columns.first.valueGetter(item) : '',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (actions.isNotEmpty) _buildActions(context),
                  ],
                ),
              ),
            ),
            // Resto de columnas
            if (columns.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: Column(
                  children: columns.skip(1).map((col) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 110,
                            child: Text(
                              col.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(child: _buildCellValue(context, col, theme)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Widget _buildCellValue(
    BuildContext context,
    AsaTableColumn<T> col,
    ThemeData theme,
  ) {
    if (col.cellBuilder != null) return col.cellBuilder!(context, item);

    var style = theme.textTheme.bodyMedium;
    if (col.textStyle != null) style = style?.merge(col.textStyle);
    final dynStyle = col.textStyleBuilder?.call(item);
    if (dynStyle != null) style = style?.merge(dynStyle);

    Widget text = Text(
      col.valueGetter(item),
      textAlign: col.align,
      style: style,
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

  Widget _buildActions(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final visibleActions = actions
        .where((a) => a.enabled?.call(item) ?? true)
        .toList();
    if (visibleActions.isEmpty) return const SizedBox.shrink();

    if (visibleActions.length <= inlineActionsThreshold) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: visibleActions.map((action) {
          return IconButton(
            tooltip: action.label,
            visualDensity: VisualDensity.compact,
            icon: Icon(action.icon, size: 20),
            color: action.color ?? colorScheme.onSurfaceVariant,
            onPressed: () => action.onPressed(item),
          );
        }).toList(),
      );
    }

    return PopupMenuButton<AsaTableAction<T>>(
      icon: Icon(Icons.more_vert, color: colorScheme.onSurfaceVariant),
      tooltip: actionsLabel,
      onSelected: (action) => action.onPressed(item),
      itemBuilder: (context) => visibleActions.map((action) {
        return PopupMenuItem<AsaTableAction<T>>(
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
        );
      }).toList(),
    );
  }
}

// ============================================================
// _HoverRow — resaltado al pasar el mouse (solo desktop)
// ============================================================

class _HoverRow extends StatefulWidget {
  final Widget child;
  const _HoverRow({required this.child});

  @override
  State<_HoverRow> createState() => _HoverRowState();
}

class _HoverRowState extends State<_HoverRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ColoredBox(
        color: _hovered
            ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.6)
            : Colors.transparent,
        child: widget.child,
      ),
    );
  }
}
