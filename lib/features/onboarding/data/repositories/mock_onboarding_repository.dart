// مستودع تجريبي لإعداد المتدرب يعيد خطة أولى ثابتة الأسابيع مطابقة
// للكارت الأسود في فريم Figma «07 Onboarding — Haneen».

import '../../domain/entities/training_plan.dart';
import '../../domain/repositories/onboarding_repository.dart';

/// يحاكي إنشاء الخطة دون اتصال بخادم، مع تأخير قصير لإظهار حالة الإرسال.
class MockOnboardingRepository implements OnboardingRepository {
  const MockOnboardingRepository();

  /// أسابيع الخطة الأولى كما تظهر في فريم Figma حرفيًا.
  static const weeks = <PlanWeek>[
    PlanWeek(title: 'أسبوع 1', detail: 'أساسيات DP بالشرح البصري — 6 مسائل'),
    PlanWeek(title: 'أسبوع 2', detail: 'Graphs و BFS — 5 مسائل + سباق شبح'),
    PlanWeek(title: 'أسبوع 3', detail: 'محاكاة مسابقة كاملة وتقرير أداء'),
  ];

  @override
  Future<TrainingPlan> createFirstPlan({
    required String handle,
    required String level,
    required int weeklyHours,
  }) async {
    // تأخير قصير لإظهار حالة الإرسال كما سيحدث عند استدعاء خدمة حقيقية.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return TrainingPlan(
      handle: handle,
      level: level,
      weeklyHours: weeklyHours,
      weeks: weeks,
    );
  }
}
