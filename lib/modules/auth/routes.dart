import 'package:go_router/go_router.dart';
import 'pages/login_page.dart';

/// Public authentication entry.
final List<RouteBase> authRoutes = [
  GoRoute(
    path: '/auth/login',
    builder: (context, state) =>
        LoginPage(next: state.uri.queryParameters['next']),
  ),
];
