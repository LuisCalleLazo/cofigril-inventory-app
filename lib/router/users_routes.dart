import 'package:cofigril_app/pages/user/employees_page.dart';
import 'package:cofigril_app/pages/user/rols_page.dart';
import 'package:cofigril_app/pages/user/users_page.dart';
import 'package:go_router/go_router.dart';

const String pathBase = "/users";
final List<RouteBase> usersRoutes = [
  GoRoute(
    path: '$pathBase/list',
    name: UsersPage.name,
    builder: (context, state) => UsersPage(),
  ),
  GoRoute(
    path: '$pathBase/roles',
    name: RolsPage.name,
    builder: (context, state) => RolsPage(),
  ),
  GoRoute(
    path: '$pathBase/employees',
    name: EmployeesPage.name,
    builder: (context, state) => EmployeesPage(),
  ),
];
