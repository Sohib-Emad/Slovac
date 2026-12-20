// Tests for the visual explanation logic: loading and stepping through steps and frames.

import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/problem_statement/presentation/cubit/problem_statement_cubit.dart';
import 'package:slovac/features/problem_statement/data/repositories/mock_problem_statement_repository.dart';

void main() {
  group('ProblemStatementCubit', () {
    test('يحمّل المحتوى ويبدأ من أول خطوة في الشرح', () async {
      final cubit =
          ProblemStatementCubit(const MockProblemStatementRepository());
      addTearDown(cubit.close);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.statement?.title, 'أكبر مجموع من غير تجاور');
      expect(cubit.state.statement?.steps, hasLength(4));
      expect(cubit.state.step, 0);
      expect(cubit.state.frame, 0);
      expect(cubit.state.isFirst, isTrue);
    });

    test('التالي يتقدّم في الإطارات ثم ينتقل للخطوة التالية', () async {
      final cubit =
          ProblemStatementCubit(const MockProblemStatementRepository());
      addTearDown(cubit.close);
      await Future<void>.delayed(Duration.zero);
      // Each step carries a single frame in the sample data, so 'next'
      // moves straight to the following step.
      cubit.selectStep(0);
      cubit.next();
      expect(cubit.state.step, 1);
      expect(cubit.state.frame, 0);
    });

    test('السابق من أول إطار في خطوة يرجع لآخر إطار قبلها', () async {
      final cubit =
          ProblemStatementCubit(const MockProblemStatementRepository());
      addTearDown(cubit.close);
      await Future<void>.delayed(Duration.zero);
      cubit.selectStep(2);
      expect(cubit.state.step, 2);
      expect(cubit.state.frame, 0);
      cubit.previous();
      expect(cubit.state.step, 1);
      expect(cubit.state.frame, 0);
    });

    test('لا يتجاوز التنقّل أول إطار ولا آخر إطار', () async {
      final cubit =
          ProblemStatementCubit(const MockProblemStatementRepository());
      addTearDown(cubit.close);
      await Future<void>.delayed(Duration.zero);
      cubit.selectStep(0);
      cubit.previous();
      expect(cubit.state.step, 0);
      expect(cubit.state.frame, 0);
      cubit.selectStep(3);
      cubit.next();
      expect(cubit.state.isLast, isTrue);
      expect(cubit.state.step, 3);
      expect(cubit.state.frame, 0);
    });

    test('اختيار خطوة خارج النطاق لا يغيّر الحالة', () async {
      final cubit =
          ProblemStatementCubit(const MockProblemStatementRepository());
      addTearDown(cubit.close);
      await Future<void>.delayed(Duration.zero);
      cubit.selectStep(99);
      expect(cubit.state.step, 0);
    });
  });
}
