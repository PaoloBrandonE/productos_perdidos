import 'package:flutter/material.dart';
import '../data/services/app_services.dart';
import 'package:go_router/go_router.dart';
import '../shared/theme/user_theme.dart';

/// Public navigation and page container only; no business rules.
class UserLayout extends StatelessWidget {
  const UserLayout({required this.child, super.key});
  final Widget child;
  static const destinations = [
    ('Inicio', '/user/home'),
    ('Explorar objetos', '/user/home?explore=true'),
    ('Historial', '/user/history'),
    ('Mis publicaciones', '/user/publications'),
  ];
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppServices.current?.auth ?? const AlwaysStoppedAnimation(0),
    builder: (context, _) => Theme(
      data: UserTheme.data,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= 1100;
          final location = GoRouterState.of(context).uri;
          const brand = FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.find_in_page_outlined,
                  color: UserTheme.navy,
                  size: 28,
                ),
                SizedBox(width: 10),
                Text(
                  'Campus Encuentra',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: UserTheme.navy,
                  ),
                ),
              ],
            ),
          );
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              toolbarHeight: 80,
              titleSpacing: desktop ? 32 : 8,
              title: brand,
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(height: 1, color: UserTheme.border),
              ),
              actions: desktop
                  ? [
                      for (final item in destinations)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: TextButton(
                            onPressed: () => context.go(item.$2),
                            child: Text(
                              item.$1,
                              style: TextStyle(
                                color: UserTheme.navy,
                                fontWeight: location.toString() == item.$2
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      TextButton(
                        onPressed: () => context.go(
                          AppServices.current?.auth.uid == null
                              ? '/auth/login'
                              : '/user/profile',
                        ),
                        child: Text(
                          AppServices.current?.auth.uid == null
                              ? 'Iniciar sesión'
                              : 'Mi perfil',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 32, 14),
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          onPressed: () =>
                              context.go('/user/publications?intent=create'),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Publicar objeto'),
                        ),
                      ),
                    ]
                  : [
                      IconButton(
                        tooltip: 'Publicar objeto',
                        onPressed: () =>
                            context.go('/user/publications?intent=create'),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                      const SizedBox(width: 8),
                    ],
            ),
            drawer: desktop
                ? null
                : Drawer(
                    backgroundColor: Colors.white,
                    child: SafeArea(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(12),
                            child: brand,
                          ),
                          const Divider(),
                          for (final item in destinations)
                            ListTile(
                              title: Text(item.$1),
                              onTap: () {
                                Navigator.pop(context);
                                context.go(item.$2);
                              },
                            ),
                          ListTile(
                            leading: const Icon(Icons.person_outline),
                            title: Text(
                              AppServices.current?.auth.uid == null
                                  ? 'Iniciar sesión'
                                  : 'Mi perfil',
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              context.go(
                                AppServices.current?.auth.uid == null
                                    ? '/auth/login'
                                    : '/user/profile',
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              context.go('/user/publications?intent=create');
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Publicar objeto'),
                          ),
                        ],
                      ),
                    ),
                  ),
            body: SafeArea(top: false, child: child),
          );
        },
      ),
    ),
  );
}
