// لوحة التدريب من بيانات المستخدم الحقيقية في Supabase:
// المحلول والدقة وأسرع حل وتوزيع المواضيع ونشاط الأسبوع كلها
// محسوبة من تسليماته. بلا جلسة أو بلا تسليمات أو عند فشل
// الشبكة نرجع لأرقام فريم Figma التجريبية حتى يبقى العرض كاملًا.

import '../../../../core/supabase/user_stats.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';
import 'mock_dashboard_repository.dart';

/// مصدر لوحة تدريب حقيقي مع احتياطي تجريبي.
class SupabaseDashboardRepository implements DashboardRepository {
  const SupabaseDashboardRepository();

  @override
  Future<DashboardSnapshot> loadSnapshot() async {
    final stats = await loadUserStats();
    if (stats == null || !stats.hasData) {
      return const MockDashboardRepository().loadSnapshot();
    }
    final solvedByTopic = stats.solvedByTopic;
    final strength = stats.strengthByTopic;
    // المواضيع مرتبة بالأكثر حلًا، وأول ثلاثة تُرسم دوائر متداخلة.
    final topics = solvedByTopic.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final weeklySubmissions = stats.rows
        .where(
          (row) => row.createdAt
              .isAfter(DateTime.now().subtract(const Duration(days: 7))),
        )
        .length;
    return DashboardSnapshot(
      solved: stats.solvedCount,
      solvedDeltaPercent: 0,
      accuracy: stats.acceptanceRate,
      accuracyDeltaPercent: 0,
      fastestSeconds: stats.fastestSeconds,
      solutionStrength: stats.acceptanceRate,
      // تقدير دقائق الأسبوع: ربع ساعة لكل تسليم في آخر 7 أيام.
      weeklyMinutes: weeklySubmissions * 15,
      activity: stats.lastSixDaysActivity,
      topics: [
        for (final entry in topics.take(3))
          TopicProgress(
            name: entry.key,
            solvedCount: entry.value,
            percent: strength[entry.key] ?? 0,
          ),
        // إكمال الدوائر الثلاث إن حلّ المستخدم في مواضيع أقل.
        if (topics.length < 3)
          for (final name in ['DP', 'Graphs', 'Greedy'])
            if (!solvedByTopic.containsKey(name))
              TopicProgress(name: name, solvedCount: 0, percent: 0),
      ].take(3).toList(),
      nextSessionDescription:
          'محاكاة مسابقة — 5 مسائل في ساعتين، تركيز على أضعف مواضيعك',
      nextSessionWhen: 'اليوم 7 مساءً',
    );
  }
}
