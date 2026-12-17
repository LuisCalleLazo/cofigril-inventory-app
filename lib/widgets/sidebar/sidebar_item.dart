import 'package:flutter/material.dart';

class SidebarItem {
  final String id;
  final String label;
  final IconData? icon;
  final IconData? activeIcon;
  final String? route;
  final String? badge;
  final Color? badgeColor;
  final bool disabled;
  final List<SidebarItem> children;
  final bool dividerAbove;
  final String? sectionLabel;
  final String? tooltip;
  final VoidCallback? onTap;

  const SidebarItem({
    required this.id,
    required this.label,
    this.icon,
    this.activeIcon,
    this.route,
    this.badge,
    this.badgeColor,
    this.disabled = false,
    this.children = const [],
    this.dividerAbove = false,
    this.sectionLabel,
    this.tooltip,
    this.onTap,
  });

  bool get hasChildren => children.isNotEmpty;

  bool get isGroup => hasChildren && route == null;

  /// Si [location] es la ruta de este ítem o una subruta suya. Se compara por
  /// segmentos: '/' solo coincide consigo misma y no con todas las demás.
  bool matches(String? location) {
    if (route == null || location == null) return false;
    final path = Uri.parse(location).path;
    return path == route || path.startsWith('$route/');
  }

  /// Copia con modificaciones.
  SidebarItem copyWith({
    String? id,
    String? label,
    IconData? icon,
    IconData? activeIcon,
    String? route,
    String? badge,
    Color? badgeColor,
    bool? disabled,
    List<SidebarItem>? children,
    bool? dividerAbove,
    String? sectionLabel,
    String? tooltip,
    VoidCallback? onTap,
  }) {
    return SidebarItem(
      id: id ?? this.id,
      label: label ?? this.label,
      icon: icon ?? this.icon,
      activeIcon: activeIcon ?? this.activeIcon,
      route: route ?? this.route,
      badge: badge ?? this.badge,
      badgeColor: badgeColor ?? this.badgeColor,
      disabled: disabled ?? this.disabled,
      children: children ?? this.children,
      dividerAbove: dividerAbove ?? this.dividerAbove,
      sectionLabel: sectionLabel ?? this.sectionLabel,
      tooltip: tooltip ?? this.tooltip,
      onTap: onTap ?? this.onTap,
    );
  }
}
