import 'dart:async';
import 'package:cofigril_app/menu/sidebar_menu.dart';
import 'package:cofigril_app/pages/dashboard_page.dart';
import 'package:cofigril_app/pages/login_page.dart';
import 'package:cofigril_app/provider/notification_provider.dart';
import 'package:cofigril_app/provider/theme_mode_provider.dart';
import 'package:cofigril_app/router/inventory_routes.dart';
import 'package:cofigril_app/router/organizations_routes.dart';
import 'package:cofigril_app/router/product_routes.dart';
import 'package:cofigril_app/router/users_routes.dart';
import 'package:cofigril_app/services/local_storage_service.dart';
import 'package:cofigril_app/services/session_service.dart';
import 'package:cofigril_app/widgets/dialog/backup_dialog.dart';
import 'package:cofigril_app/widgets/dialog/server_config_dialog.dart';
import 'package:cofigril_app/widgets/layout/desktop_layout.dart';
import 'package:cofigril_app/widgets/layout/notification_inbox.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Notifier que escucha eventos del [SessionService] y fuerza al router
/// a re-evaluar el redirect cuando la sesión expira.
class _SessionNotifier extends ChangeNotifier {
  _SessionNotifier() {
    _subscription = SessionService.instance.events.listen((event) {
      if (event == SessionEvent.expiredByInactivity ||
          event == SessionEvent.expiredByAuthError) {
        notifyListeners();
      }
    });
  }

  late final StreamSubscription<SessionEvent> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final _sessionNotifier = _SessionNotifier();

final appRouter = GoRouter(
  initialLocation: '/login',
  refreshListenable: _sessionNotifier,
  redirect: (context, state) async {
    final isAuth = await LocalStorageService.isAuthenticated();
    final isLoginRoute = state.matchedLocation == '/login';

    // 1. Sin token → login
    if (!isAuth && !isLoginRoute) return '/login';

    // 2. Con token: verificar inactividad
    if (isAuth) {
      final expired = await LocalStorageService.isSessionExpiredByInactivity(
        SessionService.defaultInactivityTimeout,
      );
      if (expired) {
        await LocalStorageService.clearSession();
        if (!isLoginRoute) return '/login';
        return null;
      }
    }

    // 3. Autenticado en login → volver a la última sección visitada
    if (isAuth && isLoginRoute) return lastMenuRoute();

    // 4. Autenticado y navegando → recordar la sección
    if (isAuth && isMenuRoute(state.matchedLocation)) {
      await LocalStorageService.saveLastRoute(state.matchedLocation);
    }

    return null;
  },

  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return Consumer(
          builder: (context, ref, _) {
            // Desktop: 18% de la pantalla, entre 240 y 320 px.
            // En mobile el layout usa su propio ancho (82% de la pantalla, máx. 320 px).
            final width = MediaQuery.sizeOf(context).width;
            final sidebarWidth = (width * 0.18).clamp(240.0, 320.0);
            final unreadNotifications = ref.watch(
              notificationProvider.select((s) => s.unreadCount),
            );

            return FutureBuilder<String>(
              future: LocalStorageService.getUserDisplayName(),
              builder: (context, snapshot) {
                final displayName = snapshot.data ?? 'Usuario';
                return DesktopLayout(
                  menuItems: sidebarMenu,
                  sidebarExpandedWidth: sidebarWidth,
                  logoUrl: 'assets/logo.png',
                  sidebarShowTitle: false,
                  sidebarLogoHeight: 90,
                  sidebarCollapsible: false,
                  sidebarInitiallyCollapsed: false,
                  sidebarInitiallyExpandAll: true,
                  activeRoute: state.uri.toString(),
                  titleLayout: 'Cofigril .Ltda',
                  userDisplayName: displayName,
                  notificationCount: unreadNotifications,
                  onViewNotifications: () {
                    ref.read(notificationProvider.notifier).refresh();
                    showNotificationInbox(context);
                  },
                  onToggleTheme: () =>
                      ref.read(themeModeProvider.notifier).toggle(),
                  onLogout: () async {
                    SessionService.instance.stopTimer();
                    await LocalStorageService.clearSession();
                    if (context.mounted) context.go('/login');
                  },
                  onViewProfile: () async {
                    await showDialog(
                      context: context,
                      builder: (context) {
                        return const BackupDialog();
                      },
                    );
                  },
                  onSettings: () async {
                    final changed = await ServerConfigDialog.show(context);
                    // Reconecta las notificaciones a la nueva dirección
                    if (changed && context.mounted) {
                      ref.invalidate(notificationProvider);
                    }
                  },
                  onNavigate: (route) => context.go(route),
                  child: child,
                );
              },
            );
          },
        );
      },
      routes: [
        GoRoute(
          path: '/',
          name: DashboardPage.name,
          builder: (context, state) => const DashboardPage(),
        ),
        ...inventoryRoutes,
        ...productsRoutes,
        ...organizationsRoutes,
        ...usersRoutes,
      ],
    ),

    GoRoute(
      path: '/login',
      name: LoginPage.name,
      builder: (context, state) => const LoginPage(),
    ),
  ],
);
