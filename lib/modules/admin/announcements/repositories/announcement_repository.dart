import '../models/announcement.dart';

/// Future announcement persistence boundary; no database calls yet.
abstract interface class AnnouncementRepository {
  Future<List<Announcement>> list();
  Future<void> save(Announcement announcement);
  Future<void> delete(String id);
}
