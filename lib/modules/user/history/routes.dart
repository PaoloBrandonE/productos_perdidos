import 'package:go_router/go_router.dart';
import '../publications/publications.dart';

/// History consumes the publications module's public interface.
final List<RouteBase> historyRoutes = [
  GoRoute(
    path: '/user/history',
    builder: (context, state) => const PublicationHistory(),
  ),
];
