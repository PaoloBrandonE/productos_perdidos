import 'package:go_router/go_router.dart';
import 'pages/search_page.dart';

/// Public integration surface. Add child routes here as the module grows.
final List<RouteBase> searchRoutes = [
  GoRoute(
    path: '/user/search',
    builder: (context, state) => const SearchPage(),
  ),
];
