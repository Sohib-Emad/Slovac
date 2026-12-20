// Tests for the onboarding Cubit: handle validation and first-plan creation.

import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/onboarding/data/repositories/mock_onboarding_repository.dart';
import 'package:slovac/features/onboarding/presentation/cubit/onboarding_cubit.dart';

void main() {
  group('OnboardingCubit', () {
    test('defaults: level and hours from Figma, handle left for the user', () {
      final cubit = OnboardingCubit(const MockOnboardingRepository());
      expect(cubit.state.level, 'متوسط');
      expect(cubit.state.handle, '');
      expect(cubit.state.weeklyHours, 8);
    });

    test('validates the Codeforces handle', () {
      expect(OnboardingCubit.validateHandle('sohib_cf'), isNull);
      expect(OnboardingCubit.validateHandle('@sohib_cf'), isNull);
      expect(OnboardingCubit.validateHandle(''), isNotNull);
      expect(OnboardingCubit.validateHandle('1abc'), isNotNull);
      expect(OnboardingCubit.validateHandle('ab'), isNotNull);
    });

    test('creates the first plan from the chosen options', () async {
      final cubit = OnboardingCubit(const MockOnboardingRepository());
      cubit.setHandle('trainee_cf');
      cubit.setLevel('متقدم');
      cubit.setWeeklyHours(24);
      expect(cubit.state.weeklyHours, 20);
      await cubit.createPlan();
      expect(cubit.state.status, OnboardingStatus.success);
      expect(cubit.state.plan?.level, 'متقدم');
      expect(cubit.state.plan?.weeks, hasLength(3));
      await cubit.close();
    });

    test('invalid handle blocks plan creation with a message', () async {
      final cubit = OnboardingCubit(const MockOnboardingRepository());
      cubit.setHandle('1bad');
      await cubit.createPlan();
      expect(cubit.state.status, OnboardingStatus.initial);
      expect(cubit.state.message, isNotNull);
      await cubit.close();
    });
  });
}
