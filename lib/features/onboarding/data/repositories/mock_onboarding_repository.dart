// Mock trainee-setup repository returning a first plan with fixed weeks matching
// the black card in the Figma frame "07 Onboarding — Haneen".

import '../../domain/entities/training_plan.dart';
import '../../domain/repositories/onboarding_repository.dart';

/// Simulates creating the plan without connecting to a server, with a short delay to show the sending state.
class MockOnboardingRepository implements OnboardingRepository {
  const MockOnboardingRepository();

  /// First-plan weeks exactly as they appear in the Figma frame.
  static const weeks = <PlanWeek>[
    PlanWeek(title: 'أسبوع 1', detail: 'أساسيات DP بالشرح البصري — 6 مسائل'),
    PlanWeek(title: 'أسبوع 2', detail: 'Graphs و BFS — 5 مسائل + سباق شبح'),
    PlanWeek(title: 'أسبوع 3', detail: 'محاكاة مسابقة كاملة وتقرير أداء'),
  ];

  /// The mock has no saved profile, so nothing is prefilled.
  @override
  Future<String?> loadSavedHandle() async => null;

  @override
  Future<TrainingPlan> createFirstPlan({
    required String handle,
    required String level,
    required int weeklyHours,
  }) async {
    // Short delay to show the sending state, as will happen when calling a real service.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return TrainingPlan(
      handle: handle,
      level: level,
      weeklyHours: weeklyHours,
      weeks: weeks,
    );
  }
}
