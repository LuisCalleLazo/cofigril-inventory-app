import 'package:cofigril_app/pages/organizations/customers_page.dart';
import 'package:cofigril_app/pages/organizations/suppliers_page.dart';
import 'package:go_router/go_router.dart';

const String pathBase = "/organizations";
final List<RouteBase> organizationsRoutes = [
  GoRoute(
    path: '$pathBase/customers',
    name: CustomersPage.name,
    builder: (context, state) => CustomersPage(),
  ),
  GoRoute(
    path: '$pathBase/suppliers',
    name: SuppliersPage.name,
    builder: (context, state) => SuppliersPage(),
  ),
];
