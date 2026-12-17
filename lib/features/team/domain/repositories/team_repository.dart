import '../entities/team_student.dart';

abstract interface class TeamRepository {
  Future<List<TeamStudent>> loadStudents();
  Future<void> createTeam(String name);
  Future<void> inviteStudent(String handle);
}
