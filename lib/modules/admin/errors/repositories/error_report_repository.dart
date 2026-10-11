import '../models/error_report.dart';

/// Future error supervision boundary; no collection or transmission yet.
abstract interface class ErrorReportRepository {
  Future<List<ErrorReport>> list({bool? reviewed});
  Future<void> markReviewed(String id);
}
