// Training dashboard from the user's real data in Supabase:
// solved count, accuracy, fastest solve, topic distribution, and weekly activity are all
// computed from their submissions, and the next session comes from their plan tasks. A new user
// with no submissions sees real zeros, and on network failure the error reaches
// the screen with a retry — never mock data.

import '../../../../core/supabase/supabase_config.dart';
import '../../../../core/supabase/user_stats.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';

/// Real training-dashboard source from Supabase only.
class SupabaseDashboardRepository implements DashboardRepository {
  const SupabaseDashboardRepository();

  @override
  Future<DashboardSnapshot> loadSnapshot() async {
    final stats = await loadUserStats();
    if (stats == null) {
      // Internal screens are protected by the auth guard, so reaching here without a
      // session means a load error shown with a retry.
      throw StateError('لا توجد جلسة دخول');
    }
    final solvedByTopic = stats.solvedByTopic;
    final strength = stats.strengthByTopic;
    // Topics ordered by most solved, and the first three are drawn as overlapping circles.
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
      // Weekly-minutes estimate: a quarter hour for each submission in the last 7 days.
      weeklyMinutes: weeklySubmissions * 15,
      activity: stats.lastSixDaysActivity,
      topics: [
        for (final entry in topics.take(3))
          TopicProgress(
            name: entry.key,
            solvedCount: entry.value,
            percent: strength[entry.key] ?? 0,
          ),
        // Completing the three circles with starter topics at real zeros if
        // the user has solved in fewer than three topics.
        if (topics.length < 3)
          for (final name in ['DP', 'Graphs', 'Greedy'])
            if (!solvedByTopic.containsKey(name))
              TopicProgress(name: name, solvedCount: 0, percent: 0),
      ].take(3).toList(),
      nextSessionDescription: nextSession.description,
      nextSessionWhen: nextSession.when,
    );
  }

  /// Percentage change in solved problems: the last 7 days versus the 7 before them.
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

  /// Number of distinct accepted problems in a time period.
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

  /// Difference in acceptance rate between the last 7 days and the 7 before them, in percentage points.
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

  /// The next session from the user's plan tasks: today's task first, then the first
  /// upcoming task, and if there is no plan yet, an invitation to start the first session.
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
