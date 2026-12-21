// Mock team repository returning fixed members matching the Figma frame
// "09 Team — Haneen", so the screen is built and tested before connecting a real server.

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/team_student.dart';
import '../../domain/repositories/team_repository.dart';

/// Mock implementation returning the five team members with the same numbers and colors as the Figma frame.
class MockTeamRepository implements TeamRepository {
  const MockTeamRepository();

  /// Team members as in the frame: name, percentage, lagging topic,
  /// last activity, and avatar and progress-bar colors.
  static const students = <TeamStudent>[
    TeamStudent(
      name: 'عبد الباقي',
      progress: 0.92,
      lateTopic: 'Math',
      lastActivity: 'اليوم',
      avatarColor: AppColors.lime,
      progressTone: TeamProgressTone.lime,
    ),
    TeamStudent(
      name: 'ميرون',
      progress: 0.88,
      lateTopic: 'Strings',
      lastActivity: 'اليوم',
      avatarColor: AppColors.lavender,
      progressTone: TeamProgressTone.lime,
    ),
    TeamStudent(
      name: 'حنين',
      progress: 0.95,
      lateTopic: null,
      lastActivity: 'أمس',
      avatarColor: AppColors.lime,
      progressTone: TeamProgressTone.lime,
    ),
    TeamStudent(
      name: 'صهيب',
      progress: 0.76,
      lateTopic: 'Graphs',
      lastActivity: 'من يومين',
      avatarColor: AppColors.lavender,
      progressTone: TeamProgressTone.lavender,
    ),
    TeamStudent(
      name: 'سارة',
      progress: 0.64,
      lateTopic: 'DP',
      lastActivity: 'من 3 أيام',
      avatarColor: AppColors.lime,
      progressTone: TeamProgressTone.amber,
    ),
  ];

  // Test-only fixture in the real link shape; production uses
  // SupabaseTeamRepository, which builds the link from the site
  // origin and the team's real invite code.
  @override
  String? get inviteLink => 'https://slovac.example/join?code=icpc-26';

  @override
  Future<List<TeamStudent>> loadStudents() async => students;

  /// The mock implementation creates no real teams.
  @override
  Future<String> createTeam(String name) async => 'icpc-26';

  @override
  Future<void> joinTeamByCode(String code) async {}

  @override
  Future<void> addMemberByHandle(String handle) async {}
}
