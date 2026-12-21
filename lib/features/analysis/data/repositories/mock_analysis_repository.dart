// Mock data repository for the performance-analysis report.
//
// Returns a report for each time period (week, month, or all), and the "month" period's
// numbers are the same as the Figma frame "05 Analysis — Miron Amgad" so the
// screen matches the design by default, while the other two periods' numbers
// differ realistically so the period selector actually works.
// The real attempts source will replace this class later with the same contract.

import '../../domain/entities/analysis_report.dart';
import '../../domain/repositories/analysis_repository.dart';

/// Mock implementation of the [AnalysisRepository] contract with fixed reports per period.
class MockAnalysisRepository implements AnalysisRepository {
  const MockAnalysisRepository();

  @override
  Future<AnalysisReport> loadReport(AnalysisPeriod period) async {
    // Short delay simulating report-computation time, so the loading state
    // appears on screen as it will with the real data source.
    await Future<void>.delayed(const Duration(milliseconds: 180));

    // The last-8-weeks activity grid and the day streak are fixed whatever the report
    // period, because they describe a fixed time window, not the report period itself.
    // Levels run from zero (no training) to three (intensive training), intensifying
    // gradually in the more recent weeks, as befits a continuous streak.
    const activityLevels = <int>[
      0, 1, 0, 1, 2, 0, 1, // The oldest week
      1, 0, 2, 1, 0, 2, 1,
      1, 2, 1, 2, 3, 1, 0,
      2, 1, 3, 2, 1, 2, 2,
      1, 3, 2, 2, 3, 1, 2,
      2, 3, 1, 3, 2, 3, 2,
      3, 2, 3, 2, 3, 3, 1,
      2, 3, 3, 3, 2, 3, 3, // The current week
    ];

    return switch (period) {
      // Week report: fewer attempts and slightly more recent numbers than the month.
      AnalysisPeriod.week => const AnalysisReport(
          attemptsCount: 14,
          submissionsCount: 14,
          strongestTopic: 'DP',
          strongestScore: 82,
          averageMinutes: 27,
          averageAttempts: 2.1,
          acceptanceRate: 64,
          acceptanceDeltaPercent: 3,
          streakDays: 12,
          activityLevels: activityLevels,
          topics: [
            AnalysisTopic(name: 'DP', score: 82),
            AnalysisTopic(name: 'Greedy', score: 71),
            AnalysisTopic(name: 'Graphs', score: 54),
            AnalysisTopic(name: 'Math', score: 43),
            AnalysisTopic(name: 'Strings', score: 35),
          ],
          summary:
              'أسبوعك الأخير ثابت في DP، وGraphs لسه أبطأ موضوع عندك — خصوصاً BFS على الشبكات. الخطة الجاية مركزة هناك',
        ),
      // Month report: the Figma frame numbers literally, and it is the default view.
      AnalysisPeriod.month => const AnalysisReport(
          attemptsCount: 42,
          submissionsCount: 42,
          strongestTopic: 'DP',
          strongestScore: 86,
          averageMinutes: 24,
          averageAttempts: 1.8,
          acceptanceRate: 68,
          acceptanceDeltaPercent: 6,
          streakDays: 12,
          activityLevels: activityLevels,
          topics: [
            AnalysisTopic(name: 'DP', score: 86),
            AnalysisTopic(name: 'Greedy', score: 74),
            AnalysisTopic(name: 'Graphs', score: 58),
            AnalysisTopic(name: 'Math', score: 46),
            AnalysisTopic(name: 'Strings', score: 38),
          ],
          summary:
              'أنت قوي في DP، وأكبر فرصة تحسين هي Graphs — خصوصاً BFS على الشبكات. الخطة الجاية مركزة هناك',
        ),
      // All-attempts report: a wider picture with calmer numbers than the month's.
      AnalysisPeriod.all => const AnalysisReport(
          attemptsCount: 186,
          submissionsCount: 186,
          strongestTopic: 'DP',
          strongestScore: 84,
          averageMinutes: 26,
          averageAttempts: 1.9,
          acceptanceRate: 66,
          acceptanceDeltaPercent: 4,
          streakDays: 12,
          activityLevels: activityLevels,
          topics: [
            AnalysisTopic(name: 'DP', score: 84),
            AnalysisTopic(name: 'Greedy', score: 72),
            AnalysisTopic(name: 'Graphs', score: 56),
            AnalysisTopic(name: 'Math', score: 45),
            AnalysisTopic(name: 'Strings', score: 37),
          ],
          summary:
              'من أول ما بدأت وأنت قوي في DP، وأكبر فرصة تحسين هي Graphs — خصوصاً BFS على الشبكات. الخطة الجاية مركزة هناك',
        ),
    };
  }
}
