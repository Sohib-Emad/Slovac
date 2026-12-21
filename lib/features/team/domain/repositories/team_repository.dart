// Team data contract; the presentation layer depends on it instead of being tied to storage or
// the server, so the mock implementation can later be replaced by a real service.

import '../entities/team_student.dart';

/// Team data source: member list and team invite link.
abstract interface class TeamRepository {
  /// Fetches team members and their progress data.
  Future<List<TeamStudent>> loadStudents();

  /// Team invite link the coach copies and shares with students, or
  /// null until the real team code is known. A codeless link must
  /// never be shown or copied: it would invite nobody.
  String? get inviteLink;

  /// Creates a new team with the current user as its coach, returning the invite code.
  Future<String> createTeam(String name);

  /// Current user joins a team with its invite code.
  Future<void> joinTeamByCode(String code);

  /// The coach adds a member by their Codeforces handle.
  Future<void> addMemberByHandle(String handle);
}
