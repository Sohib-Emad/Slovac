// Real team from Supabase: creating a team, joining with an invite code,
// adding members by handle, and members' progress and each one's weakest topic
// computed from their submissions via the secure team_progress function (aggregates
// only, for members and the coach). A new user sees only themselves with zero
// progress, and on network failure the error reaches the screen with a retry.

import '../../../../core/supabase/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/team_student.dart';
import '../../domain/repositories/team_repository.dart';

/// Real team source from Supabase only.
class SupabaseTeamRepository implements TeamRepository {
  const SupabaseTeamRepository();

  /// Current user's team invite code after loading or creating it.
  static String? _inviteCode;

  /// Current user's team ID.
  static int? _teamId;

  @override
  String? get inviteLink {
    // The real link from the current site origin (the tunnel or any future
    // domain) + the join path with the team code from the database.
    // Before the code loads there is no link at all, never a codeless
    // one that looks shareable but joins nobody.
    final code = _inviteCode;
    if (code == null || code.isEmpty) return null;
    return '${Uri.base.origin}/join?code=$code';
  }

  @override
  Future<List<TeamStudent>> loadStudents() async {
    if (!SupabaseConfig.isSignedIn) {
      throw StateError('لا توجد جلسة دخول');
    }
    {
      final teamId = await _ensureTeam();
      if (teamId == null) {
        throw StateError('تعذّر تجهيز الفريق');
      }
      final rows = await SupabaseConfig.client
          .rpc('team_progress', params: {'p_team_id': teamId});
      final students = <TeamStudent>[];
      for (final (index, row) in (rows as List).indexed) {
        final solved = (row['solved_count'] as num?)?.toInt() ?? 0;
        // Progress: solved ratio against a weekly goal of 10 problems.
        final progress = (solved / 10).clamp(0.0, 1.0);
        students.add(
          TeamStudent(
            name: (row['display_name'] as String?) ??
                (row['codeforces_handle'] as String?) ??
                'عضو الفريق',
            progress: progress,
            lateTopic: row['weakest_topic'] as String?,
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
      return students;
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

  /// Current user's team; created automatically the first time so the
  /// screen works from real data immediately.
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
      _inviteCode = (membership['teams'] as Map?)?['invite_code'] as String?;
      return _teamId;
    }
    await createTeam('فريق Slovac');
    return _teamId;
  }

  /// Short Arabic description of last activity from the last submission time.
  String _lastActivityLabel(String? iso) {
    final time = iso == null ? null : DateTime.tryParse(iso);
    if (time == null) return 'لسه مبدأش';
    final days = DateTime.now().difference(time).inDays;
    if (days <= 0) return 'اليوم';
    if (days == 1) return 'أمس';
    return 'من $days أيام';
  }
}
