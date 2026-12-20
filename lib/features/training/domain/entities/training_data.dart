// Training-plan entities: the week's sessions and adherence/focus statistics.
// These entities are independent of display shape, filled by the data layer (mock
// currently) for the screen to show as in the Figma frame "08 Training".

import 'package:equatable/equatable.dart';

/// Status of one training session within the plan week.
enum TrainingSessionStatus {
  /// Completed session, shown with a "Done" pill.
  done,

  /// Today's session, highlighted with a light background and a lime "Today" pill.
  today,

  /// Upcoming session whose time has not come, shown with a "Next" pill.
  upcoming,
}

/// One training session in the week plan: the day, task description, and status.
class TrainingSession extends Equatable {
  const TrainingSession({
    required this.day,
    required this.task,
    required this.status,
  });

  /// Day name in Arabic, e.g. "Saturday".
  final String day;

  /// Task description, e.g. "Visual explanation + 3 problems — DP".
  final String task;

  /// Session status: completed, today, or upcoming.
  final TrainingSessionStatus status;

  @override
  List<Object?> get props => [day, task, status];
}

/// Full training-plan data as the screen shows it: the week's sessions
/// and adherence statistics, week hours, and focus topic.
class TrainingPlanData extends Equatable {
  const TrainingPlanData({
    required this.weekLabel,
    required this.sessions,
    required this.commitmentPercent,
    required this.commitmentDeltaPercent,
    required this.hoursDone,
    required this.hoursGoal,
    required this.focusTopic,
    required this.focusProgress,
  });

  /// Current week label, e.g. "Week 4".
  final String weekLabel;

  /// Week sessions ordered from first day to last day.
  final List<TrainingSession> sessions;

  /// Plan adherence percentage (0-100).
  final int commitmentPercent;

  /// Amount adherence improved over last week, in percentage points.
  final int commitmentDeltaPercent;

  /// Training hours completed this week.
  final double hoursDone;

  /// Training-hours goal for this week.
  final double hoursGoal;

  /// Current focus topic, the trainee's weakest topic.
  final String focusTopic;

  /// Focus-topic mastery progress between 0 and 1, drawn as a violet bar.
  final double focusProgress;

  @override
  List<Object?> get props => [
        weekLabel,
        sessions,
        commitmentPercent,
        commitmentDeltaPercent,
        hoursDone,
        hoursGoal,
        focusTopic,
        focusProgress,
      ];
}
