import '../models/dashboard_summary.dart';

/// Future read-only dashboard data boundary.
abstract interface class DashboardRepository {
  Future<DashboardSummary> loadSummary();
}
