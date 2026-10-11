/// Public announcement projection, independent of administrative internals.
class CampusAnnouncement {
  const CampusAnnouncement({
    required this.title,
    required this.date,
    required this.description,
  });
  final String title;
  final DateTime date;
  final String description;
}
