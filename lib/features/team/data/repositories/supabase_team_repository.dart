// الفريق الحقيقي من Supabase: إنشاء فريق، الانضمام بكود دعوة،
// إضافة أعضاء بالهاندل، وتقدم الأعضاء محسوب من تسليماتهم عبر
// دالة team_progress الآمنة (تجميعات فقط، للأعضاء والكوتش).
// بلا جلسة أو بلا فريق أو عند فشل الشبكة نرجع لأعضاء فريم
// Figma التجريبيين حتى يبقى العرض كاملًا.

import '../../../../core/supabase/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/team_student.dart';
import '../../domain/repositories/team_repository.dart';
import 'mock_team_repository.dart';

/// مصدر فريق حقيقي مع احتياطي تجريبي.
class SupabaseTeamRepository implements TeamRepository {
  const SupabaseTeamRepository();

  /// كود دعوة فريق المستخدم الحالي بعد تحميله أو إنشائه.
  static String? _inviteCode;

  /// معرّف فريق المستخدم الحالي.
  static int? _teamId;

  @override
  String get inviteLink =>
      'slovac.app/t/${_inviteCode ?? 'icpc-26'}';

  @override
  Future<List<TeamStudent>> loadStudents() async {
    if (!SupabaseConfig.isSignedIn) {
      return await const MockTeamRepository().loadStudents();
    }
    try {
      final teamId = await _ensureTeam();
      if (teamId == null) {
        return await const MockTeamRepository().loadStudents();
      }
      final rows = await SupabaseConfig.client
          .rpc('team_progress', params: {'p_team_id': teamId});
      final students = <TeamStudent>[];
      for (final (index, row) in (rows as List).indexed) {
        final solved = (row['solved_count'] as num?)?.toInt() ?? 0;
        final attempts = (row['attempts_count'] as num?)?.toInt() ?? 0;
        // التقدم: نسبة المحلول إلى هدف أسبوعي من 10 مسائل.
        final progress = (solved / 10).clamp(0.0, 1.0);
        students.add(
          TeamStudent(
            name: (row['display_name'] as String?) ??
                (row['codeforces_handle'] as String?) ??
                'عضو الفريق',
            progress: progress,
            lateTopic: attempts > 0 && solved == 0 ? 'DP' : null,
            lastActivity: _lastActivityLabel(row['last_activity'] as String?),
            avatarColor: index.isEven ? AppColors.lime : AppColors.lavender,
            progressTone: progress >= 0.7
                ? TeamProgressTone.lime
                : (progress >= 0.4
                    ? TeamProgressTone.lavender
                    : TeamProgressTone.amber),
          ),
        );
      }
      if (students.isEmpty) {
        return await const MockTeamRepository().loadStudents();
      }
      return students;
    } catch (_) {
      return await const MockTeamRepository().loadStudents();
    }
  }

  @override
  Future<String> createTeam(String name) async {
    final team = await SupabaseConfig.client
        .rpc('create_team', params: {'p_name': name});
    _teamId = (team['id'] as num).toInt();
    _inviteCode = team['invite_code'] as String?;
    return _inviteCode ?? '';
  }

  @override
  Future<void> joinTeamByCode(String code) async {
    final team = await SupabaseConfig.client
        .rpc('join_team_by_code', params: {'p_code': code.trim()});
    _teamId = (team['id'] as num).toInt();
    _inviteCode = team['invite_code'] as String?;
  }

  @override
  Future<void> addMemberByHandle(String handle) async {
    final teamId = await _ensureTeam();
    if (teamId == null) return;
    await SupabaseConfig.client.rpc(
      'add_team_member_by_handle',
      params: {'p_team_id': teamId, 'p_handle': handle.trim()},
    );
  }

  /// فريق المستخدم الحالي؛ يُنشأ تلقائيًا أول مرة حتى تعمل
  /// الشاشة من بيانات حقيقية فورًا.
  Future<int?> _ensureTeam() async {
    if (_teamId != null) return _teamId;
    final client = SupabaseConfig.client;
    final membership = await client
        .from('team_members')
        .select('team_id, teams(invite_code)')
        .eq('user_id', SupabaseConfig.currentUser!.id)
        .limit(1)
        .maybeSingle();
    if (membership != null) {
      _teamId = (membership['team_id'] as num).toInt();
      _inviteCode =
          (membership['teams'] as Map?)?['invite_code'] as String?;
      return _teamId;
    }
    await createTeam('فريق Slovac');
    return _teamId;
  }

  /// وصف عربي قصير لآخر نشاط من وقت آخر تسليم.
  String _lastActivityLabel(String? iso) {
    final time = iso == null ? null : DateTime.tryParse(iso);
    if (time == null) return 'لسه مبدأش';
    final days = DateTime.now().difference(time).inDays;
    if (days <= 0) return 'اليوم';
    if (days == 1) return 'أمس';
    return 'من $days أيام';
  }
}
