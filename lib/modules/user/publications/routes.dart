import 'package:go_router/go_router.dart';
import 'pages/publications_page.dart';

/// Public integration surface. Add child routes here as the module grows.
final List<RouteBase> publicationsRoutes = [
  GoRoute(
    path: '/user/publications',
    builder: (context, state) => const PublicationsPage(),
  ),
];
