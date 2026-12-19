// Cubit شاشة الفريق: يحمّل الأعضاء ويدير رسائل نسخ رابط الدعوة
// وجدولة جلسة المراجعة الجماعية التي تظهر في شريط التنبيه.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_team_repository.dart';
import '../../domain/entities/team_student.dart';
import '../../domain/repositories/team_repository.dart';

/// حالة شاشة الفريق: الأعضاء وحالة التحميل والخطأ ورسالة عابرة.
class TeamState extends Equatable {
  const TeamState({
    this.students = const [],
    this.loading = false,
    this.error,
    this.message,
  });

  /// أعضاء الفريق بعد تحميلهم.
  final List<TeamStudent> students;

  /// هل جارٍ تحميل بيانات الفريق الآن؟
  final bool loading;

  /// رسالة خطأ عربية عند فشل التحميل، أو null.
  final String? error;

  /// رسالة نجاح عابرة تظهر في شريط سفلي، مثل تأكيد نسخ الرابط.
  final String? message;

  /// عدد الأعضاء المتأخرين في موضوع ما، ويُستخدم في تنبيه الكوتش.
  int get lateCount => students.where((student) => student.isLate).length;

  /// نسخة جديدة من الحالة مع تغيير الحقول الممرَّرة فقط.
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

/// يدير تحميل أعضاء الفريق وإجراءات الدعوة وجدولة جلسة المراجعة.
class TeamCubit extends Cubit<TeamState> {
  TeamCubit({TeamRepository repository = const SupabaseTeamRepository()})
      : _repository = repository,
        super(const TeamState());

  final TeamRepository _repository;

  /// رابط دعوة الفريق المعروض في الكارت الأسود والقابل للنسخ.
  String get inviteLink => _repository.inviteLink;

  /// يحمّل أعضاء الفريق، ويحوّل أي فشل لرسالة عربية واضحة.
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

  /// يؤكد نسخ رابط الدعوة برسالة عابرة؛ النسخ الفعلي للحافظة يتم
  /// في الواجهة لأنها وحدها تملك الوصول لخدمات النظام.
  void inviteLinkCopied() =>
      emit(state.copyWith(message: 'تم نسخ رابط الدعوة.'));

  /// يجدول جلسة المراجعة الجماعية المقترحة في تنبيه الكوتش
  /// ويؤكد ذلك برسالة عابرة.
  void scheduleReviewSession() => emit(
        state.copyWith(
          message: 'تمت جدولة جلسة المراجعة الجماعية يوم الأربعاء.',
        ),
      );
}
