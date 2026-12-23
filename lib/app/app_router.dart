import 'package:go_router/go_router.dart';
import '../data/services/app_services.dart';
import 'access_policy.dart';
import '../layouts/user_layout.dart';
import '../layouts/admin_layout.dart';
import '../modules/user/routes.dart';
import '../modules/admin/routes.dart';
import '../modules/auth/routes.dart';
import '../shared/widgets/module_placeholder.dart';

/// Static integration point; registered modules extend their own route lists.
/// Role guards will be implemented with authentication in a later stage.
GoRouter createAppRouter({String initialLocation = '/user/home'}) => GoRouter(
  initialLocation: initialLocation,
  refreshListenable: AppServices.current?.auth,
  redirect: (context, state) => AppServices.current == null
      ? null
      : protectedRedirect(
          uri: state.uri,
          signedIn: AppServices.current!.auth.uid != null,
          admin: AppServices.current!.auth.isAdmin,
        ),
  routes: [
    GoRoute(path: '/', redirect: (context, state) => '/user/home'),
    ShellRoute(
      builder: (context, state, child) => UserLayout(child: child),
      routes: userRoutes,
    ),
    ShellRoute(
      builder: (context, state, child) => AdminLayout(child: child),
      routes: adminRoutes,
    ),
    ...authRoutes,
  ],
  errorBuilder: (context, state) =>
      const ModulePlaceholder(title: 'Ruta no encontrada'),
);

final appRouter = createAppRouter();
