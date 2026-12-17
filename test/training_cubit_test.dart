import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/training/presentation/cubit/training_cubit.dart';

void main() {
  group('TrainingCubit', () {
    test('loads weekly sessions and contest problems', () async {
      final cubit = TrainingCubit();
      await cubit.load();
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.sessions, hasLength(4));
      expect(cubit.state.problems, hasLength(5));
      await cubit.close();
    });

    test('updates plan preferences with bounded hours', () async {
      final cubit = TrainingCubit();
      cubit.setLevel('?????');
      cubit.setWeeklyHours(24);
      cubit.setDays(6);
      expect(cubit.state.level, '?????');
      expect(cubit.state.weeklyHours, 20);
      expect(cubit.state.days, 6);
      await cubit.close();
    });
  });
}
