// Real performance analysis from the user's submissions and ghost-race
// attempts in Supabase: topic strength, accuracy, average attempts, day
// streak, and 8 weeks of activity. With no activity yet the user sees an
// honest empty state and a summary encouraging them to start, and on
// network failure the error reaches the screen with a retry.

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
    final raceRows = stats.raceAttempts
        .where((row) => row.createdAt.isAfter(cutoff))
        .toList();
    final periodStats = UserStats(rows, raceAttempts: raceRows);
    final strength = periodStats.strengthByTopic;
    final topics = strength.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final attemptedProblems =
        rows.map((row) => row.problemId).whereType<int>().toSet().length;
    final weakest = topics.isEmpty ? null : topics.last;
    final strongest = topics.isEmpty ? null : topics.first;
    // Real average recorded race time per attempt; thinking time on
    // submissions is not measured, so it is never estimated.
    final averageMinutes = raceRows.isEmpty
        ? null
        : (raceRows.fold(0, (sum, row) => sum + row.seconds) /
                raceRows.length /
                60)
            .round();
    return AnalysisReport(
      attemptsCount: rows.length + raceRows.length,
      strongestTopic: strongest?.key ?? '—',
      strongestScore: strongest?.value,
      averageMinutes: averageMinutes,
      averageAttempts:
          attemptedProblems == 0 ? 0 : rows.length / attemptedProblems,
      acceptanceRate: periodStats.acceptanceRate,
      submissionsCount: rows.length,
      acceptanceDeltaPercent: _acceptanceDelta(stats, period, cutoff),
      streakDays: stats.streakDays,
      activityLevels: stats.activityLevels56,
      topics: [
        for (final entry in topics.take(5))
          AnalysisTopic(name: entry.key, score: entry.value),
      ],
      summary: rows.isEmpty && raceRows.isEmpty
          ? 'لسه مفيش محاولات في الفترة دي — حل أول مسألة أو العب '
              'أول سباق وهنبني لك تحليلًا حقيقيًا من أدائك.'
          : weakest == null || strongest == null
              ? 'كمّل تدريبك وهنبني لك خلاصة أدق من تسليماتك الجاية.'
              : 'أنت قوي في ${strongest.key}، وأكبر فرصة تحسين هي '
                  '${weakest.key} — الخطة الجاية مركزة هناك.',
    );
  }

  /// Acceptance-rate change versus the previous equal-length period, in
  /// percentage points. Null for the all-time period or when either
  /// period has no submissions, so no fake delta badge is shown.
  int? _acceptanceDelta(
      UserStats stats, AnalysisPeriod period, DateTime cutoff) {
    if (period == AnalysisPeriod.all) return null;
    final span = DateTime.now().difference(cutoff);
    final previousStart = cutoff.subtract(span);
    int? rate(DateTime from, DateTime to) {
      final rows = stats.rows
          .where(
            (row) => row.createdAt.isAfter(from) && !row.createdAt.isAfter(to),
          )
          .toList();
      if (rows.isEmpty) return null;
      return (rows.where((row) => row.accepted).length * 100 / rows.length)
          .round();
    }

    final current = rate(cutoff, DateTime.now());
    final previous = rate(previousStart, cutoff);
    if (current == null || previous == null) return null;
    return current - previous;
  }
}
