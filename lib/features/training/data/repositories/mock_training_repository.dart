// مستودع تجريبي لخطة التدريب يعيد بيانات ثابتة مطابقة لفريم Figma
// «08 Training — Haneen»، حتى تُبنى الشاشة وتُختبر قبل ربط خادم حقيقي.

import '../../domain/entities/training_data.dart';
import '../../domain/repositories/training_repository.dart';

/// تنفيذ تجريبي يعيد خطة أسبوع ثابتة بنفس جلسات وأرقام فريم Figma.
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

  /// التنفيذ التجريبي لا يحفظ شيئًا؛ الإكمال يظهر في الواجهة فقط.
  @override
  Future<void> completeSession({
    required String day,
    required String task,
  }) async {}
}
