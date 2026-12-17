import 'dart:math' as math;

import 'package:cofigril_app/widgets/layout/user_layout.dart';
import 'package:cofigril_app/widgets/sidebar/sidebar.dart';
import 'package:cofigril_app/widgets/sidebar/sidebar_item.dart';
import 'package:flutter/material.dart';

class DesktopLayout extends StatefulWidget {
  // ── Sidebar ───────────────────────────────────────────────────────
  final List<SidebarItem> menuItems;
  final String? activeRoute;
  final String? logoUrl;
  final Widget? logoWidget;
  final IconData fallbackLogoIcon;
  final String? titleLayout;
  final String? sidebarSubtitle;

  /// Si el sidebar muestra [titleLayout] / [sidebarSubtitle] junto al logo.
  /// En false se muestra solo el logo, grande y a todo el ancho.
  final bool sidebarShowTitle;

  /// Alto del logo cuando se muestra solo (sin título).
  final double sidebarLogoHeight;
  final SidebarPosition sidebarPosition;
  final double sidebarExpandedWidth;
  final double sidebarCollapsedWidth;
  final bool sidebarInitiallyCollapsed;

  /// Si los grupos del menú (ítems con hijos) inician desplegados.
  final bool sidebarInitiallyExpandAll;
  final bool sidebarCollapsible;
  final Widget? sidebarFooter;
  final Widget? sidebarHeader;
  final Set<String>? expandedIds;
  final void Function(String id, bool expanded)? onExpandedChanged;
  final void Function(String route)? onNavigate;
  final void Function(bool collapsed)? onSidebarCollapsedChanged;

  // ── Responsive ────────────────────────────────────────────────────
  /// Por debajo de este ancho el sidebar se convierte en overlay lateral.
  final double mobileBreakpoint;

  /// En mobile, porcentaje del ancho de pantalla que ocupa el sidebar (0-1).
  final double mobileSidebarWidthFactor;

  /// En mobile, ancho máximo del sidebar en píxeles.
  final double mobileSidebarMaxWidth;

  // ── AppBar ────────────────────────────────────────────────────────
  final String? appBarTitle;
  final String Function(String? activeRoute)? appBarTitleBuilder;
  final List<Widget>? appBarActions;
  final bool showAppBar;
  final PreferredSizeWidget? customAppBar;

  // ── User ──────────────────────────────────────────────────────────
  final String userDisplayName;
  final String? userEmail;
  final String? userAvatarUrl;
  final int notificationCount;
  final bool isDarkMode;
  final VoidCallback? onViewNotifications;
  final VoidCallback? onViewProfile;
  final VoidCallback? onSettings;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onLogout;

  // ── Contenido ─────────────────────────────────────────────────────
  final Widget child;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final EdgeInsetsGeometry contentPadding;

  const DesktopLayout({
    super.key,
    required this.menuItems,
    required this.child,
    required this.userDisplayName,
    this.activeRoute,
    this.logoUrl,
    this.logoWidget,
    this.fallbackLogoIcon = Icons.dashboard_rounded,
    this.titleLayout,
    this.sidebarSubtitle,
    this.sidebarShowTitle = true,
    this.sidebarLogoHeight = 90,
    this.sidebarPosition = SidebarPosition.left,
    this.sidebarExpandedWidth = 260,
    this.sidebarCollapsedWidth = 64,
    this.sidebarInitiallyCollapsed = false,
    this.sidebarInitiallyExpandAll = false,
    this.sidebarCollapsible = true,
    this.sidebarFooter,
    this.sidebarHeader,
    this.expandedIds,
    this.onExpandedChanged,
    this.onNavigate,
    this.onSidebarCollapsedChanged,
    this.mobileBreakpoint = 768,
    this.mobileSidebarWidthFactor = 0.82,
    this.mobileSidebarMaxWidth = 320,
    this.appBarTitle,
    this.appBarTitleBuilder,
    this.appBarActions,
    this.showAppBar = true,
    this.customAppBar,
    this.userEmail,
    this.userAvatarUrl,
    this.notificationCount = 0,
    this.isDarkMode = false,
    this.onViewNotifications,
    this.onViewProfile,
    this.onSettings,
    this.onToggleTheme,
    this.onLogout,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.contentPadding = EdgeInsets.zero,
  });

  @override
  State<DesktopLayout> createState() => _DesktopLayoutState();
}

class _DesktopLayoutState extends State<DesktopLayout>
    with SingleTickerProviderStateMixin {
  late Set<String> _expandedIds;

  // ── Control del overlay mobile ────────────────────────────────────
  bool _drawerOpen = false;
  late AnimationController _drawerAnimController;
  late Animation<double> _drawerSlide;
  late Animation<double> _overlayOpacity;

  @override
  void initState() {
    super.initState();
    _expandedIds = widget.expandedIds != null
        ? Set.from(widget.expandedIds!)
        : widget.sidebarInitiallyExpandAll
        ? _collectGroupIds(widget.menuItems)
        : {};

    _drawerAnimController = AnimationController(
      duration: const Duration(milliseconds: 280),
      vsync: this,
    );
    _drawerSlide = CurvedAnimation(
      parent: _drawerAnimController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _overlayOpacity = CurvedAnimation(
      parent: _drawerAnimController,
      curve: Curves.easeOut,
    );
  }

  /// IDs de todos los ítems con hijos (para desplegar todo el menú).
  static Set<String> _collectGroupIds(List<SidebarItem> items) {
    final ids = <String>{};
    for (final item in items) {
      if (item.hasChildren) {
        ids.add(item.id);
        ids.addAll(_collectGroupIds(item.children));
      }
    }
    return ids;
  }

  /// Ancho del sidebar en mobile: % de la pantalla con un máximo.
  double _mobileSidebarWidth(double screenWidth) => math.min(
    screenWidth * widget.mobileSidebarWidthFactor,
    widget.mobileSidebarMaxWidth,
  );

  @override
  void didUpdateWidget(DesktopLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expandedIds != null) {
      _expandedIds = Set.from(widget.expandedIds!);
    }
  }

  @override
  void dispose() {
    _drawerAnimController.dispose();
    super.dispose();
  }

  void _openDrawer() {
    setState(() => _drawerOpen = true);
    _drawerAnimController.forward();
  }

  void _closeDrawer() {
    _drawerAnimController.reverse().then((_) {
      if (mounted) setState(() => _drawerOpen = false);
    });
  }

  void _toggleDrawer() {
    if (_drawerOpen) {
      _closeDrawer();
    } else {
      _openDrawer();
    }
  }

  String get _appBarTitle {
    if (widget.appBarTitleBuilder != null) {
      return widget.appBarTitleBuilder!(widget.activeRoute);
    }
    return widget.appBarTitle ?? widget.titleLayout ?? '';
  }

  void _handleExpanded(String id, bool expanded) {
    if (widget.expandedIds != null) {
      widget.onExpandedChanged?.call(id, expanded);
    } else {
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

  Sidebar _buildSidebarWidget({required bool forOverlay, double? width}) {
    return Sidebar(
      items: widget.menuItems,
      activeRoute: widget.activeRoute,
      logoUrl: widget.logoUrl,
      logoWidget: widget.logoWidget,
      fallbackLogoIcon: widget.fallbackLogoIcon,
      title: widget.sidebarShowTitle ? widget.titleLayout : null,
      subtitle: widget.sidebarShowTitle ? widget.sidebarSubtitle : null,
      logoHeight: widget.sidebarLogoHeight,
      position: widget.sidebarPosition,
      expandedWidth: width ?? widget.sidebarExpandedWidth,
      collapsedWidth: widget.sidebarCollapsedWidth,
      initiallyCollapsed: forOverlay ? false : widget.sidebarInitiallyCollapsed,
      collapsible: forOverlay ? false : widget.sidebarCollapsible,
      showBorder: false,
      footer: widget.sidebarFooter,
      header: widget.sidebarHeader,
      expandedIds: _expandedIds,
      onExpandedChanged: _handleExpanded,
      onNavigate: (route) {
        if (forOverlay) _closeDrawer();
        widget.onNavigate?.call(route);
      },
      onCollapsedChanged: forOverlay ? null : widget.onSidebarCollapsedChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < widget.mobileBreakpoint;

    return isMobile ? _buildMobile(screenWidth) : _buildDesktop();
  }

  // ─────────────────────────────────────────────────────────────────
  // Desktop: sidebar fijo en Row
  // ─────────────────────────────────────────────────────────────────
  Widget _buildDesktop() {
    final isRight = widget.sidebarPosition == SidebarPosition.right;
    final colorScheme = Theme.of(context).colorScheme;

    final sidebar = Container(
      decoration: BoxDecoration(
        border: Border(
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
        ),
      ),
      child: _buildSidebarWidget(forOverlay: false),
    );

    final content = Expanded(
      child: Column(
        children: [
          if (widget.showAppBar)
            widget.customAppBar ?? _buildAppBar(isMobile: false),
          Expanded(
            child: Padding(padding: widget.contentPadding, child: widget.child),
          ),
        ],
      ),
    );

    return Scaffold(
      floatingActionButton: widget.floatingActionButton,
      floatingActionButtonLocation: widget.floatingActionButtonLocation,
      body: Row(children: isRight ? [content, sidebar] : [sidebar, content]),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // Mobile: overlay animado con backdrop
  // ─────────────────────────────────────────────────────────────────
  Widget _buildMobile(double screenWidth) {
    final isRight = widget.sidebarPosition == SidebarPosition.right;
    final drawerWidth = _mobileSidebarWidth(screenWidth);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: widget.floatingActionButton,
      floatingActionButtonLocation: widget.floatingActionButtonLocation,
      body: Stack(
        children: [
          // ── Contenido principal ───────────────────────────────────
          Column(
            children: [
              if (widget.showAppBar)
                widget.customAppBar ??
                    _buildAppBar(isMobile: true, onHamburger: _toggleDrawer),
              Expanded(
                child: Padding(
                  padding: widget.contentPadding,
                  child: widget.child,
                ),
              ),
            ],
          ),

          // ── Overlay oscuro (backdrop) ─────────────────────────────
          if (_drawerOpen)
            AnimatedBuilder(
              animation: _overlayOpacity,
              builder: (context, _) {
                return GestureDetector(
                  onTap: _closeDrawer,
                  child: Container(
                    color: Colors.black.withValues(
                      alpha: 0.45 * _overlayOpacity.value,
                    ),
                  ),
                );
              },
            ),

          // ── Panel del sidebar deslizable ──────────────────────────
          if (_drawerOpen)
            AnimatedBuilder(
              animation: _drawerSlide,
              builder: (context, child) {
                final slideValue = _drawerSlide.value;
                final hiddenOffset = isRight ? drawerWidth : -drawerWidth;
                final offset = hiddenOffset * (1 - slideValue);

                return Positioned(
                  top: 0,
                  bottom: 0,
                  left: isRight ? null : 0,
                  right: isRight ? 0 : null,
                  child: Transform.translate(
                    offset: Offset(offset, 0),
                    child: child,
                  ),
                );
              },
              child: Material(
                elevation: 16,
                shadowColor: colorScheme.shadow.withValues(alpha: 0.3),
                child: SizedBox(
                  width: drawerWidth,
                  child: _buildSidebarWidget(
                    forOverlay: true,
                    width: drawerWidth,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // AppBar
  // ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar({
    required bool isMobile,
    VoidCallback? onHamburger,
  }) {
    final isRight = widget.sidebarPosition == SidebarPosition.right;

    // Hamburguesa izquierda (sidebar izquierdo)
    Widget? leading;
    if (isMobile && !isRight) {
      leading = IconButton(
        icon: AnimatedIcon(
          icon: AnimatedIcons.menu_close,
          progress: _drawerAnimController,
        ),
        tooltip: _drawerOpen ? 'Cerrar menú' : 'Abrir menú',
        onPressed: onHamburger,
      );
    }

    return AppBar(
      automaticallyImplyLeading: false,
      leading: leading,
      title: Text(_appBarTitle),
      actions: [
        // Hamburguesa derecha (sidebar derecho en mobile)
        if (isMobile && isRight)
          IconButton(
            icon: AnimatedIcon(
              icon: AnimatedIcons.menu_close,
              progress: _drawerAnimController,
            ),
            tooltip: _drawerOpen ? 'Cerrar menú' : 'Abrir menú',
            onPressed: onHamburger,
          ),
        ...?widget.appBarActions,
        UserLayout(
          showSettings: widget.onSettings != null,
          displayName: widget.userDisplayName,
          email: widget.userEmail,
          avatarUrl: widget.userAvatarUrl,
          notificationCount: widget.notificationCount,
          isDarkMode: widget.isDarkMode,
          onViewNotifications: widget.onViewNotifications,
          onViewProfile: widget.onViewProfile,
          onSettings: widget.onSettings,
          onToggleTheme: widget.onToggleTheme,
          onLogout: widget.onLogout,
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
