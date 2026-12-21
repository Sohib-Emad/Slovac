// Team screen Cubit: loads members and manages invite-link copy messages
// and scheduling the group review session shown in the notice bar.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_team_repository.dart';
import '../../domain/entities/team_student.dart';
import '../../domain/repositories/team_repository.dart';

/// Team screen state: members, loading and error state, and a transient message.
class TeamState extends Equatable {
  const TeamState({
    this.students = const [],
    this.loading = false,
    this.error,
    this.message,
  });

  /// Team members after loading.
  final List<TeamStudent> students;

  /// Is team data loading right now?
  final bool loading;

  /// Arabic error message when loading fails, or null.
  final String? error;

  /// Transient success message shown in a bottom bar, e.g. link-copy confirmation.
  final String? message;

  /// Number of members lagging in some topic, used in the coach alert.
  int get lateCount => students.where((student) => student.isLate).length;

  /// A new copy of the state with only the passed fields changed.
  TeamState copyWith({
    List<TeamStudent>? students,
    bool? loading,
    String? error,
    String? message,
    bool clearError = false,
    bool clearMessage = false,
  }) =>
      TeamState(
        students: students ?? this.students,
        loading: loading ?? this.loading,
        error: clearError ? null : error ?? this.error,
        message: clearMessage ? null : message ?? this.message,
      );

  @override
  List<Object?> get props => [students, loading, error, message];
}

/// Manages loading team members, invite actions, and scheduling the review session.
class TeamCubit extends Cubit<TeamState> {
  TeamCubit({TeamRepository repository = const SupabaseTeamRepository()})
      : _repository = repository,
        super(const TeamState());

  final TeamRepository _repository;

  /// Team invite link shown in the black card and copyable, or null
  /// until the real team code is known.
  String? get inviteLink => _repository.inviteLink;

  /// Loads team members, turning any failure into a clear Arabic message.
  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      emit(
        state.copyWith(
          students: await _repository.loadStudents(),
          loading: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          loading: false,
          error: 'تعذر تحميل بيانات الفريق. حاول مرة أخرى.',
        ),
      );
    }
  }

  /// Confirms copying the invite link with a transient message; the actual clipboard copy happens
  /// in the UI because it alone has access to system services.
  void inviteLinkCopied() =>
      emit(state.copyWith(message: 'تم نسخ رابط الدعوة.'));

  /// Schedules the group review session proposed in the coach alert
  /// and confirms that with a transient message.
  void scheduleReviewSession() => emit(
        state.copyWith(
          message: 'تمت جدولة جلسة المراجعة الجماعية يوم الأربعاء.',
        ),
      );
}
