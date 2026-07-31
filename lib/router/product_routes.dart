import 'package:cofigril_app/pages/product/price_product_page.dart';
import 'package:cofigril_app/pages/product/products_page.dart';
import 'package:cofigril_app/pages/product/unit_measure_page.dart';
import 'package:go_router/go_router.dart';

const String pathBase = "/products";
final List<RouteBase> productsRoutes = [
  GoRoute(
    path: '$pathBase/list',
    name: ProductsPage.name,
    builder: (context, state) => ProductsPage(),
  ),
  GoRoute(
    path: '$pathBase/prices',
    name: PriceProductPage.name,
    builder: (context, state) => PriceProductPage(),
  ),
  GoRoute(
    path: '$pathBase/unit-measures',
    name: UnitMeasurePage.name,
    builder: (context, state) => UnitMeasurePage(),
  ),
];
