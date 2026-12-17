// مستودع تجريبي يولّد جدولًا أسبوعيًا محليًا من اختيارات المستخدم.

import '../../domain/entities/training_plan.dart';
import '../../domain/repositories/onboarding_repository.dart';

/// يحاكي إنشاء الخطة دون اتصال بخادم، مع توزيع الجلسات على الموضوعات.
class MockOnboardingRepository implements OnboardingRepository {
  const MockOnboardingRepository();

  static const _days = ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء'];

  @override
  Future<TrainingPlan> createFirstPlan({
    required String handle,
    required String level,
    required int weeklyHours,
    required List<String> topics,
  }) async {
    // تأخير قصير لإظهار حالة الإرسال كما سيحدث عند استدعاء خدمة حقيقية.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final chosenTopics = List<String>.unmodifiable(topics);
    final sessions = List<TrainingSession>.generate(4, (index) {
      return TrainingSession(
        day: _days[index],
        topic: chosenTopics[index % chosenTopics.length],
        durationHours: (weeklyHours / 4).ceil(),
      );
    });
    return TrainingPlan(
      level: level,
      weeklyHours: weeklyHours,
      topics: chosenTopics,
      sessions: List<TrainingSession>.unmodifiable(sessions),
    );
  }
}
