import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/team/data/repositories/mock_team_repository.dart';
import 'package:slovac/features/team/presentation/cubit/team_cubit.dart';

void main() {
  group('TeamCubit', () {
    test('loads students and filters to those behind', () async {
      final cubit = TeamCubit();
      await cubit.load();
      expect(cubit.state.students, hasLength(6));
      cubit.showLateOnly(true);
      expect(cubit.state.visibleStudents, hasLength(2));
      expect(cubit.state.visibleStudents.every((student) => student.late), isTrue);
      await cubit.close();
    });

    test('ignores empty create and invite submissions', () async {
      final cubit = TeamCubit();
      await cubit.createTeam('  ');
      await cubit.inviteStudent(' ');
      expect(cubit.state.message, isNull);
      await cubit.createTeam('فريق الجامعة');
      expect(cubit.state.message, contains('فريق الجامعة'));
      await cubit.inviteStudent('student_1');
      expect(cubit.state.message, contains('student_1'));
      await cubit.close();
    });

    test('mock roster has the documented team size', () async {
      expect(await const MockTeamRepository().loadStudents(), hasLength(6));
    });
  });
}
