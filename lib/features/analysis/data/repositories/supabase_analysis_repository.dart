// تحليل الأداء الحقيقي من تسليمات المستخدم في Supabase:
// قوة المواضيع والدقة ومتوسط المحاولات وسلسلة الأيام ونشاط
// 8 أسابيع، كلها محسوبة من submissions. بلا بيانات حقيقية
// نرجع لتقارير فريم Figma التجريبية.

import '../../../../core/supabase/user_stats.dart';
import '../../domain/entities/analysis_report.dart';
import '../../domain/repositories/analysis_repository.dart';
import 'mock_analysis_repository.dart';

/// مصدر تحليل أداء حقيقي مع احتياطي تجريبي.
class SupabaseAnalysisRepository implements AnalysisRepository {
  const SupabaseAnalysisRepository();

  @override
  Future<AnalysisReport> loadReport(AnalysisPeriod period) async {
    final stats = await loadUserStats();
    if (stats == null || !stats.hasData) {
      return const MockAnalysisRepository().loadReport(period);
    }
    // تصفية التسليمات حسب الفترة المختارة.
    final cutoff = switch (period) {
      AnalysisPeriod.week => DateTime.now().subtract(const Duration(days: 7)),
      AnalysisPeriod.month =>
        DateTime.now().subtract(const Duration(days: 30)),
      AnalysisPeriod.all => DateTime.fromMillisecondsSinceEpoch(0),
    };
    final rows =
        stats.rows.where((row) => row.createdAt.isAfter(cutoff)).toList();
    if (rows.isEmpty) {
      return const MockAnalysisRepository().loadReport(period);
    }
    final periodStats = UserStats(rows);
    final strength = periodStats.strengthByTopic;
    final topics = strength.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final attemptedProblems = rows
        .map((row) => row.problemId)
        .whereType<int>()
        .toSet()
        .length;
    final weakest = topics.isEmpty ? null : topics.last;
    final strongest = topics.isEmpty ? null : topics.first;
    return AnalysisReport(
      attemptsCount: rows.length,
      strongestTopic: strongest?.key ?? 'DP',
      strongestScore: strongest?.value ?? 0,
      // تقدير متوسط زمن الحل: ربع ساعة لكل تسليم مقبول تقريبًا.
      averageMinutes: 15,
      averageAttempts:
          attemptedProblems == 0 ? 0 : rows.length / attemptedProblems,
      acceptanceRate: periodStats.acceptanceRate,
      acceptanceDeltaPercent: 0,
      streakDays: stats.streakDays,
      activityLevels: stats.activityLevels56,
      topics: [
        for (final entry in topics.take(5))
          AnalysisTopic(name: entry.key, score: entry.value),
      ],
      summary: weakest == null || strongest == null
          ? 'كمّل تدريبك وهنبني لك خلاصة أدق من تسليماتك الجاية.'
          : 'أنت قوي في ${strongest.key}، وأكبر فرصة تحسين هي '
              '${weakest.key} — الخطة الجاية مركزة هناك.',
    );
  }
}
