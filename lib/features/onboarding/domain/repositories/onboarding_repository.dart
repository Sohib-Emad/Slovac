// عقد إعداد المتدرب؛ تعتمد عليه طبقة العرض بدل ربطها بالتخزين أو
// بالخادم، فيمكن استبدال التنفيذ التجريبي بخدمة حقيقية لاحقًا.

import '../entities/training_plan.dart';

/// عملية الإعداد تعيد خطة أولية من الهاندل والمستوى والساعات المختارة.
abstract interface class OnboardingRepository {
  /// ينشئ الخطة الأولى للمتدرب من اختياراته في شاشة الإعداد.
  Future<TrainingPlan> createFirstPlan({
    required String handle,
    required String level,
    required int weeklyHours,
  });
}
