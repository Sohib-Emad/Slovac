import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';

/// بيانات تجريبية إلى حين ربط الخادم.
class MockDashboardRepository implements DashboardRepository {
  const MockDashboardRepository();
  @override
  Future<DashboardSnapshot> loadSnapshot() async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return const DashboardSnapshot(
      solved: 147,
      accuracy: 68,
      fastestSeconds: 9,
      weeklyHours: 8.5,
      activity: [0.34, 0.58, 0.86, 0.66, 0.28, 0.60, 0.36],
      topics: [
        TopicProgress('Graphs', 63),
        TopicProgress('DP', 41),
        TopicProgress('Greedy', 78),
        TopicProgress('Math', 54),
      ],
      attempts: [
        RecentAttempt('أقصر طريقين', 'CF 1000E', 'Graphs', 'WA', 'منذ ساعة'),
        RecentAttempt('تقسيم المصفوفة', 'CF 1741C', 'Prefix Sum', 'AC', 'أمس'),
        RecentAttempt('أقل وقت للوصول', 'CF 20C', 'Dijkstra', 'AC', 'الأحد'),
      ],
    );
  }
}
