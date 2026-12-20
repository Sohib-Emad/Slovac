// Training-plan data contract; the presentation layer depends on it instead of being tied to storage
// or the server, so the mock implementation can later be replaced by a real service.

import '../entities/training_data.dart';

/// Training-plan data source: fetches the week plan and its statistics in one go.
abstract interface class TrainingRepository {
  /// Fetches the trainee's current training-plan data.
  Future<TrainingPlanData> loadPlan();

  /// Marks the session on [day] with task [task] as completed and saves that.
  Future<void> completeSession({
    required String day,
    required String task,
  });
}
