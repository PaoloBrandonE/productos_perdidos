import 'package:go_router/go_router.dart';
import 'pages/announcements_page.dart';

/// Public integration surface. Add child routes here as the module grows.
final List<RouteBase> announcementsRoutes = [
  GoRoute(
    path: '/admin/announcements',
    builder: (context, state) => const AnnouncementsPage(),
  ),
];
