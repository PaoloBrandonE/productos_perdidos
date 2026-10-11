import 'package:go_router/go_router.dart';
import 'pages/history_page.dart';

/// Public integration surface. Add child routes here as the module grows.
final List<RouteBase> historyRoutes = [
  GoRoute(
    path: '/user/history',
    builder: (context, state) => const HistoryPage(),
  ),
];
