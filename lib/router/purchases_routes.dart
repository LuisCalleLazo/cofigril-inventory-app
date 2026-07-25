import 'package:cofigril_app/pages/purchases/product_costs_page.dart';
import 'package:cofigril_app/pages/purchases/purchases_page.dart';
import 'package:go_router/go_router.dart';

const String pathBase = "/purchases";
final List<RouteBase> purchasesRoutes = [
  GoRoute(
    path: '$pathBase/list',
    name: PurchasesPage.name,
    builder: (context, state) => PurchasesPage(),
  ),
  GoRoute(
    path: '$pathBase/costs',
    name: ProductCostsPage.name,
    builder: (context, state) => ProductCostsPage(),
  ),
];
