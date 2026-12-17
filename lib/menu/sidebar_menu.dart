import 'package:cofigril_app/services/local_storage_service.dart';
import 'package:cofigril_app/widgets/sidebar/sidebar_item.dart';
import 'package:flutter/material.dart';

/// Si [route] es una de las secciones del menú.
bool isMenuRoute(String route, [List<SidebarItem>? items]) =>
    (items ?? sidebarMenu).any(
      (item) => item.route == route || isMenuRoute(route, item.children),
    );

/// Sección donde se quedó el usuario, o el resumen si todavía no hay ninguna.
Future<String> lastMenuRoute() async {
  final route = await LocalStorageService.getLastRoute();
  return route != null && isMenuRoute(route) ? route : '/';
}

final List<SidebarItem> sidebarMenu = [
  SidebarItem(
    id: 'dashboard',
    label: 'Resumen',
    icon: Icons.dashboard_outlined,
    activeIcon: Icons.dashboard,
    route: '/',
  ),

  SidebarItem(
    id: 'inventory',
    label: 'Inventario',
    icon: Icons.warehouse_outlined,
    activeIcon: Icons.warehouse,
    children: [
      SidebarItem(
        id: 'branches',
        label: 'Sucursales',
        icon: Icons.store_outlined,
        route: '/inventory/subsidiaries',
      ),
      SidebarItem(
        id: 'warehouses',
        label: 'Almacenes',
        icon: Icons.warehouse_outlined,
        route: '/inventory/warehouses',
      ),
      SidebarItem(
        id: 'stock-movements',
        label: 'Movimientos de almacén',
        icon: Icons.swap_horiz,
        route: '/inventory/movements',
      ),
      SidebarItem(
        id: 'machines',
        label: 'Maquinas',
        icon: Icons.precision_manufacturing,
        route: '/inventory/machines',
      ),
    ],
  ),

  SidebarItem(
    id: 'products',
    label: 'Productos',
    icon: Icons.inventory_2_outlined,
    activeIcon: Icons.inventory_2,
    children: [
      SidebarItem(
        id: 'unit-measures',
        label: 'Unidades de medida',
        icon: Icons.straighten,
        route: '/products/unit-measures',
      ),
      SidebarItem(
        id: 'products-list',
        label: 'Productos',
        icon: Icons.inventory_2_outlined,
        route: '/products/list',
      ),
    ],
  ),

  // SidebarItem(
  //   id: 'sales',
  //   label: 'Ventas',
  //   icon: Icons.point_of_sale_outlined,
  //   activeIcon: Icons.point_of_sale,
  //   children: [
  //     SidebarItem(
  //       id: 'sales-list',
  //       label: 'Ventas',
  //       icon: Icons.receipt_long_outlined,
  //       route: '/sales/list',
  //     ),
  //     SidebarItem(
  //       id: 'payments',
  //       label: 'Pagos',
  //       icon: Icons.payments_outlined,
  //       route: '/sales/payments',
  //     ),
  //     SidebarItem(
  //       id: 'orders',
  //       label: 'Pedidos',
  //       icon: Icons.shopping_cart_outlined,
  //       route: '/sales/orders',
  //     ),
  //   ],
  // ),

  // SidebarItem(
  //   id: 'purchases',
  //   label: 'Compras',
  //   icon: Icons.shopping_bag_outlined,
  //   activeIcon: Icons.shopping_bag,
  //   children: [
  //     SidebarItem(
  //       id: 'purchase-list',
  //       label: 'Compras',
  //       icon: Icons.receipt_outlined,
  //       route: '/purchases/list',
  //     ),
  //     SidebarItem(
  //       id: 'cost-lists',
  //       label: 'Lista de costos',
  //       icon: Icons.attach_money_outlined,
  //       route: '/purchases/costs',
  //     ),
  //   ],
  // ),
  SidebarItem(
    id: 'organizations',
    label: 'Organizaciones',
    icon: Icons.business_outlined,
    activeIcon: Icons.business,
    children: [
      SidebarItem(
        id: 'customers',
        label: 'Clientes',
        icon: Icons.people_outline,
        route: '/organizations/customers',
      ),
      SidebarItem(
        id: 'suppliers',
        label: 'Proveedores',
        icon: Icons.local_shipping_outlined,
        route: '/organizations/suppliers',
      ),
    ],
  ),

  SidebarItem(
    id: 'users',
    label: 'Usuarios',
    icon: Icons.admin_panel_settings_outlined,
    activeIcon: Icons.admin_panel_settings,
    children: [
      SidebarItem(
        id: 'users-list',
        label: 'Usuarios',
        icon: Icons.person_outline,
        route: '/users/list',
      ),
      SidebarItem(
        id: 'employees',
        label: 'Empleados',
        icon: Icons.badge_outlined,
        route: '/users/employees',
      ),
      SidebarItem(
        id: 'roles',
        label: 'Roles',
        icon: Icons.security_outlined,
        route: '/users/roles',
      ),
    ],
  ),
];
