/// Dashboard view summary, independent of other modules' internal models.
class DashboardSummary {
  const DashboardSummary({
    required this.pendingPublications,
    required this.openErrors,
    required this.activeAnnouncements,
  });
  final int pendingPublications;
  final int openErrors;
  final int activeAnnouncements;
}
