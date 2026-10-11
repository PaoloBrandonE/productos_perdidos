import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../responsive/breakpoints.dart';
import 'navigation_item.dart';

/// Shared layout chrome only; no repositories, services or business rules.
class ResponsiveShell extends StatelessWidget {
  const ResponsiveShell({
    required this.title,
    required this.items,
    required this.child,
    super.key,
  });
  final String title;
  final List<NavigationItem> items;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final found = items.indexWhere(
      (item) => location == item.path || location.startsWith('${item.path}/'),
    );
    final selected = found < 0 ? 0 : found;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Breakpoints.classify(constraints.maxWidth);
        if (size == ScreenSize.mobile) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            drawer: Drawer(
              child: SafeArea(
                child: ListView(
                  children: [
                    ListTile(title: Text(title)),
                    for (final item in items)
                      ListTile(
                        leading: Icon(item.icon),
                        title: Text(item.label),
                        selected: item.path == items[selected].path,
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go(item.path);
                        },
                      ),
                  ],
                ),
              ),
            ),
            body: child,
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: Row(
            children: [
              NavigationRail(
                extended: size == ScreenSize.desktop,
                selectedIndex: selected,
                onDestinationSelected: (index) => context.go(items[index].path),
                destinations: [
                  for (final item in items)
                    NavigationRailDestination(
                      icon: Icon(item.icon),
                      label: Text(item.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: child),
            ],
          ),
        );
      },
    );
  }
}
