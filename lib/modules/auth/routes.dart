import 'package:go_router/go_router.dart';
import 'pages/login_page.dart';

/// Public authentication routes, outside user and administrator shells.
final List<RouteBase> authRoutes = [
  GoRoute(path: '/auth/login', builder: (context, state) => const LoginPage()),
];
