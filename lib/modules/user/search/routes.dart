import 'package:go_router/go_router.dart';

/// Search uses the functional public home filters rather than a duplicate screen.
final List<RouteBase> searchRoutes = [
  GoRoute(
    path: '/user/search',
    redirect: (context, state) => '/user/home?explore=true',
  ),
];
