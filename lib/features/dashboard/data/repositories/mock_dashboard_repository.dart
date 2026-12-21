// Mock data repository for the training dashboard.
//
// Returns the same numbers as the Figma frame "04 Dashboard — Miron Amgad" so the
// screen matches the design during development, until the real server is connected,
// which will replace this class without changing the screen or the Cubit.

import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';

/// Mock implementation of the [DashboardRepository] contract with fixed data from the Figma frame.
class MockDashboardRepository implements DashboardRepository {
  const MockDashboardRepository();

  @override
  Future<DashboardSnapshot> loadSnapshot() async {
    // Short delay simulating network data-fetch time, so the loading state
    // appears on screen as it will with the real server.
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return const DashboardSnapshot(
      // The huge number in the tall card and the lime growth badge beside it.
      solved: 128,
      solvedDeltaPercent: 12,
      // The two top-right cards: accuracy with the improvement badge, and fastest solve in seconds.
      accuracy: 78,
      accuracyDeltaPercent: 10,
      fastestSeconds: 0.42,
      // The black card's two numbers: solving strength, and the week's training minutes (7h 15m).
      solutionStrength: 85,
      submissionsCount: 164,
      raceSolvedCount: 9,
      weeklyMinutes: 7 * 60 + 15,
      // The six weekly-activity columns; the tallest (1.0) is lime and the next is lavender.
      activity: [0.42, 0.60, 0.50, 0.74, 1.0, 0.84],
      // The three overlapping circles in order: DP large lavender, then Graphs
      // medium black, then Greedy small lime. The first two topics' percentages
      // appear in the two progress bars below the card (DP 45% and Graphs 30%).
      topics: [
        TopicProgress(name: 'DP', solvedCount: 64, percent: 45),
        TopicProgress(name: 'Graphs', solvedCount: 41, percent: 30),
        TopicProgress(name: 'Greedy', solvedCount: 23, percent: 25),
      ],
      // Text of the lime banner at the bottom of the screen and the session time in the white pill.
      nextSessionDescription:
          'محاكاة مسابقة — 5 مسائل في ساعتين، تركيز على DP وGraphs',
      nextSessionWhen: 'اليوم 7 مساءً',
    );
  }
}
