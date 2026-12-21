// Data entities for the training dashboard (Dashboard).
//
// These classes describe only the shape of data the "Look at your training" screen needs,
// as in the Figma frame "04 Dashboard — Miron Amgad", with no display or
// data-fetching logic; the repository fills them and the screen draws them.

/// Snapshot summarizing the trainee's training at one moment: the top cards' numbers,
/// the distribution of solved problems across topics, weekly activity, and the next session.
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.solved,
    required this.solvedDeltaPercent,
    required this.accuracy,
    required this.accuracyDeltaPercent,
    required this.fastestSeconds,
    required this.solutionStrength,
    required this.weeklyMinutes,
    required this.activity,
    required this.topics,
    required this.nextSessionDescription,
    required this.nextSessionWhen,
    this.hasData = true,
    this.submissionsCount = 0,
    this.raceSolvedCount = 0,
  });

  /// Total solved problems, the huge number in the tall white card.
  final int solved;

  /// Growth percentage of solved problems compared with the previous period, shown in a lime
  /// badge beside the huge number; null when there is no previous
  /// period to compare against, so no fake delta is shown.
  final int? solvedDeltaPercent;

  /// Solution accuracy as a percentage, shown in the "Accuracy" card.
  final int accuracy;

  /// Accuracy improvement percentage compared with the previous period, shown in a "+10%" badge.
  final int? accuracyDeltaPercent;

  /// Fastest solve time in seconds (may be fractional, e.g. 0.42), shown in the
  /// "Fastest solve" card in "0.42s" format.
  final double fastestSeconds;

  /// Solving strength as a percentage, the first white number in the black
  /// "Performance analysis" card.
  final int solutionStrength;

  /// Current week's training minutes, shown in "7h 15m" format in the black card.
  final int weeklyMinutes;

  /// Activity of the last six weekdays as ratios between zero and one, drawn by the
  /// screen as columns in the black card; the tallest column is lime and the next lavender.
  final List<double> activity;

  /// Distribution of solved problems across the main topics; the first three topics
  /// are drawn as overlapping circles, and the first two topics have progress bars below the card.
  final List<TopicProgress> topics;

  /// Description of the next training session in the lime banner at the bottom of the screen.
  final String nextSessionDescription;

  /// Next session time as it appears in the white pill inside the banner.
  final String nextSessionWhen;

  /// Whether the user has any real activity yet; false renders honest
  /// empty states instead of measured-looking zeros.
  final bool hasData;

  /// Number of judge submissions behind the accuracy numbers.
  final int submissionsCount;

  /// Distinct problems solved inside ghost races.
  final int raceSolvedCount;
}

/// Trainee's progress in one topic (such as DP or Graphs).
class TopicProgress {
  const TopicProgress({
    required this.name,
    required this.solvedCount,
    required this.percent,
  });

  /// Topic name in English as commonly used in ICPC problems.
  final String name;

  /// Number of problems solved in this topic, shown inside the colored circle.
  final int solvedCount;

  /// Topic mastery percentage, used in the progress bar below the problems card.
  final int percent;
}
