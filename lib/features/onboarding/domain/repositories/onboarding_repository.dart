// Trainee-setup contract; the presentation layer depends on it instead of being tied to storage or
// the server, so the mock implementation can later be replaced by a real service.

import '../entities/training_plan.dart';

/// The setup operation returns an initial plan from the chosen handle, level, and hours.
abstract interface class OnboardingRepository {
  /// The handle already saved on the user's profile, or null when none
  /// is saved yet, so returning users do not retype it every visit.
  Future<String?> loadSavedHandle();

  /// Creates the trainee's first plan from their choices on the setup screen.
  Future<TrainingPlan> createFirstPlan({
    required String handle,
    required String level,
    required int weeklyHours,
  });
}
