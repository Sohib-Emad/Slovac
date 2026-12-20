// Real performance analysis from the user's submissions in Supabase:
// topic strength, accuracy, average attempts, day streak, and 8 weeks of
// activity, all computed from submissions. With no submissions yet the user sees
// real zeros and a summary encouraging them to start, and on network failure
// the error reaches the screen with a retry.

import '../../../../core/supabase/user_stats.dart';
import '../../domain/entities/analysis_report.dart';
import '../../domain/repositories/analysis_repository.dart';

/// Real performance-analysis source from Supabase only.
class SupabaseAnalysisRepository implements AnalysisRepository {
  const SupabaseAnalysisRepository();

  @override
  Future<AnalysisReport> loadReport(AnalysisPeriod period) async {
    final stats = await loadUserStats();
    if (stats == null) {
      throw StateError('لا توجد جلسة دخول');
    }
    // Filtering submissions by the chosen period.
    final cutoff = switch (period) {
      AnalysisPeriod.week => DateTime.now().subtract(const Duration(days: 7)),
      AnalysisPeriod.month => DateTime.now().subtract(const Duration(days: 30)),
      AnalysisPeriod.all => DateTime.fromMillisecondsSinceEpoch(0),
    };
    final rows =
        stats.rows.where((row) => row.createdAt.isAfter(cutoff)).toList();
    final periodStats = UserStats(rows);
    final strength = periodStats.strengthByTopic;
    final topics = strength.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final attemptedProblems =
        rows.map((row) => row.problemId).whereType<int>().toSet().length;
    final weakest = topics.isEmpty ? null : topics.last;
    final strongest = topics.isEmpty ? null : topics.first;
    return AnalysisReport(
      attemptsCount: rows.length,
      strongestTopic: strongest?.key ?? '—',
      strongestScore: strongest?.value ?? 0,
      // Average solve-time estimate: a quarter hour per submission, and zero with no
      // submissions so no fake number appears for a new user.
      averageMinutes: rows.isEmpty ? 0 : 15,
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
      summary: rows.isEmpty
          ? 'لسه مفيش تسليمات في الفترة دي — حل أول مسألة وهنبني '
              'لك تحليلًا حقيقيًا من أدائك.'
          : weakest == null || strongest == null
              ? 'كمّل تدريبك وهنبني لك خلاصة أدق من تسليماتك الجاية.'
              : 'أنت قوي في ${strongest.key}، وأكبر فرصة تحسين هي '
                  '${weakest.key} — الخطة الجاية مركزة هناك.',
    );
  }
}
