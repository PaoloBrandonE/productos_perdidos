/// Aggregate counts used by the statistics module, without database coupling.
class PublicationStatistics {
  const PublicationStatistics({
    required this.total,
    required this.pending,
    required this.resolved,
  });
  final int total;
  final int pending;
  final int resolved;
}
