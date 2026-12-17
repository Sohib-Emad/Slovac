// عقد إعداد المتدرّب؛ تعتمد عليه طبقة العرض بدل ربطها بالتخزين أو بالخادم.

import '../entities/training_plan.dart';

/// عملية الإعداد تعيد خطة أولية ويمكن استبدال التنفيذ التجريبي بخادم لاحقًا.
abstract class OnboardingRepository {
  Future<TrainingPlan> createFirstPlan({
    required String handle,
    required String level,
    required int weeklyHours,
    required List<String> topics,
  });
}
