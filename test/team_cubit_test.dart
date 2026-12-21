// Tests for the team Cubit: loading members, invite messages, and scheduling.

import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/team/data/repositories/mock_team_repository.dart';
import 'package:slovac/features/team/presentation/cubit/team_cubit.dart';

void main() {
  group('TeamCubit', () {
    test('loads the five members from the Figma frame', () async {
      final cubit = TeamCubit(repository: const MockTeamRepository());
      await cubit.load();
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.students, hasLength(5));
      expect(cubit.state.students.first.name, 'عبد الباقي');
      expect(cubit.state.lateCount, 4);
      expect(cubit.inviteLink, 'https://slovac.example/join?code=icpc-26');
      await cubit.close();
    });

    test('copy and schedule actions confirm with a message', () async {
      final cubit = TeamCubit(repository: const MockTeamRepository());
      cubit.inviteLinkCopied();
      expect(cubit.state.message, contains('نسخ'));
      cubit.scheduleReviewSession();
      expect(cubit.state.message, contains('الأربعاء'));
      await cubit.close();
    });

    test('mock roster matches the documented team size', () async {
      expect(await const MockTeamRepository().loadStudents(), hasLength(5));
    });
  });
}
