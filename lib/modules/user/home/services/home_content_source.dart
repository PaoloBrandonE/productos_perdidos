import '../models/home_listing.dart';
import '../models/campus_announcement.dart';

/// Replace with a repository-backed adapter once Supabase is integrated.
abstract interface class HomeContentSource {
  Future<List<HomeListing>> loadListings();
  Future<List<CampusAnnouncement>> loadAnnouncements();
}
