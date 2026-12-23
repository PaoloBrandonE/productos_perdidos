import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_lost_found/app/app_router.dart';

/// Verifies registered module entry points without remote credentials.
void main() {
  const screens = {
    '/user/home': 'Publicaciones recientes',
    '/user/publications': 'Publicaciones',
    '/user/search': 'Publicaciones recientes',
    '/user/history': 'Historial',
    '/user/profile': 'Perfil',
    '/admin/dashboard': 'Dashboard',
    '/admin/moderation': 'Moderación',
    '/admin/statistics': 'Estadísticas',
    '/admin/announcements': 'Anuncios académicos',
    '/admin/errors': 'Supervisión de errores',
    '/auth/login': 'Autenticación',
  };
  for (final entry in screens.entries) {
    testWidgets('Route ${entry.key} renders its module', (tester) async {
      final router = createAppRouter(initialLocation: entry.key);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    });
  }
  testWidgets('Navigation opens history from public menu', (tester) async {
    final router = createAppRouter();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Historial'),
      ),
    );
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/user/history');
    expect(find.text('Historial'), findsWidgets);
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
  });
}
