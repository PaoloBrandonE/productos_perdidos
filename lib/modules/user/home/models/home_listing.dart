import '../../../../domain/models/publication.dart';

/// Home projection enriches the publication without changing its shared contract.
class HomeListing {
  const HomeListing({
    required this.publication,
    required this.place,
    required this.category,
    required this.imageAsset,
  });
  final Publication publication;
  final String place;
  final String category;
  final String imageAsset;
}

enum ListingDateFilter { any, week, month }

/// Combinable local filters, independent of widgets and data source.
class ListingFilter {
  const ListingFilter({
    this.query = '',
    this.kind,
    this.category,
    this.status,
    this.date = ListingDateFilter.any,
  });
  final String query;
  final PublicationKind? kind;
  final String? category;
  final PublicationStatus? status;
  final ListingDateFilter date;

  List<HomeListing> apply(List<HomeListing> listings, DateTime now) {
    final queryText = normalize(query.trim());
    return listings.where((listing) {
      final item = listing.publication;
      final text = normalize(
        '${item.title} ${item.description} ${listing.place}',
      );
      final cutoff = switch (date) {
        ListingDateFilter.any => null,
        ListingDateFilter.week => DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 6)),
        ListingDateFilter.month => DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 29)),
      };
      return (queryText.isEmpty || text.contains(queryText)) &&
          (kind == null || item.kind == kind) &&
          (category == null || listing.category == category) &&
          (status == null || item.status == status) &&
          (cutoff == null ||
              (!item.createdAt.isBefore(cutoff) &&
                  !item.createdAt.isAfter(now)));
    }).toList()..sort(
      (a, b) => b.publication.createdAt.compareTo(a.publication.createdAt),
    );
  }

  static String normalize(String text) {
    var result = text.toLowerCase();
    const replacements = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
    };
    replacements.forEach(
      (key, value) => result = result.replaceAll(key, value),
    );
    return result;
  }
}
