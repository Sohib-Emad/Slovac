// مستودع تجريبي للفريق يعيد أعضاء ثابتين مطابقين لفريم Figma
// «09 Team — Haneen»، حتى تُبنى الشاشة وتُختبر قبل ربط خادم حقيقي.

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/team_student.dart';
import '../../domain/repositories/team_repository.dart';

/// تنفيذ تجريبي يعيد أعضاء الفريق الخمسة بنفس أرقام وألوان فريم Figma.
class MockTeamRepository implements TeamRepository {
  const MockTeamRepository();

  /// أعضاء الفريق كما في الفريم: الاسم والنسبة والموضوع المتأخر
  /// وآخر نشاط ولونا الأفاتار وشريط التقدم.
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

  @override
  String get inviteLink => 'slovac.app/t/icpc-26';

  @override
  Future<List<TeamStudent>> loadStudents() async => students;

  /// التنفيذ التجريبي لا ينشئ فرقًا حقيقية.
  @override
  Future<String> createTeam(String name) async => 'icpc-26';

  @override
  Future<void> joinTeamByCode(String code) async {}

  @override
  Future<void> addMemberByHandle(String handle) async {}
}
