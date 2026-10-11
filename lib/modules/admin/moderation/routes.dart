import 'package:go_router/go_router.dart';
import 'pages/moderation_page.dart';

/// Public integration surface. Add child routes here as the module grows.
final List<RouteBase> moderationRoutes = [
  GoRoute(
    path: '/admin/moderation',
    builder: (context, state) => const ModerationPage(),
  ),
];
