import 'package:cofigril_app/widgets/sidebar/sidebar_item.dart';
import 'package:flutter/material.dart';

class ItemSidebar extends StatefulWidget {
  final SidebarItem item;

  /// Ruta actualmente activa (para resaltar el ítem correcto).
  final String? activeRoute;

  /// Si el sidebar está colapsado (solo ícono).
  final bool collapsed;

  /// Profundidad actual (para indentación de subitems).
  final int depth;

  /// Set de IDs expandidos (para grupos).
  final Set<String> expandedIds;

  /// Callback cuando se cambia el estado de expansión.
  final void Function(String id, bool expanded)? onExpandedChanged;

  /// Callback de navegación.
  final void Function(String route)? onNavigate;

  /// Si los ítems de subitems activos deben expandir automáticamente el padre.
  final bool autoExpand;

  const ItemSidebar({
    super.key,
    required this.item,
    this.activeRoute,
    this.collapsed = false,
    this.depth = 0,
    this.expandedIds = const {},
    this.onExpandedChanged,
    this.onNavigate,
    this.autoExpand = true,
  });

  @override
  State<ItemSidebar> createState() => _ItemSidebarState();
}

class _ItemSidebarState extends State<ItemSidebar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _expandAnimation;

  bool get _isExpanded => widget.expandedIds.contains(widget.item.id);

  bool get _isActive {
    if (widget.activeRoute == null) return false;
    if (widget.item.route != null &&
        widget.activeRoute!.startsWith(widget.item.route!)) {
      return true;
    }
    return false;
  }

  bool get _hasActiveChild {
    if (widget.activeRoute == null) return false;
    return _checkActiveChild(widget.item.children);
  }

  bool _checkActiveChild(List<SidebarItem> items) {
    for (final item in items) {
      if (item.route != null && widget.activeRoute!.startsWith(item.route!)) {
        return true;
      }
      if (_checkActiveChild(item.children)) return true;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 220),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOutCubic,
    );
    if (_isExpanded) _animController.value = 1.0;
  }

  @override
  void didUpdateWidget(ItemSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isExpanded) {
      _animController.forward();
    } else {
      _animController.reverse();
    }
    // Auto-expand si un hijo está activo
    if (widget.autoExpand && _hasActiveChild && !_isExpanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onExpandedChanged?.call(widget.item.id, true);
      });
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.item.disabled) return;

    if (widget.item.hasChildren) {
      widget.onExpandedChanged?.call(widget.item.id, !_isExpanded);
    } else if (widget.item.route != null) {
      widget.onNavigate?.call(widget.item.route!);
    }
    widget.item.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Separador superior
        if (widget.item.dividerAbove && widget.depth == 0)
          Divider(
            height: 16,
            thickness: 1,
            indent: 12,
            endIndent: 12,
            color: colorScheme.outline.withValues(alpha: 0.2),
          ),

        // Etiqueta de sección
        if (widget.item.sectionLabel != null &&
            !widget.collapsed &&
            widget.depth == 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
            child: Text(
              widget.item.sectionLabel!.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.4),
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),

        // Ítem principal
        _buildItemTile(colorScheme),

        // Subitems (animados)
        if (widget.item.hasChildren && !widget.collapsed)
          SizeTransition(
            sizeFactor: _expandAnimation,
            axisAlignment: -1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: widget.item.children
                  .map(
                    (child) => ItemSidebar(
                      item: child,
                      activeRoute: widget.activeRoute,
                      collapsed: false,
                      depth: widget.depth + 1,
                      expandedIds: widget.expandedIds,
                      onExpandedChanged: widget.onExpandedChanged,
                      onNavigate: widget.onNavigate,
                      autoExpand: widget.autoExpand,
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildItemTile(ColorScheme colorScheme) {
    final isActive = _isActive;
    final isParentActive = _hasActiveChild && !isActive;

    // Indentación por profundidad
    final double leftPadding = widget.collapsed
        ? 0
        : (widget.depth == 0 ? 8.0 : 8.0 + (widget.depth * 16.0));

    Widget tile = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: EdgeInsets.symmetric(
        horizontal: widget.collapsed ? 4 : 8,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        color: isActive
            ? colorScheme.primaryContainer
            : isParentActive
            ? colorScheme.surfaceContainerHighest
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handleTap,
          borderRadius: BorderRadius.circular(8),
          child: Opacity(
            opacity: widget.item.disabled ? 0.4 : 1.0,
            child: Padding(
              padding: EdgeInsets.only(
                left: leftPadding,
                right: 8,
                top: 10,
                bottom: 10,
              ),
              child: Row(
                children: [
                  // Indicador activo (línea lateral para subitems)
                  if (widget.depth > 0)
                    Container(
                      width: 2,
                      height: 16,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: isActive
                            ? colorScheme.primary
                            : colorScheme.outline.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                  // Ícono
                  if (widget.item.icon != null)
                    Icon(
                      isActive && widget.item.activeIcon != null
                          ? widget.item.activeIcon
                          : widget.item.icon,
                      size: 20,
                      color: isActive
                          ? colorScheme.onPrimaryContainer
                          : isParentActive
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),

                  // Label y badge (ocultos en modo colapsado)
                  if (!widget.collapsed) ...[
                    if (widget.item.icon != null) const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.item.label,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isActive
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurface,
                          fontWeight: isActive || isParentActive
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Badge
                    if (widget.item.badge != null)
                      _BadgeWidget(
                        label: widget.item.badge!,
                        color: widget.item.badgeColor ?? colorScheme.error,
                        onActive: isActive,
                      ),

                    // Flecha de expansión
                    if (widget.item.hasChildren)
                      AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 220),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: isActive
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],

                  // Badge en modo colapsado (punto rojo)
                  if (widget.collapsed && widget.item.badge != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: widget.item.badgeColor ?? colorScheme.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Tooltip en modo colapsado
    if (widget.collapsed) {
      tile = Tooltip(
        message: widget.item.tooltip ?? widget.item.label,
        preferBelow: false,
        child: tile,
      );
    }

    return tile;
  }
}

/// Badge compacto para el ítem.
class _BadgeWidget extends StatelessWidget {
  final String label;
  final Color color;
  final bool onActive;

  const _BadgeWidget({
    required this.label,
    required this.color,
    required this.onActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: onActive
            ? color.withValues(alpha: 0.2)
            : color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 0.5),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
      ),
    );
  }
}
