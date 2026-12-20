// Computing the trainee's real statistics from the submissions table in Supabase.
//
// Used by both the Dashboard and Analysis screens so calculations are not
// duplicated, and every number here is derived from the user's own submissions
// only (RLS guarantees nobody sees anyone else's submissions).

import 'supabase_config.dart';

/// One submission as the app reads it from the database.
class SubmissionRow {
  const SubmissionRow({
    required this.problemId,
    required this.topic,
    required this.verdict,
    required this.runtimeMs,
    required this.createdAt,
  });

  /// The problem's ID in the problems table.
  final int? problemId;

  /// The problem's topic (DP / Graphs...) or empty if unknown.
  final String topic;

  /// The judge verdict: AC, WA, TLE...
  final String verdict;

  /// Execution time in milliseconds, if recorded.
  final int? runtimeMs;

  /// Submission time.
  final DateTime createdAt;

  /// Whether this submission was accepted.
  bool get accepted => verdict == 'AC';
}

/// Aggregated statistics from the user's submissions.
class UserStats {
  const UserStats(this.rows);

  /// All of the user's submissions, ordered newest to oldest.
  final List<SubmissionRow> rows;

  /// Whether there are any submissions at all. Without them, screens show a
  /// real empty state with zeros, not demo numbers.
  bool get hasData => rows.isNotEmpty;

  /// Number of distinct problems solved (AC at least once).
  int get solvedCount => rows
      .where((row) => row.accepted && row.problemId != null)
      .map((row) => row.problemId)
      .toSet()
      .length;

  /// Acceptance rate across all submissions.
  int get acceptanceRate => rows.isEmpty
      ? 0
      : (rows.where((row) => row.accepted).length * 100 / rows.length).round();

  /// Fastest accepted solve time, in seconds.
  double get fastestSeconds {
    final times = rows
        .where((row) => row.accepted && row.runtimeMs != null)
        .map((row) => row.runtimeMs!)
        .toList();
    if (times.isEmpty) return 0;
    times.sort();
    return times.first / 1000;
  }

  /// Number of solved problems per topic.
  Map<String, int> get solvedByTopic {
    final seen = <String, Set<int>>{};
    for (final row in rows) {
      if (row.accepted && row.problemId != null && row.topic.isNotEmpty) {
        seen.putIfAbsent(row.topic, () => {}).add(row.problemId!);
      }
    }
    return {for (final entry in seen.entries) entry.key: entry.value.length};
  }

  /// Topic strength: acceptance rate among its submissions (0-100).
  Map<String, int> get strengthByTopic {
    final total = <String, int>{};
    final accepted = <String, int>{};
    for (final row in rows) {
      if (row.topic.isEmpty) continue;
      total[row.topic] = (total[row.topic] ?? 0) + 1;
      if (row.accepted) {
        accepted[row.topic] = (accepted[row.topic] ?? 0) + 1;
      }
    }
    return {
      for (final entry in total.entries)
        entry.key: ((accepted[entry.key] ?? 0) * 100 / entry.value).round(),
    };
  }

  /// Activity over the last 6 days as 0-1 ratios (submissions per day divided
  /// by the busiest day), for the performance-analysis card bars in Dashboard.
  List<double> get lastSixDaysActivity {
    final counts = List<int>.filled(6, 0);
    final today = DateTime.now();
    for (final row in rows) {
      final age = DateTime(today.year, today.month, today.day)
          .difference(
            DateTime(
              row.createdAt.year,
              row.createdAt.month,
              row.createdAt.day,
            ),
          )
          .inDays;
      if (age >= 0 && age < 6) counts[5 - age]++;
    }
    final max = counts.fold(0, (a, b) => a > b ? a : b);
    if (max == 0) return List.filled(6, 0);
    return [for (final count in counts) count / max];
  }

  /// Activity levels for the last 8 weeks (56 days), from 0 to 3, for the dot grid.
  List<int> get activityLevels56 {
    final counts = List<int>.filled(56, 0);
    final today = DateTime.now();
    for (final row in rows) {
      final age = DateTime(today.year, today.month, today.day)
          .difference(
            DateTime(
              row.createdAt.year,
              row.createdAt.month,
              row.createdAt.day,
            ),
          )
          .inDays;
      if (age >= 0 && age < 56) counts[55 - age]++;
    }
    return [
      for (final count in counts)
        count == 0 ? 0 : (count == 1 ? 1 : (count <= 3 ? 2 : 3)),
    ];
  }

  /// Consecutive training-day streak up to today or yesterday.
  int get streakDays {
    final days = rows
        .map(
          (row) => DateTime(
            row.createdAt.year,
            row.createdAt.month,
            row.createdAt.day,
          ),
        )
        .toSet();
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}

/// Fetches the current user's submissions with each problem's topic.
/// Returns null only when signed out, and throws on network failure so
/// screens show an error state with retry instead of any
/// demo data.
Future<UserStats?> loadUserStats() async {
  if (!SupabaseConfig.isSignedIn) return null;
  {
    final client = SupabaseConfig.client;
    final submissions = await client
        .from('submissions')
        .select('problem_id, verdict, runtime_ms, created_at')
        .eq('user_id', SupabaseConfig.currentUser!.id)
        .order('created_at', ascending: false)
        .limit(500);
    final problems = await client.from('problems').select('id, topic');
    final topicById = <int, String>{
      for (final problem in problems)
        (problem['id'] as num).toInt(): (problem['topic'] as String?) ?? '',
    };
    return UserStats([
      for (final row in submissions)
        SubmissionRow(
          problemId: (row['problem_id'] as num?)?.toInt(),
          topic: topicById[(row['problem_id'] as num?)?.toInt()] ?? '',
          verdict: (row['verdict'] as String?) ?? '',
          runtimeMs: (row['runtime_ms'] as num?)?.toInt(),
          createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
              DateTime.now(),
        ),
    ]);
  }
}
