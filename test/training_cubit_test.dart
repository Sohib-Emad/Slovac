// Tests for the training Cubit: loading the plan and the contest-simulation timer.

import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/training/domain/entities/training_data.dart';
import 'package:slovac/features/training/presentation/cubit/training_cubit.dart';
import 'package:slovac/features/training/data/repositories/mock_training_repository.dart';

void main() {
  group('TrainingCubit', () {
    test('loads the week plan matching the Figma frame', () async {
      final cubit = TrainingCubit(repository: const MockTrainingRepository());
      await cubit.load();
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.error, isNull);
      final plan = cubit.state.plan;
      expect(plan, isNotNull);
      expect(plan!.sessions, hasLength(5));
      expect(
        plan.sessions.where(
          (s) => s.status == TrainingSessionStatus.today,
        ),
        hasLength(1),
      );
      expect(plan.commitmentPercent, 82);
      await cubit.close();
    });

    test('simulation clock starts at two hours and ticks down', () async {
      final cubit = TrainingCubit(repository: const MockTrainingRepository());
      expect(cubit.state.simulationClock, '02:00:00');
      cubit.tick();
      expect(cubit.state.simulationClock, '01:59:59');
      await cubit.close();
    });

    test('toggle starts and pauses the simulation', () async {
      final cubit = TrainingCubit(repository: const MockTrainingRepository());
      cubit.toggleSimulation();
      expect(cubit.state.simulationRunning, isTrue);
      cubit.toggleSimulation();
      expect(cubit.state.simulationRunning, isFalse);
      await cubit.close();
    });
  });
}
