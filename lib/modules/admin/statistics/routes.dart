import 'package:go_router/go_router.dart';
import 'pages/statistics_page.dart';

/// Public integration surface. Add child routes here as the module grows.
final List<RouteBase> statisticsRoutes = [
  GoRoute(
    path: '/admin/statistics',
    builder: (context, state) => const StatisticsPage(),
  ),
];
