import 'package:cofigril_app/menu/sidebar_menu.dart';
import 'package:cofigril_app/pages/dashboard_page.dart';
import 'package:cofigril_app/pages/login_page.dart';
import 'package:cofigril_app/provider/theme_mode_provider.dart';
import 'package:cofigril_app/router/inventory_routes.dart';
import 'package:cofigril_app/router/organizations_routes.dart';
import 'package:cofigril_app/router/product_routes.dart';
import 'package:cofigril_app/router/purchases_routes.dart';
import 'package:cofigril_app/router/sales_routes.dart';
import 'package:cofigril_app/router/users_routes.dart';
import 'package:cofigril_app/services/local_storage_service.dart';
import 'package:cofigril_app/widgets/layout/desktop_layout.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) async {
    final isAuth = await LocalStorageService.isAuthenticated();
    final isLoginRoute = state.matchedLocation == '/login';
    if (!isAuth && !isLoginRoute) return '/login';
    if (isAuth && isLoginRoute) return '/';
    return null;
  },

  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return Consumer(
          builder: (context, ref, _) {
            return FutureBuilder<String>(
              future: LocalStorageService.getUserDisplayName(),
              builder: (context, snapshot) {
                return DesktopLayout(
                  menuItems: sidebarMenu,
                  logoUrl: 'logo.png',
                  sidebarCollapsible: false,
                  activeRoute: state.uri.toString(),
                  titleLayout: 'Cofigril .Ltda',
                  userDisplayName: snapshot.data ?? 'Usuario',
                  onToggleTheme: () =>
                      ref.read(themeModeProvider.notifier).toggle(),
                  onLogout: () async {
                    await LocalStorageService.clearSession();
                    if (context.mounted) context.go('/login');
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
        ...salesRoutes,
        ...organizationsRoutes,
        ...usersRoutes,
        ...purchasesRoutes,
      ],
    ),

    GoRoute(
      path: '/login',
      name: LoginPage.name,
      builder: (context, state) => const LoginPage(),
    ),
  ],
);
