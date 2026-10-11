import 'package:go_router/go_router.dart';
import 'pages/profile_page.dart';

/// Public integration surface. Add child routes here as the module grows.
final List<RouteBase> profileRoutes = [
  GoRoute(
    path: '/user/profile',
    builder: (context, state) => const ProfilePage(),
  ),
];
