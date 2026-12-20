// Tests for the problem list logic: loading, search, and topic filtering.

import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/problems/domain/entities/problem.dart';
import 'package:slovac/features/problems/domain/repositories/problems_repository.dart';
import 'package:slovac/features/problems/presentation/cubit/problems_cubit.dart';

/// Test repository returning a small fixed list instead of the full Figma sample.
class _FakeProblemsRepository implements ProblemsRepository {
  @override
  Future<List<Problem>> getProblems() async => const [
        Problem(
          id: 'a',
          title: 'أقل وقت للوصول',
          topic: 'Graphs',
          rating: 1500,
          acceptance: 62,
          status: ProblemStatus.wrongAnswer,
        ),
        Problem(
          id: 'b',
          title: 'تقسيم المصفوفة',
          topic: 'DP',
          rating: 1400,
          acceptance: 71,
          status: ProblemStatus.accepted,
        ),
      ];
}

/// Test repository that always fails, for testing the error message.
class _FailingProblemsRepository implements ProblemsRepository {
  @override
  Future<List<Problem>> getProblems() async => throw StateError('network down');
}

void main() {
  group('ProblemsCubit', () {
    test('يحمّل المسائل عند الإنشاء', () async {
      final cubit = ProblemsCubit(_FakeProblemsRepository());
      addTearDown(cubit.close);
      // Wait for the first load, which starts in the constructor, to finish.
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.problems, hasLength(2));
      expect(cubit.state.visible, hasLength(2));
      expect(cubit.state.error, isNull);
    });

    test('البحث يفلتر بجزء من اسم المسألة', () async {
      final cubit = ProblemsCubit(_FakeProblemsRepository());
      addTearDown(cubit.close);
      await Future<void>.delayed(Duration.zero);
      cubit.search('وقت');
      expect(cubit.state.visible.map((p) => p.id), ['a']);
    });

    test('فلتر الموضوع يعمل مع البحث ومسحه يعيد الكل', () async {
      final cubit = ProblemsCubit(_FakeProblemsRepository());
      addTearDown(cubit.close);
      await Future<void>.delayed(Duration.zero);
      cubit.setTopic('DP');
      expect(cubit.state.visible.map((p) => p.id), ['b']);
      cubit.clearFilters();
      expect(cubit.state.visible, hasLength(2));
      expect(cubit.state.topic, isNull);
      expect(cubit.state.query, isEmpty);
    });

    test('فشل التحميل يظهر رسالة خطأ عربية', () async {
      final cubit = ProblemsCubit(_FailingProblemsRepository());
      addTearDown(cubit.close);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.error, isNotNull);
      expect(cubit.state.problems, isEmpty);
    });
  });
}
