import 'package:flutter/material.dart';

/// Widget compacto del usuario para la app bar / header del layout.
/// Muestra el avatar del usuario y un menú con opciones:
/// - Notificaciones
/// - Sacar Backup
/// - Configurar servidor
/// - Cambiar tema claro/oscuro
/// - Cerrar sesión
///
/// Se usa tanto en [AsaMobileLayout] como en [AsaDesktopLayout].
///
/// Ejemplo:
/// ```dart
/// UserLayout(
///   displayName: 'Luis Dev',
///   email: 'luis@example.com',
///   onViewProfile: () => context.go('/profile'),
///   onToggleTheme: () => themeProvider.toggleTheme(),
///   onLogout: () => context.go('/auth'),
/// )
/// ```
class UserLayout extends StatelessWidget {
  /// Nombre completo del usuario.
  final String displayName;

  /// Email del usuario.
  final String? email;

  /// URL del avatar (asset o red). Null = iniciales del nombre.
  final String? avatarUrl;

  /// Número de notificaciones no leídas (0 = sin badge).
  final int notificationCount;

  /// Si el modo actual es oscuro (para el ícono del toggle).
  final bool isDarkMode;

  // ── Callbacks ────────────────────────────────────────────────────
  final VoidCallback? onViewNotifications;
  final VoidCallback? onViewProfile;
  final VoidCallback? onSettings;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onLogout;

  /// Si muestra la opción de configurar el servidor en el menú.
  final bool showSettings;

  /// Radio del avatar.
  final double avatarRadius;

  const UserLayout({
    super.key,
    required this.displayName,
    this.email,
    this.avatarUrl,
    this.notificationCount = 0,
    this.isDarkMode = false,
    this.onViewNotifications,
    this.onViewProfile,
    this.onSettings,
    this.onToggleTheme,
    this.onLogout,
    this.showSettings = true,
    this.avatarRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Botón de notificaciones ───────────────────────────
        _NotificationButton(
          count: notificationCount,
          onTap: onViewNotifications,
        ),

        const SizedBox(width: 4),

        // ── Avatar con menú desplegable ───────────────────────
        _UserMenuButton(
          displayName: displayName,
          email: email,
          avatarUrl: avatarUrl,
          avatarRadius: avatarRadius,
          isDarkMode: isDarkMode,
          showSettings: showSettings,
          onViewProfile: onViewProfile,
          onSettings: onSettings,
          onToggleTheme: onToggleTheme,
          onLogout: onLogout,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Botón de notificaciones
// ─────────────────────────────────────────────────────────────────────────────

class _NotificationButton extends StatelessWidget {
  final int count;
  final VoidCallback? onTap;

  const _NotificationButton({required this.count, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: 'Notificaciones',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                count > 0
                    ? Icons.notifications_rounded
                    : Icons.notifications_outlined,
                size: 22,
                color: colorScheme.onSurface,
              ),
              if (count > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.error,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: colorScheme.surface,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.onError,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Menú de usuario con avatar
// ─────────────────────────────────────────────────────────────────────────────

class _UserMenuButton extends StatelessWidget {
  final String displayName;
  final String? email;
  final String? avatarUrl;
  final double avatarRadius;
  final bool isDarkMode;
  final bool showSettings;
  final VoidCallback? onViewProfile;
  final VoidCallback? onSettings;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onLogout;

  const _UserMenuButton({
    required this.displayName,
    required this.avatarRadius,
    required this.isDarkMode,
    required this.showSettings,
    this.email,
    this.avatarUrl,
    this.onViewProfile,
    this.onSettings,
    this.onToggleTheme,
    this.onLogout,
  });

  String get _initials {
    final parts = displayName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return displayName.isNotEmpty
        ? displayName
              .substring(0, displayName.length >= 2 ? 2 : 1)
              .toUpperCase()
        : '?';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return PopupMenuButton<_UserMenuAction>(
      tooltip: 'Opciones de usuario',
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.15)),
      ),
      elevation: 8,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.15),
      color: colorScheme.surfaceContainerHigh,
      itemBuilder: (context) => [
        // ── Header del menú ───────────────────────────────────
        PopupMenuItem(
          enabled: false,
          padding: EdgeInsets.zero,
          child: _MenuHeader(
            displayName: displayName,
            email: email,
            avatarUrl: avatarUrl,
            initials: _initials,
            avatarRadius: 20,
          ),
        ),

        PopupMenuItem(
          enabled: false,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          height: 1,
          child: Divider(
            height: 1,
            color: colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),

        // ── Sacar Backup ────────────────────────────────────────
        _buildMenuItem(
          context,
          action: _UserMenuAction.profile,
          icon: Icons.cloud_download_outlined,
          label: 'Sacar Backup',
        ),

        // ── Configurar servidor ───────────────────────────────
        if (showSettings)
          _buildMenuItem(
            context,
            action: _UserMenuAction.settings,
            icon: Icons.dns_outlined,
            label: 'Configurar servidor',
          ),

        // ── Cambiar tema ──────────────────────────────────────
        _buildMenuItem(
          context,
          action: _UserMenuAction.toggleTheme,
          icon: isDarkMode
              ? Icons.light_mode_outlined
              : Icons.dark_mode_outlined,
          label: isDarkMode ? 'Modo claro' : 'Modo oscuro',
          trailing: _ThemeToggleIndicator(isDark: isDarkMode),
        ),

        PopupMenuItem(
          enabled: false,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          height: 1,
          child: Divider(
            height: 1,
            color: colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),

        // ── Cerrar sesión ─────────────────────────────────────
        _buildMenuItem(
          context,
          action: _UserMenuAction.logout,
          icon: Icons.logout_rounded,
          label: 'Cerrar sesión',
          isDestructive: true,
        ),
      ],
      onSelected: (action) {
        switch (action) {
          case _UserMenuAction.profile:
            onViewProfile?.call();
          case _UserMenuAction.settings:
            onSettings?.call();
          case _UserMenuAction.toggleTheme:
            onToggleTheme?.call();
          case _UserMenuAction.logout:
            onLogout?.call();
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: _AvatarWidget(
          avatarUrl: avatarUrl,
          initials: _initials,
          radius: avatarRadius,
        ),
      ),
    );
  }

  PopupMenuItem<_UserMenuAction> _buildMenuItem(
    BuildContext context, {
    required _UserMenuAction action,
    required IconData icon,
    required String label,
    bool isDestructive = false,
    Widget? trailing,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = isDestructive ? colorScheme.error : colorScheme.onSurface;

    return PopupMenuItem<_UserMenuAction>(
      value: action,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color.withValues(alpha: 0.8)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: isDestructive ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widgets auxiliares
// ─────────────────────────────────────────────────────────────────────────────

class _MenuHeader extends StatelessWidget {
  final String displayName;
  final String? email;
  final String? avatarUrl;
  final String initials;
  final double avatarRadius;

  const _MenuHeader({
    required this.displayName,
    required this.initials,
    required this.avatarRadius,
    this.email,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          _AvatarWidget(
            avatarUrl: avatarUrl,
            initials: initials,
            radius: avatarRadius,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  displayName,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (email != null)
                  Text(
                    email!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarWidget extends StatelessWidget {
  final String? avatarUrl;
  final String initials;
  final double radius;

  const _AvatarWidget({
    required this.initials,
    required this.radius,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (avatarUrl != null) {
      final isAsset = !avatarUrl!.startsWith('http');
      return CircleAvatar(
        radius: radius,
        backgroundImage: isAsset
            ? AssetImage(avatarUrl!) as ImageProvider
            : NetworkImage(avatarUrl!),
        onBackgroundImageError: (_, _) {},
        child: null,
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: colorScheme.primaryContainer,
      child: Text(
        initials,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.7,
        ),
      ),
    );
  }
}

class _ThemeToggleIndicator extends StatelessWidget {
  final bool isDark;

  const _ThemeToggleIndicator({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 32,
      height: 18,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        color: isDark
            ? colorScheme.primary
            : colorScheme.outline.withValues(alpha: 0.3),
      ),
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            left: isDark ? 14 : 2,
            top: 2,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? colorScheme.onPrimary : colorScheme.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Enum interno para las acciones del menú.
enum _UserMenuAction { profile, settings, toggleTheme, logout }
