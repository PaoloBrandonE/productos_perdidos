import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_lost_found/app/app_router.dart';
import 'package:campus_lost_found/domain/models/publication.dart';
import 'package:campus_lost_found/modules/user/home/models/home_listing.dart';
import 'package:campus_lost_found/modules/user/home/services/demo_home_content_source.dart';
import 'package:campus_lost_found/modules/user/home/widgets/publication_card.dart';

void main() {
  final now = DateTime(2026, 10, 10, 12);
  test('Search covers titles, descriptions, places and accents', () async {
    final listings = await DemoHomeContentSource(now: now).loadListings();
    for (final query in ['audifonos', 'DIAdema', 'ingenieria']) {
      expect(
        ListingFilter(query: query).apply(listings, now).single.publication.id,
        'demo-headphones',
      );
    }
  });
  test('All filters combine and recent range excludes older records', () async {
    final listings = await DemoHomeContentSource(now: now).loadListings();
    expect(
      const ListingFilter(
        kind: PublicationKind.lost,
        category: 'Tecnología',
        status: PublicationStatus.approved,
        date: ListingDateFilter.week,
      ).apply(listings, now),
      isEmpty,
    );
    expect(
      const ListingFilter(
        kind: PublicationKind.found,
        category: 'Accesorios',
        status: PublicationStatus.resolved,
        date: ListingDateFilter.week,
      ).apply(listings, now).single.publication.id,
      'demo-bottle',
    );
    expect(
      const ListingFilter(
        date: ListingDateFilter.week,
      ).apply(listings, now).length,
      3,
    );
    expect(
      const ListingFilter(
        date: ListingDateFilter.month,
      ).apply(listings, now).length,
      4,
    );
  });
  testWidgets('Search filters rendered cards and reset restores results', (
    tester,
  ) async {
    final router = createAppRouter();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.byType(PublicationCard), findsNWidgets(4));
    await tester.enterText(find.byKey(const Key('home-search')), 'biblioteca');
    await tester.pumpAndSettle();
    expect(find.byType(PublicationCard), findsOneWidget);
    await tester.enterText(find.byKey(const Key('home-search')), 'no-existe');
    await tester.pumpAndSettle();
    expect(find.byType(PublicationCard), findsNothing);
    await tester.ensureVisible(find.text('Limpiar filtros'));
    await tester.tap(find.text('Limpiar filtros'));
    await tester.pumpAndSettle();
    expect(find.byType(PublicationCard), findsNWidgets(4));
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
  });
  for (final item in [
    ('Perdí un objeto', 'lost'),
    ('Encontré un objeto', 'found'),
  ]) {
    testWidgets('${item.$1} preserves publication intent', (tester) async {
      final router = createAppRouter();
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      await tester.tap(find.text(item.$1));
      await tester.pumpAndSettle();
      final uri = router.routeInformationProvider.value.uri;
      expect(uri.path, '/user/publications');
      expect(uri.queryParameters['type'], item.$2);
      expect(uri.queryParameters['intent'], 'create');
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    });
  }
  testWidgets('Card passes the selected object to publications route', (
    tester,
  ) async {
    final router = createAppRouter();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ver detalles').first);
    await tester.tap(find.text('Ver detalles').first);
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.queryParameters['object'],
      'demo-backpack',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
  });
  testWidgets('Announcement opens readable content', (tester) async {
    final router = createAppRouter();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    final title = find.text('Jornada de bienvenida universitaria');
    await tester.ensureVisible(title);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('Este evento es ficticio'), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
  });
}
