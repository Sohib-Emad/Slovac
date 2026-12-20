// Data model for a single problem in the training problem list.
//
// This file only defines the shape of the data: it knows nothing about its source (mock
// data now or an API later) or how it is displayed on screen. The fields
// match the problem-table columns in the real Figma frame: the problem's name,
// its code, topic, level, and the user's status with it.

import 'package:equatable/equatable.dart';

/// The user's status with the problem, as shown in the "Status" column of the Figma table.
///
/// The values are all the possible states in the sample: accepted [accepted], or
/// attempts without an acceptance yet [attempted], or the latest attempt was wrong
/// [wrongAnswer], or it exceeded the time limit [timeLimit], or it has not been attempted yet
/// [notTried].
enum ProblemStatus {
  /// The solution is accepted, shown with a lime badge reading AC and the solve time.
  accepted,

  /// The user tried but is not accepted yet, shown with a lavender badge with the attempt count.
  attempted,

  /// The latest attempt gave a wrong answer, shown with a pink badge reading WA.
  wrongAnswer,

  /// The latest attempt exceeded the time limit, shown with a yellow badge reading TLE.
  timeLimit,

  /// The user has not attempted the problem yet, shown with a gray "Not started" badge.
  notTried,
}

/// A single training problem with all the data needed for its row in the problems table.
///
/// The class is immutable: all its fields are final, and any future change is made
/// by creating a new copy rather than modifying the current one. It extends [Equatable] so
/// problems are compared by their field values, not by object identity in memory, which is what
/// state management needs to detect actual changes.
class Problem extends Equatable {
  /// Creates a problem with all its fields; every field is required so no row lacks data.
  const Problem({
    required this.id,
    required this.title,
    required this.topic,
    required this.rating,
    required this.acceptance,
    required this.status,
    this.code = '',
    this.level = '',
    this.statusDetail = '',
  });

  /// A stable, unique identifier for the problem, used as a key for navigation or fetching.
  final String id;

  /// The problem's Arabic name, as shown in the "Problem" column.
  final String title;

  /// The problem's topic in English (such as Graphs or DP), as in the "Topic" column.
  final String topic;

  /// The problem's numeric difficulty on the rating scale (such as 1500), as in Figma.
  final int rating;

  /// The acceptance rate of solutions to the problem as a percentage, an integer from 0 to 100.
  final int acceptance;

  /// The user's current status with the problem, for showing its badge in the "Status" column.
  final ProblemStatus status;

  /// The problem's code at its source, such as 1730C, as in the "Code" column.
  final String code;

  /// The problem's level in Arabic: easy, medium, or hard, as in the "Level" column.
  final String level;

  /// The status badge text ready for display, such as "AC · 0.42s" or "Two attempts".
  final String statusDetail;

  /// The list of fields on which equality between two problems is based.
  ///
  /// It includes every field, so any difference in any field makes the two problems different.
  @override
  List<Object?> get props =>
      [id, title, topic, rating, acceptance, status, code, level, statusDetail];
}
