// Entity for the first plan resulting from trainee setup, independent of how it is displayed.
// The plan is three weeks as in the black card in the Figma frame "07 Onboarding".

import 'package:equatable/equatable.dart';

/// One week in the first plan: its title and a description of its tasks.
class PlanWeek extends Equatable {
  const PlanWeek({required this.title, required this.detail});

  /// Week title, e.g. "Week 1".
  final String title;

  /// Description of the week's tasks, e.g. "DP basics with visual explanation — 6 problems".
  final String detail;

  @override
  List<Object?> get props => [title, detail];
}

/// Summary of the first plan the repository created from the trainee's choices.
class TrainingPlan extends Equatable {
  const TrainingPlan({
    required this.handle,
    required this.level,
    required this.weeklyHours,
    required this.weeks,
  });

  /// The trainee's Codeforces username after stripping the @ sign.
  final String handle;

  /// Chosen level: beginner, intermediate, or advanced.
  final String level;

  /// Chosen weekly training hours.
  final int weeklyHours;

  /// First-plan weeks ordered from first to third.
  final List<PlanWeek> weeks;

  @override
  List<Object?> get props => [handle, level, weeklyHours, weeks];
}
