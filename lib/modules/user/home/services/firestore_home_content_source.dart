import '../../../../data/services/app_services.dart';
import '../models/home_listing.dart';
import '../models/campus_announcement.dart';
import 'home_content_source.dart';

/// Home projection of public Firestore queries, bounded for the MVP.
class FirestoreHomeContentSource implements HomeContentSource {
  FirestoreHomeContentSource(this.services);
  final AppServices services;
  @override
  Future<List<HomeListing>> loadListings() async =>
      (await services.publications.search())
          .map(
            (item) => HomeListing(
              publication: item,
              place: item.place,
              category: item.category,
              imageAsset: '',
            ),
          )
          .toList();
  @override
  Future<List<CampusAnnouncement>> loadAnnouncements() async {
    final notices = await services.admin.announcements(publicOnly: true);
    return notices
        .map(
          (notice) => CampusAnnouncement(
            title: notice.title,
            date: notice.publishedAt,
            description: notice.body,
          ),
        )
        .toList();
  }
}
