import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/mock_team_repository.dart';
import '../../domain/entities/team_student.dart';
import '../../domain/repositories/team_repository.dart';

class TeamState extends Equatable {
  const TeamState({this.students = const [], this.loading = false, this.lateOnly = false, this.error, this.message});
  final List<TeamStudent> students;
  final bool loading;
  final bool lateOnly;
  final String? error;
  final String? message;
  List<TeamStudent> get visibleStudents => lateOnly ? students.where((student) => student.late).toList() : students;
  TeamState copyWith({List<TeamStudent>? students, bool? loading, bool? lateOnly, String? error, String? message, bool clearError = false}) => TeamState(
    students: students ?? this.students, loading: loading ?? this.loading, lateOnly: lateOnly ?? this.lateOnly,
    error: clearError ? null : error ?? this.error, message: message ?? this.message,
  );
  @override
  List<Object?> get props => [students, loading, lateOnly, error, message];
}

class TeamCubit extends Cubit<TeamState> {
  TeamCubit({TeamRepository repository = const MockTeamRepository()}) : _repository = repository, super(const TeamState());
  final TeamRepository _repository;
  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try { emit(state.copyWith(students: await _repository.loadStudents(), loading: false)); }
    catch (_) { emit(state.copyWith(loading: false, error: 'تعذر تحميل بيانات الفريق. حاول مرة أخرى.')); }
  }
  void showLateOnly(bool value) => emit(state.copyWith(lateOnly: value));
  Future<void> createTeam(String name) async {
    final value = name.trim();
    if (value.isEmpty) return;
    await _repository.createTeam(value);
    emit(state.copyWith(message: 'تم إنشاء فريق «$value».'));
  }
  Future<void> inviteStudent(String handle) async {
    final value = handle.trim();
    if (value.isEmpty) return;
    await _repository.inviteStudent(value);
    emit(state.copyWith(message: 'تم إرسال الدعوة إلى $value.'));
  }
}
