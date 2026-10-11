import '../models/publication_statistics.dart';

/// Future aggregate query contract; implementations belong in data.
abstract interface class StatisticsRepository {
  Future<PublicationStatistics> summarize({
    required DateTime from,
    required DateTime until,
  });
}
