import '../entities/dashboard_snapshot.dart';

/// عقد مصدر بيانات لوحة التدريب.
abstract class DashboardRepository {
  Future<DashboardSnapshot> loadSnapshot();
}
