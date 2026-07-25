import 'package:cofigril_app/pages/sales/orders_page.dart';
import 'package:cofigril_app/pages/sales/payments_page.dart';
import 'package:cofigril_app/pages/sales/sales_page.dart';
import 'package:go_router/go_router.dart';

const String pathBase = "/sales";
final List<RouteBase> salesRoutes = [
  GoRoute(
    path: '$pathBase/list',
    name: SalesPage.name,
    builder: (context, state) => SalesPage(),
  ),
  GoRoute(
    path: '$pathBase/payments',
    name: PaymentsPage.name,
    builder: (context, state) => PaymentsPage(),
  ),
  GoRoute(
    path: '$pathBase/orders',
    name: OrdersPage.name,
    builder: (context, state) => OrdersPage(),
  ),
];
