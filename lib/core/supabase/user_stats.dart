// Computing the trainee's real statistics from their submissions and
// ghost-race attempts in Supabase.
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

/// One ghost-race problem attempt as the app reads it from the database.
/// Race solves are self-reported against the local ghost simulation, so
/// they count toward activity and attempts but never toward the judge
/// acceptance rate or fastest runtime.
class RaceAttemptRow {
  const RaceAttemptRow({
    required this.problemCode,
    required this.topic,
    required this.solved,
    required this.seconds,
    required this.createdAt,
  });

  /// The problem's code (race attempts store the code, not the row id).
  final String problemCode;

  /// The problem's topic, looked up by code, or empty if unknown.
  final String topic;

  /// Whether the player solved it during the race.
  final bool solved;

  /// Human time spent on it in the race, in seconds.
  final int seconds;

  /// When the race finished and the attempt was recorded.
  final DateTime createdAt;
}

/// Aggregated statistics from the user's submissions and race attempts.
class UserStats {
  const UserStats(this.rows, {this.raceAttempts = const []});

  /// All of the user's submissions, ordered newest to oldest.
  final List<SubmissionRow> rows;

  /// All of the user's recorded ghost-race attempts, newest first.
  final List<RaceAttemptRow> raceAttempts;

  /// Whether there is any real activity at all. Without it, screens show
  /// an honest empty state instead of misleading measured-looking zeros.
  bool get hasData => rows.isNotEmpty || raceAttempts.isNotEmpty;

  /// Total attempts across submissions and races.
  int get attemptsCount => rows.length + raceAttempts.length;

  /// Distinct problems solved inside ghost races.
  int get raceSolvedCount => raceAttempts
      .where((row) => row.solved)
      .map((row) => row.problemCode)
      .toSet()
      .length;

  /// Solve strength: distinct solved problems over distinct attempted
  /// problems (submissions only), so it is a real metric distinct from
  /// the per-submission acceptance rate. Null with no submissions.
  int? get solveStrength {
    final attempted = rows
        .where((row) => row.problemId != null)
        .map((row) => row.problemId)
        .toSet();
    if (attempted.isEmpty) return null;
    return (solvedCount * 100 / attempted.length).round();
  }

  /// Real race time in the last seven days, in whole minutes.
  int get weeklyRaceMinutes {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final seconds = raceAttempts
        .where((row) => row.createdAt.isAfter(cutoff))
        .fold(0, (sum, row) => sum + row.seconds);
    return seconds ~/ 60;
  }

  /// Every activity timestamp (submissions and races) for streak and
  /// activity charts, so a race-only day still counts as training.
  List<DateTime> get _activityTimes => [
        for (final row in rows) row.createdAt,
        for (final row in raceAttempts) row.createdAt,
      ];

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
  double get fastestSeconds => fastestSecondsOrNull ?? 0;

  /// Fastest accepted solve time, or null when no accepted submission
  /// has a recorded runtime, so screens can show an honest dash
  /// instead of a fake 0.00s.
  double? get fastestSecondsOrNull {
    final times = rows
        .where((row) => row.accepted && row.runtimeMs != null)
        .map((row) => row.runtimeMs!)
        .toList();
    if (times.isEmpty) return null;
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
    for (final at in _activityTimes) {
      final age = DateTime(today.year, today.month, today.day)
          .difference(DateTime(at.year, at.month, at.day))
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
    for (final at in _activityTimes) {
      final age = DateTime(today.year, today.month, today.day)
          .difference(DateTime(at.year, at.month, at.day))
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
    final days =
        _activityTimes.map((at) => DateTime(at.year, at.month, at.day)).toSet();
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

/// Fetches the current user's submissions and ghost-race attempts,
/// each with its problem's topic.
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
    final problems = await client.from('problems').select('id, code, topic');
    final topicById = <int, String>{
      for (final problem in problems)
        (problem['id'] as num).toInt(): (problem['topic'] as String?) ?? '',
    };
    final topicByCode = <String, String>{
      for (final problem in problems)
        (problem['code'] as String? ?? ''): (problem['topic'] as String?) ?? '',
    };
    // Race attempts are owner-readable under RLS; they join the stats
    // for activity/attempts, kept separate from judge submissions.
    final raceAttempts = await client
        .from('race_attempts')
        .select('problem_code, solved, seconds, created_at')
        .eq('user_id', SupabaseConfig.currentUser!.id)
        .order('created_at', ascending: false)
        .limit(500);
    return UserStats(
      [
        for (final row in submissions)
          SubmissionRow(
            problemId: (row['problem_id'] as num?)?.toInt(),
            topic: topicById[(row['problem_id'] as num?)?.toInt()] ?? '',
            verdict: (row['verdict'] as String?) ?? '',
            runtimeMs: (row['runtime_ms'] as num?)?.toInt(),
            createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
                DateTime.now(),
          ),
      ],
      raceAttempts: [
        for (final row in raceAttempts)
          RaceAttemptRow(
            problemCode: (row['problem_code'] as String?) ?? '',
            topic: topicByCode[(row['problem_code'] as String?) ?? ''] ?? '',
            solved: row['solved'] == true,
            seconds: (row['seconds'] as num?)?.toInt() ?? 0,
            createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
                DateTime.now(),
          ),
      ],
    );
  }
}
