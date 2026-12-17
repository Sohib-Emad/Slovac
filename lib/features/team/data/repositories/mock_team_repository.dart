import '../../domain/entities/team_student.dart';
import '../../domain/repositories/team_repository.dart';

class MockTeamRepository implements TeamRepository {
  const MockTeamRepository();
  static const students = <TeamStudent>[
    TeamStudent(name: 'أحمد سامي', handle: 'ahmed_s', solved: 9, weeklyGoal: 10, topic: 'مُتقن تمام', progress: .9, late: false),
    TeamStudent(name: 'مريم خالد', handle: 'mariam_k', solved: 8, weeklyGoal: 10, topic: 'DP', progress: .8, late: false),
    TeamStudent(name: 'يوسف علي', handle: 'youssef_a', solved: 5, weeklyGoal: 10, topic: 'Graphs, DP', progress: .5, late: true),
    TeamStudent(name: 'نور الدين', handle: 'nour_d', solved: 10, weeklyGoal: 10, topic: 'مُتقن تمام', progress: 1, late: false),
    TeamStudent(name: 'سارة محمود', handle: 'sara_m', solved: 4, weeklyGoal: 10, topic: 'Greedy', progress: .4, late: true),
    TeamStudent(name: 'كريم وليد', handle: 'karim_w', solved: 7, weeklyGoal: 10, topic: 'Segment Tree', progress: .7, late: false),
  ];
  @override
  Future<List<TeamStudent>> loadStudents() async => students;
  @override
  Future<void> createTeam(String name) async {}
  @override
  Future<void> inviteStudent(String handle) async {}
}
