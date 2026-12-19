// عقد بيانات خطة التدريب؛ تعتمد عليه طبقة العرض بدل ربطها بالتخزين
// أو بالخادم، فيمكن استبدال التنفيذ التجريبي بخدمة حقيقية لاحقًا.

import '../entities/training_data.dart';

/// مصدر بيانات خطة التدريب: يجلب خطة الأسبوع وإحصاءاتها دفعة واحدة.
abstract interface class TrainingRepository {
  /// يجلب بيانات خطة التدريب الحالية للمتدرب.
  Future<TrainingPlanData> loadPlan();

  /// يعلّم جلسة [day] ذات المهمة [task] كمُنجزة ويحفظ ذلك.
  Future<void> completeSession({
    required String day,
    required String task,
  });
}
