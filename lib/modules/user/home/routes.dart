import 'package:go_router/go_router.dart';
import 'pages/home_page.dart';

/// Public routes: exploration reuses the home search and results section.
final List<RouteBase> homeRoutes = [
  GoRoute(
    path: '/user/home',
    builder: (context, state) =>
        HomePage(explore: state.uri.queryParameters['explore'] == 'true'),
  ),
];
