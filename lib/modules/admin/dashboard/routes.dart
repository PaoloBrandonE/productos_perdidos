import 'package:go_router/go_router.dart';
import 'pages/dashboard_page.dart';

/// Public integration surface. Add child routes here as the module grows.
final List<RouteBase> dashboardRoutes = [
  GoRoute(
    path: '/admin/dashboard',
    builder: (context, state) => const DashboardPage(),
  ),
];
