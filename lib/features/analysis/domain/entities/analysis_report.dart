// Data entities for the performance-analysis screen (Analysis).
//
// These classes describe the shape of the report the screen draws as in the Figma frame
// "05 Analysis — Miron Amgad": four small statistic cards, a last-8-weeks activity
// grid, topic-strength bars, and the black summary banner.
// The report is built for a time period the trainee chooses (week, month, or all),
// and the "month" period's numbers are the frame's own numbers.

import 'package:equatable/equatable.dart';

/// The time period the analysis report is computed for.
enum AnalysisPeriod {
  /// The last week.
  week,

  /// The last month, the default period whose numbers are the Figma frame numbers.
  month,

  /// All the trainee's attempts since training began.
  all,
}

/// The trainee's strength in one topic as shown in the "Your strength by topic" bars.
class AnalysisTopic extends Equatable {
  const AnalysisTopic({required this.name, required this.score});

  /// Topic name in English as commonly used in ICPC problems.
  final String name;

  /// Topic mastery percentage from zero to one hundred; it is the bar length and its displayed percentage.
  final int score;

  @override
  List<Object?> get props => [name, score];
}

/// The full performance-analysis report for one period, feeding all the screen cards.
class AnalysisReport extends Equatable {
  const AnalysisReport({
    required this.attemptsCount,
    required this.strongestTopic,
    required this.strongestScore,
    required this.averageMinutes,
    required this.averageAttempts,
    required this.acceptanceRate,
    required this.acceptanceDeltaPercent,
    required this.streakDays,
    required this.activityLevels,
    required this.topics,
    required this.summary,
    this.submissionsCount = 0,
  });

  /// Number of attempts the report is built on, shown in the screen description
  /// in the form "Report based on the last 42 attempts".
  final int attemptsCount;

  /// Name of the trainee's strongest topic, the value of the "Strongest topic" card.
  final String strongestTopic;

  /// Strongest topic's mastery percentage, shown in the card's lime badge.
  final int? strongestScore;

  /// Average recorded race time per attempt in minutes, shown in
  /// "24m" format; null when no race attempt is recorded in the period,
  /// so the card shows a dash instead of an invented average.
  final int? averageMinutes;

  /// Average number of attempts per problem (e.g. 1.8).
  final double averageAttempts;

  /// Solution acceptance rate as a percentage, the value of the "Acceptance rate" card.
  final int acceptanceRate;

  /// Acceptance change versus the previous equal period, in percentage
  /// points; null when either period has no submissions.
  final int? acceptanceDeltaPercent;

  /// Length of the continuous training-day streak, shown in a "12-day streak" pill.
  final int streakDays;

  /// Last-8-weeks activity levels for the dot grid: 56 values (8 weeks by
  /// 7 days), each between zero and three; the higher the level, the stronger the lavender
  /// dot color. Order is week by week from oldest to newest.
  final List<int> activityLevels;

  /// Strength of the five topics in the order their bars appear in the frame.
  final List<AnalysisTopic> topics;

  /// Summary text in the black banner at the bottom of the screen.
  final String summary;

  /// Judge submissions in the period, behind the acceptance numbers;
  /// race-only activity must not render as a measured 0% acceptance.
  final int submissionsCount;

  @override
  List<Object?> get props => [
        attemptsCount,
        strongestTopic,
        strongestScore,
        averageMinutes,
        averageAttempts,
        acceptanceRate,
        acceptanceDeltaPercent,
        streakDays,
        activityLevels,
        topics,
        summary,
        submissionsCount,
      ];
}
