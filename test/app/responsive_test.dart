import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_lost_found/app/app_router.dart';
import 'package:campus_lost_found/config/firebase_config.dart';
import 'package:campus_lost_found/shared/responsive/breakpoints.dart';

/// Verifies exact breakpoints and public/admin navigation at representative widths.
void main() {
  test('Screen boundaries and missing configuration', () {
    expect(Breakpoints.classify(599), ScreenSize.mobile);
    expect(Breakpoints.classify(600), ScreenSize.tablet);
    expect(Breakpoints.classify(1023), ScreenSize.tablet);
    expect(Breakpoints.classify(1024), ScreenSize.desktop);
    expect(FirebaseConfig.options.projectId, 'objetos-perdidos-a8668');
  });
  for (final path in ['/user/home', '/admin/dashboard']) {
    for (final width in [360.0, 599.0, 600.0, 800.0, 1023.0, 1024.0, 1440.0]) {
      testWidgets('$path adapts at $width', (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final router = createAppRouter(initialLocation: path);
        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();
        if (path.startsWith('/user')) {
          expect(find.byType(NavigationRail), findsNothing);
          if (width < 1100) {
            await tester.tap(find.byTooltip('Open navigation menu'));
            await tester.pumpAndSettle();
            expect(find.byType(Drawer), findsOneWidget);
            await tester.tap(
              find.descendant(
                of: find.byType(Drawer),
                matching: find.text('Inicio'),
              ),
            );
            await tester.pumpAndSettle();
          }
          final grid = tester.widget<GridView>(find.byType(GridView));
          final delegate =
              grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
          expect(
            delegate.crossAxisCount,
            width < 600
                ? 1
                : width < 1024
                ? 2
                : width >= 1200
                ? 4
                : 3,
          );
          await tester.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -2500),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        } else if (width < 600) {
          await tester.tap(find.byTooltip('Open navigation menu'));
          await tester.pumpAndSettle();
          expect(find.byType(Drawer), findsOneWidget);
        } else {
          final rail = tester.widget<NavigationRail>(
            find.byType(NavigationRail),
          );
          expect(rail.extended, width >= 1024);
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        router.dispose();
      });
    }
  }
}
