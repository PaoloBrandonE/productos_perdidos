import 'package:go_router/go_router.dart';
import 'pages/errors_page.dart';

/// Public integration surface. Add child routes here as the module grows.
final List<RouteBase> errorsRoutes = [
  GoRoute(
    path: '/admin/errors',
    builder: (context, state) => const ErrorsPage(),
  ),
];
