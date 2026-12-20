// Mock training-plan repository returning fixed data matching the Figma frame
// "08 Training — Haneen", so the screen is built and tested before connecting a real server.

import '../../domain/entities/training_data.dart';
import '../../domain/repositories/training_repository.dart';

/// Mock implementation returning a fixed week plan with the same sessions and numbers as the Figma frame.
class MockTrainingRepository implements TrainingRepository {
  const MockTrainingRepository();

  @override
  Future<TrainingPlanData> loadPlan() async => const TrainingPlanData(
        weekLabel: 'أسبوع 4',
        sessions: [
          TrainingSession(
            day: 'السبت',
            task: 'شرح بصري + 3 مسائل — DP',
            status: TrainingSessionStatus.done,
          ),
          TrainingSession(
            day: 'الأحد',
            task: 'على الشبكات Graphs — BFS',
            status: TrainingSessionStatus.done,
          ),
          TrainingSession(
            day: 'الاثنين',
            task: 'سباق شبح — 5 مسائل',
            status: TrainingSessionStatus.today,
          ),
          TrainingSession(
            day: 'الأربعاء',
            task: 'مراجعة أخطاء — Greedy',
            status: TrainingSessionStatus.upcoming,
          ),
          TrainingSession(
            day: 'الجمعة',
            task: 'محاكاة مسابقة — ساعتين',
            status: TrainingSessionStatus.upcoming,
          ),
        ],
        commitmentPercent: 82,
        commitmentDeltaPercent: 9,
        hoursDone: 6.5,
        hoursGoal: 8,
        focusTopic: 'Graphs',
        focusProgress: 0.5,
      );

  /// The mock implementation saves nothing; completion appears in the UI only.
  @override
  Future<void> completeSession({
    required String day,
    required String task,
  }) async {}
}
