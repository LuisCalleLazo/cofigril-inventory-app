import 'package:cofigril_app/widgets/sidebar/item_sidebar.dart';
import 'package:cofigril_app/widgets/sidebar/logo_sidebar.dart';
import 'package:cofigril_app/widgets/sidebar/sidebar_item.dart';
import 'package:flutter/material.dart';

/// Posición del sidebar en la pantalla.
enum SidebarPosition { left, right }

/// Modo de visualización del sidebar.
enum SidebarMode {
  /// Fijo en el layout (empuja el contenido).
  fixed,

  /// Superpuesto encima del contenido (drawer).
  overlay,
}

/// Sidebar completo y configurable para ASA Platform.
///
/// Características:
/// - Posición izquierda o derecha
/// - Modo colapsado (rail) / expandido
/// - Logo personalizable con [AsaLogoSidebar]
/// - Lista de ítems con subitems recursivos
/// - Header y footer personalizables
/// - Botón de colapso integrado
/// - Animación suave de expansión/colapso
///
/// Ejemplo:
/// ```dart
/// Sidebar(
///   items: menuItems,
///   activeRoute: GoRouterState.of(context).uri.toString(),
///   logoUrl: 'assets/logo.png',
///   title: 'ASA Platform',
///   onNavigate: (route) => context.go(route),
/// )
/// ```
class Sidebar extends StatefulWidget {
  /// Lista de ítems del menú.
  final List<SidebarItem> items;

  /// Ruta activa actual.
  final String? activeRoute;

  /// URL del logo (asset local o URL remota). Null = ícono de fallback.
  final String? logoUrl;

  /// Widget personalizado para el logo (prioridad sobre [logoUrl]).
  final Widget? logoWidget;

  /// Ícono de fallback cuando no hay logo.
  final IconData fallbackLogoIcon;

  /// Título del sistema (nombre de la app/empresa).
  final String? title;

  /// Subtítulo (versión, rol, etc.).
  final String? subtitle;

  /// Alto del logo cuando se muestra solo (sin título), a todo el ancho.
  final double logoHeight;

  /// Posición del sidebar.
  final SidebarPosition position;

  /// Ancho cuando está expandido.
  final double expandedWidth;

  /// Ancho cuando está colapsado (modo rail).
  final double collapsedWidth;

  /// Si inicia colapsado.
  final bool initiallyCollapsed;

  /// Si se puede colapsar (muestra el botón de toggle).
  final bool collapsible;

  /// Widget personalizado para el área del footer del sidebar.
  final Widget? footer;

  /// Widget personalizado para el área del header (debajo del logo).
  final Widget? header;

  /// Set externo de IDs expandidos (controlado externamente).
  final Set<String>? expandedIds;

  /// Callback cuando cambia el estado de expansión de un ítem.
  final void Function(String id, bool expanded)? onExpandedChanged;

  /// Callback de navegación.
  final void Function(String route)? onNavigate;

  /// Callback cuando se colapsa/expande el sidebar.
  final void Function(bool collapsed)? onCollapsedChanged;

  /// Callback al tocar el logo.
  final VoidCallback? onLogoTap;

  /// Si muestra el divider entre el sidebar y el contenido.
  final bool showBorder;

  /// Color de fondo del sidebar. Null = usa surfaceContainerLow del tema.
  final Color? backgroundColor;

  const Sidebar({
    super.key,
    required this.items,
    this.activeRoute,
    this.logoUrl,
    this.logoWidget,
    this.fallbackLogoIcon = Icons.dashboard_rounded,
    this.title,
    this.subtitle,
    this.logoHeight = 90,
    this.position = SidebarPosition.left,
    this.expandedWidth = 260,
    this.collapsedWidth = 64,
    this.initiallyCollapsed = false,
    this.collapsible = true,
    this.footer,
    this.header,
    this.expandedIds,
    this.onExpandedChanged,
    this.onNavigate,
    this.onCollapsedChanged,
    this.onLogoTap,
    this.showBorder = true,
    this.backgroundColor,
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  late bool _collapsed;
  late Set<String> _expandedIds;

  @override
  void initState() {
    super.initState();
    _collapsed = widget.initiallyCollapsed;
    _expandedIds = widget.expandedIds ?? {};
  }

  @override
  void didUpdateWidget(Sidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expandedIds != null) {
      _expandedIds = widget.expandedIds!;
    }
  }

  void _toggleCollapsed() {
    setState(() => _collapsed = !_collapsed);
    widget.onCollapsedChanged?.call(_collapsed);
  }

  void _handleExpanded(String id, bool expanded) {
    if (widget.expandedIds != null) {
      // Control externo
      widget.onExpandedChanged?.call(id, expanded);
    } else {
      // Control interno
      setState(() {
        if (expanded) {
          _expandedIds.add(id);
        } else {
          _expandedIds.remove(id);
        }
      });
      widget.onExpandedChanged?.call(id, expanded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final targetWidth = _collapsed
        ? widget.collapsedWidth
        : widget.expandedWidth;
    final isRight = widget.position == SidebarPosition.right;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOutCubic,
      width: targetWidth,
      child: Container(
        decoration: BoxDecoration(
          color: widget.backgroundColor ?? colorScheme.surfaceContainerLow,
          border: widget.showBorder
              ? Border(
                  right: isRight
                      ? BorderSide.none
                      : BorderSide(
                          color: colorScheme.outline.withValues(alpha: 0.15),
                          width: 1,
                        ),
                  left: isRight
                      ? BorderSide(
                          color: colorScheme.outline.withValues(alpha: 0.15),
                          width: 1,
                        )
                      : BorderSide.none,
                )
              : null,
        ),
        child: Column(
          children: [
            // ── Logo ─────────────────────────────────────────
            LogoSidebar(
              logoUrl: widget.logoUrl,
              logoWidget: widget.logoWidget,
              fallbackIcon: widget.fallbackLogoIcon,
              title: widget.title,
              subtitle: widget.subtitle,
              collapsed: _collapsed,
              fullLogoHeight: widget.logoHeight,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
              onTap: widget.onLogoTap,
            ),

            // ── Header personalizado ──────────────────────────
            if (widget.header != null && !_collapsed) widget.header!,

            // Divider bajo el header
            Divider(
              height: 1,
              thickness: 1,
              color: colorScheme.outline.withValues(alpha: 0.12),
            ),

            // ── Lista de ítems ────────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: widget.items.length,
                itemBuilder: (context, index) {
                  return ItemSidebar(
                    item: widget.items[index],
                    activeRoute: widget.activeRoute,
                    collapsed: _collapsed,
                    depth: 0,
                    expandedIds: _expandedIds,
                    onExpandedChanged: _handleExpanded,
                    onNavigate: widget.onNavigate,
                  );
                },
              ),
            ),

            // ── Footer personalizado ──────────────────────────
            if (widget.footer != null) ...[
              Divider(
                height: 1,
                thickness: 1,
                color: colorScheme.outline.withValues(alpha: 0.12),
              ),
              widget.footer!,
            ],

            // ── Botón de colapso ──────────────────────────────
            if (widget.collapsible) _buildCollapseButton(colorScheme, isRight),
          ],
        ),
      ),
    );
  }

  Widget _buildCollapseButton(ColorScheme colorScheme, bool isRight) {
    // Icono direccional según posición y estado
    IconData icon;
    if (isRight) {
      icon = _collapsed
          ? Icons.keyboard_arrow_left_rounded
          : Icons.keyboard_arrow_right_rounded;
    } else {
      icon = _collapsed
          ? Icons.keyboard_arrow_right_rounded
          : Icons.keyboard_arrow_left_rounded;
    }

    return Tooltip(
      message: _collapsed ? 'Expandir menú' : 'Colapsar menú',
      child: InkWell(
        onTap: _toggleCollapsed,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
