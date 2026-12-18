// اختبارات Cubit التدريب: تحميل الخطة وعدّاد محاكاة المسابقة.

import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/training/domain/entities/training_data.dart';
import 'package:slovac/features/training/presentation/cubit/training_cubit.dart';

void main() {
  group('TrainingCubit', () {
    test('loads the week plan matching the Figma frame', () async {
      final cubit = TrainingCubit();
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
      final cubit = TrainingCubit();
      expect(cubit.state.simulationClock, '02:00:00');
      cubit.tick();
      expect(cubit.state.simulationClock, '01:59:59');
      await cubit.close();
    });

    test('toggle starts and pauses the simulation', () async {
      final cubit = TrainingCubit();
      cubit.toggleSimulation();
      expect(cubit.state.simulationRunning, isTrue);
      cubit.toggleSimulation();
      expect(cubit.state.simulationRunning, isFalse);
      await cubit.close();
    });
  });
}
