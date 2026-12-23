import 'package:flutter/material.dart';
import '../../../../data/services/app_services.dart';
import '../services/firestore_home_content_source.dart';
import 'package:go_router/go_router.dart';
import '../../../../domain/models/publication.dart';
import '../../../../shared/theme/user_theme.dart';
import '../models/home_listing.dart';
import '../models/campus_announcement.dart';
import '../services/home_content_source.dart';
import '../services/demo_home_content_source.dart';
import '../widgets/hero_section.dart';
import '../widgets/search_filters.dart';
import '../widgets/publication_card.dart';
import '../widgets/announcements_section.dart';
import '../widgets/home_footer.dart';

/// Home composition and local UI state; content comes from an injectable source.
class HomePage extends StatefulWidget {
  const HomePage({this.source, this.explore = false, super.key});
  final HomeContentSource? source;
  final bool explore;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final search = TextEditingController();
  final scroll = ScrollController();
  final searchSectionKey = GlobalKey();
  List<HomeListing> listings = [];
  List<CampusAnnouncement> announcements = [];
  PublicationKind? kind;
  String? category;
  PublicationStatus? status;
  ListingDateFilter date = ListingDateFilter.any;
  bool loading = true;
  bool failed = false;
  int resetVersion = 0;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final source =
          widget.source ??
          (AppServices.current == null
              ? DemoHomeContentSource()
              : FirestoreHomeContentSource(AppServices.current!));
      final items = await source.loadListings();
      final news = await source.loadAnnouncements();
      if (!mounted) return;
      setState(() {
        listings = items;
        announcements = news;
        loading = false;
      });
      if (widget.explore) scrollToResults();
    } catch (_) {
      AppServices.current?.report('publications-load-failed');
      if (mounted) {
        setState(() {
          loading = false;
          failed = true;
        });
      }
    }
  }

  @override
  void didUpdateWidget(HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.explore && !oldWidget.explore) scrollToResults();
  }

  void scrollToResults() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = searchSectionKey.currentContext;
      if (mounted && target != null) Scrollable.ensureVisible(target);
    });
  }

  void reset() => setState(() {
    search.clear();
    kind = null;
    category = null;
    status = null;
    date = ListingDateFilter.any;
    resetVersion++;
  });
  void publish(String type) =>
      context.go('/user/publications?intent=create&type=$type');

  void details(HomeListing listing) =>
      context.go('/user/publications?object=${listing.publication.id}');
  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = ListingFilter(
      query: search.text,
      kind: kind,
      category: category,
      status: status,
      date: date,
    ).apply(listings, DateTime.now());
    final categories = listings.map((item) => item.category).toSet().toList()
      ..sort();
    return SingleChildScrollView(
      controller: scroll,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 600 ? 20 : 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 52),
                HeroSection(
                  onLost: () => publish('lost'),
                  onFound: () => publish('found'),
                ),
                SizedBox(key: searchSectionKey, height: 32),
                SearchFilters(
                  key: ValueKey(resetVersion),
                  controller: search,
                  kind: kind,
                  category: category,
                  status: status,
                  date: date,
                  categories: categories,
                  onQuery: (_) => setState(() {}),
                  onKind: (value) => setState(() => kind = value),
                  onCategory: (value) => setState(() => category = value),
                  onStatus: (value) => setState(() => status = value),
                  onDate: (value) =>
                      setState(() => date = value ?? ListingDateFilter.any),
                  onReset: reset,
                ),
                const SizedBox(height: 36),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Publicaciones recientes',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w600,
                        color: UserTheme.navy,
                      ),
                    ),
                    Text(
                      '${filtered.length} objetos',
                      style: const TextStyle(
                        fontSize: 13,
                        color: UserTheme.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (widget.source == null && AppServices.current == null)
                  const Text(
                    'Vista de demostración · Objetos y anuncios ficticios',
                    style: TextStyle(fontSize: 12, color: UserTheme.muted),
                  ),
                if (AppServices.current != null)
                  TextButton.icon(
                    onPressed: loading ? null : load,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Actualizar publicaciones (últimas 60)'),
                  ),
                const SizedBox(height: 20),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (failed)
                  Column(
                    children: [
                      const Text('No pudimos cargar las publicaciones.'),
                      TextButton(
                        onPressed: load,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  )
                else if (filtered.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: UserTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 32,
                          color: UserTheme.muted,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'No encontramos objetos con estos filtros.',
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: reset,
                          child: const Text('Ver todos los objetos'),
                        ),
                      ],
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final viewport = MediaQuery.sizeOf(context).width;
                      final columns = viewport < 600
                          ? 1
                          : viewport < 1024
                          ? 2
                          : constraints.maxWidth >= 1120
                          ? 4
                          : 3;
                      final width =
                          (constraints.maxWidth - (columns - 1) * 20) / columns;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filtered.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                          mainAxisExtent: width < 260 ? 490 : 460,
                        ),
                        itemBuilder: (context, index) => PublicationCard(
                          listing: filtered[index],
                          onDetails: () => details(filtered[index]),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 44),
                AnnouncementsSection(announcements: announcements),
                const SizedBox(height: 44),
                const HomeFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
