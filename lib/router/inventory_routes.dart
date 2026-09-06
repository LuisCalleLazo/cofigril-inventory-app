import 'package:cofigril_app/pages/inventory/machine_page.dart';
import 'package:cofigril_app/pages/inventory/subsidiaries_page.dart';
import 'package:cofigril_app/pages/inventory/warehouses_mov_page.dart';
import 'package:cofigril_app/pages/inventory/warehouses_page.dart';
import 'package:go_router/go_router.dart';

const String pathBase = "/inventory";
final List<RouteBase> inventoryRoutes = [
  GoRoute(
    path: '$pathBase/subsidiaries',
    name: SubsidiariesPage.name,
    builder: (context, state) => SubsidiariesPage(),
  ),
  GoRoute(
    path: '$pathBase/warehouses',
    name: WarehousesPage.name,
    builder: (context, state) => WarehousesPage(),
  ),
  GoRoute(
    path: '$pathBase/movements',
    name: WarehousesMovPage.name,
    builder: (context, state) => WarehousesMovPage(),
  ),
  GoRoute(
    path: '$pathBase/machines',
    name: MachinesPage.name,
    builder: (context, state) => MachinesPage(),
  ),
];
