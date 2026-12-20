// Learning-path repository contract: lessons from the database, and each user's
// progress saved under their name only (owner-only RLS).

import '../entities/learning_lesson.dart';

/// Source of the path lessons and the user's progress in them.
abstract class LearningRepository {
  /// All path lessons ordered by stage and by their order inside the stage.
  Future<List<LearningLesson>> getLessons();

  /// Identifiers of the lessons the current user has completed.
  Future<Set<String>> getCompletedSlugs();

  /// Saves a lesson completion with its interactive-question result.
  Future<void> markCompleted(String slug, {required bool correct});

  /// Saves completion of the hands-on practice inside a lesson, with the student's code.
  Future<void> markPracticeCompleted(String slug, {required String code});

  /// The programming language chosen in the user's profile, defaulting to C++.
  Future<ProgrammingLanguage> getPreferredLanguage();

  /// Saves the chosen programming language in the user's profile.
  Future<void> setPreferredLanguage(ProgrammingLanguage language);
}
