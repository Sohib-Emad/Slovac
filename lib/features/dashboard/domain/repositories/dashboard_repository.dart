// Contract for the training-dashboard data source.
//
// The screen and the Cubit deal only with this interface, so they do not know whether the
// data is mock or coming from a real server later.

import '../entities/dashboard_snapshot.dart';

/// Training-dashboard data source: fetches the trainee's current summary snapshot.
abstract class DashboardRepository {
  /// Fetches the training summary snapshot (numbers, topics, and next session).
  Future<DashboardSnapshot> loadSnapshot();
}
