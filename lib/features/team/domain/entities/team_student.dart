// Team-member entity as shown in the "Team and coach" screen table in Figma:
// name, week-plan completion percentage, the topic they lag in, and last activity, with avatar
// and progress-bar colors so the row matches the frame without color logic in the UI.

import 'package:equatable/equatable.dart';
import 'dart:ui' show Color;

/// Member progress-bar color in the table, reflecting their state relative to the plan.
enum TeamProgressTone {
  /// Normal progress in lime.
  lime,

  /// Progress needing follow-up in lavender.
  lavender,

  /// Clear lag in amber.
  amber,
}

/// One training-team member and their progress data visible to the coach.
class TeamStudent extends Equatable {
  const TeamStudent({
    required this.name,
    required this.progress,
    required this.lateTopic,
    required this.lastActivity,
    required this.avatarColor,
    required this.progressTone,
  });

  /// Member name as shown in the "Student" column.
  final String name;

  /// Week-plan completion ratio between 0 and 1, shown as a number and a bar.
  final double progress;

  /// Topic the member lags in, or null if they lag in nothing,
  /// so a dash "—" appears as in the frame.
  final String? lateTopic;

  /// Last activity in short Arabic form, e.g. "Today" or "Two days ago".
  final String lastActivity;

  /// Circular avatar background color (lime or lavender as in the frame).
  final Color avatarColor;

  /// Progress-bar color according to the member's state.
  final TeamProgressTone progressTone;

  /// Is the member lagging in some topic?
  bool get isLate => lateTopic != null;

  @override
  List<Object?> get props => [
        name,
        progress,
        lateTopic,
        lastActivity,
        avatarColor,
        progressTone,
      ];
}
