import 'package:go_router/go_router.dart';
import '../../../data/services/app_services.dart';
import '../../../shared/widgets/module_placeholder.dart';
import 'pages/publications_page.dart';
import 'pages/publication_detail_page.dart';
import 'pages/publication_form_page.dart';

/// Module-owned integration supports the previous home intent query parameters.
final List<RouteBase> publicationsRoutes = [
  GoRoute(
    path: '/user/publications',
    redirect: (context, state) {
      if (state.uri.queryParameters['intent'] == 'create') {
        return Uri(
          path: '/user/publications/new',
          queryParameters: {
            if (state.uri.queryParameters['type'] != null)
              'type': state.uri.queryParameters['type']!,
          },
        ).toString();
      }
      final id = state.uri.queryParameters['object'];
      return id == null
          ? null
          : '/user/publications/${Uri.encodeComponent(id)}';
    },
    builder: (context, state) => const PublicationsPage(),
    routes: [
      GoRoute(
        path: 'new',
        builder: (context, state) => AppServices.current == null
            ? const ModulePlaceholder(title: 'Publicaciones')
            : PublicationFormPage(type: state.uri.queryParameters['type']),
      ),
      GoRoute(
        path: ':id',
        builder: (context, state) => AppServices.current == null
            ? const ModulePlaceholder(title: 'Publicaciones')
            : PublicationDetailPage(id: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (context, state) =>
                PublicationFormPage(id: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  ),
];
