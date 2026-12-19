// لوحة التدريب من بيانات المستخدم الحقيقية في Supabase:
// المحلول والدقة وأسرع حل وتوزيع المواضيع ونشاط الأسبوع كلها
// محسوبة من تسليماته، والجلسة الجاية من مهام خطته. المستخدم
// الجديد بلا تسليمات يرى أصفارًا حقيقية، وعند فشل الشبكة يصل
// الخطأ للشاشة مع إعادة محاولة — لا بيانات تجريبية أبدًا.

import '../../../../core/supabase/supabase_config.dart';
import '../../../../core/supabase/user_stats.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';

/// مصدر لوحة تدريب حقيقي من Supabase فقط.
class SupabaseDashboardRepository implements DashboardRepository {
  const SupabaseDashboardRepository();

  @override
  Future<DashboardSnapshot> loadSnapshot() async {
    final stats = await loadUserStats();
    if (stats == null) {
      // الشاشات الداخلية محمية بحارس المصادقة، فالوصول هنا بلا
      // جلسة يعني خطأ تحميل يُعرض مع إعادة محاولة.
      throw StateError('لا توجد جلسة دخول');
    }
    final solvedByTopic = stats.solvedByTopic;
    final strength = stats.strengthByTopic;
    // المواضيع مرتبة بالأكثر حلًا، وأول ثلاثة تُرسم دوائر متداخلة.
    final topics = solvedByTopic.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final now = DateTime.now();
    final weeklySubmissions = stats.rows
        .where(
          (row) => row.createdAt.isAfter(
            now.subtract(const Duration(days: 7)),
          ),
        )
        .length;
    final nextSession = await _nextSession();
    return DashboardSnapshot(
      solved: stats.solvedCount,
      solvedDeltaPercent: _solvedDeltaPercent(stats, now),
      accuracy: stats.acceptanceRate,
      accuracyDeltaPercent: _accuracyDeltaPercent(stats, now),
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
        // إكمال الدوائر الثلاث بمواضيع البداية بأصفار حقيقية إن
        // حلّ المستخدم في مواضيع أقل من ثلاثة.
        if (topics.length < 3)
          for (final name in ['DP', 'Graphs', 'Greedy'])
            if (!solvedByTopic.containsKey(name))
              TopicProgress(name: name, solvedCount: 0, percent: 0),
      ].take(3).toList(),
      nextSessionDescription: nextSession.description,
      nextSessionWhen: nextSession.when,
    );
  }

  /// نسبة تغيّر المسائل المحلولة: آخر 7 أيام مقابل الـ7 قبلها.
  int _solvedDeltaPercent(UserStats stats, DateTime now) {
    final current = _solvedBetween(
      stats,
      now.subtract(const Duration(days: 7)),
      now,
    );
    final previous = _solvedBetween(
      stats,
      now.subtract(const Duration(days: 14)),
      now.subtract(const Duration(days: 7)),
    );
    if (previous == 0) return 0;
    return ((current - previous) * 100 / previous).round();
  }

  /// عدد المسائل المختلفة المقبولة في فترة زمنية.
  int _solvedBetween(UserStats stats, DateTime from, DateTime to) => stats.rows
      .where(
        (row) =>
            row.accepted &&
            row.problemId != null &&
            row.createdAt.isAfter(from) &&
            !row.createdAt.isAfter(to),
      )
      .map((row) => row.problemId)
      .toSet()
      .length;

  /// فرق نسبة القبول بين آخر 7 أيام والـ7 قبلها بالنقاط المئوية.
  int _accuracyDeltaPercent(UserStats stats, DateTime now) {
    int rate(DateTime from, DateTime to) {
      final rows = stats.rows
          .where(
            (row) => row.createdAt.isAfter(from) && !row.createdAt.isAfter(to),
          )
          .toList();
      if (rows.isEmpty) return 0;
      return (rows.where((row) => row.accepted).length * 100 / rows.length)
          .round();
    }

    final current = rate(now.subtract(const Duration(days: 7)), now);
    final previous = rate(
      now.subtract(const Duration(days: 14)),
      now.subtract(const Duration(days: 7)),
    );
    if (previous == 0) return 0;
    return current - previous;
  }

  /// الجلسة الجاية من مهام خطة المستخدم: مهمة اليوم أولًا ثم أول
  /// مهمة قادمة، وإن لم توجد خطة بعد فدعوة لبدء أول جلسة.
  Future<({String description, String when})> _nextSession() async {
    final rows = await SupabaseConfig.client
        .from('training_tasks')
        .select('day_label, title, status')
        .eq('user_id', SupabaseConfig.currentUser!.id)
        .inFilter('status', ['today', 'upcoming'])
        .order('id')
        .limit(5);
    for (final row in rows) {
      if (row['status'] == 'today') {
        return (
          description: (row['title'] as String?) ?? 'جلسة تدريب اليوم',
          when: 'اليوم',
        );
      }
    }
    if (rows.isNotEmpty) {
      final row = rows.first;
      return (
        description: (row['title'] as String?) ?? 'جلسة تدريب قادمة',
        when: (row['day_label'] as String?) ?? 'قريبًا',
      );
    }
    return (
      description: 'ابدأ أول جلسة تدريب وحل أول مسألة بالشرح البصري',
      when: 'اليوم',
    );
  }
}
