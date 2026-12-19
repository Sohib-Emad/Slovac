// Cubit شاشة التدريب: يحمّل خطة الأسبوع ويدير عدّاد محاكاة المسابقة.
//
// العدّاد يبدأ من ساعتين كما في فريم Figma، وزر «ابدأ المحاكاة» يشغّله
// ويوقفه مؤقتًا ويستكمله، حتى تكون المحاكاة وظيفة حقيقية لا زرًا شكليًا.

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_training_repository.dart';
import '../../domain/entities/training_data.dart';
import '../../domain/repositories/training_repository.dart';

/// مدة محاكاة المسابقة الكاملة: ساعتان كما في فريم Figma.
const simulationDuration = Duration(hours: 2);

/// حالة شاشة التدريب: بيانات الخطة وحالة التحميل والخطأ وعدّاد المحاكاة.
class TrainingState extends Equatable {
  const TrainingState({
    this.plan,
    this.loading = false,
    this.error,
    this.simulationRemaining = simulationDuration,
    this.simulationRunning = false,
  });

  /// بيانات خطة الأسبوع بعد تحميلها، أو null قبل اكتمال التحميل.
  final TrainingPlanData? plan;

  /// هل جارٍ تحميل بيانات الخطة الآن؟
  final bool loading;

  /// رسالة خطأ عربية تظهر للمستخدم عند فشل التحميل، أو null.
  final String? error;

  /// الوقت المتبقي في محاكاة المسابقة.
  final Duration simulationRemaining;

  /// هل عدّاد المحاكاة يعمل الآن؟
  final bool simulationRunning;

  /// الوقت المتبقي بصيغة HH:MM:SS كما يظهر في الكارت الأسود.
  String get simulationClock {
    final total = simulationRemaining.inSeconds;
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(total ~/ 3600)}:${two((total % 3600) ~/ 60)}:'
        '${two(total % 60)}';
  }

  /// نسخة جديدة من الحالة مع تغيير الحقول الممرَّرة فقط.
  TrainingState copyWith({
    TrainingPlanData? plan,
    bool? loading,
    String? error,
    bool clearError = false,
    Duration? simulationRemaining,
    bool? simulationRunning,
  }) =>
      TrainingState(
        plan: plan ?? this.plan,
        loading: loading ?? this.loading,
        error: clearError ? null : error ?? this.error,
        simulationRemaining: simulationRemaining ?? this.simulationRemaining,
        simulationRunning: simulationRunning ?? this.simulationRunning,
      );

  @override
  List<Object?> get props => [
        plan,
        loading,
        error,
        simulationRemaining,
        simulationRunning,
      ];
}

/// يدير تحميل خطة التدريب وتشغيل عدّاد محاكاة المسابقة وإيقافه.
class TrainingCubit extends Cubit<TrainingState> {
  TrainingCubit({
    TrainingRepository repository = const SupabaseTrainingRepository(),
  })  : _repository = repository,
        super(const TrainingState());

  final TrainingRepository _repository;

  /// مؤقّت العدّاد؛ يُلغى عند الإيقاف المؤقت وعند إغلاق الـ Cubit.
  Timer? _timer;

  /// يحمّل خطة الأسبوع من المستودع، ويحوّل أي فشل لرسالة عربية واضحة.
  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final plan = await _repository.loadPlan();
      emit(state.copyWith(plan: plan, loading: false));
    } catch (_) {
      emit(
        state.copyWith(
          loading: false,
          error: 'تعذر تحميل خطة التدريب. حاول مرة أخرى.',
        ),
      );
    }
  }

  /// يعلّم جلسة كمُنجزة في الواجهة ويحفظها في قاعدة البيانات.
  Future<void> completeSession(TrainingSession session) async {
    final plan = state.plan;
    if (plan == null || session.status == TrainingSessionStatus.done) return;
    final sessions = [
      for (final item in plan.sessions)
        if (item.day == session.day && item.task == session.task)
          TrainingSession(
            day: item.day,
            task: item.task,
            status: TrainingSessionStatus.done,
          )
        else
          item,
    ];
    final doneCount =
        sessions.where((s) => s.status == TrainingSessionStatus.done).length;
    emit(
      state.copyWith(
        plan: TrainingPlanData(
          weekLabel: plan.weekLabel,
          sessions: sessions,
          commitmentPercent: sessions.isEmpty
              ? 0
              : (doneCount * 100 / sessions.length).round(),
          commitmentDeltaPercent: plan.commitmentDeltaPercent,
          hoursDone: doneCount * 1.5,
          hoursGoal: plan.hoursGoal,
          focusTopic: plan.focusTopic,
          focusProgress: sessions.isEmpty ? 0 : doneCount / sessions.length,
        ),
      ),
    );
    await _repository.completeSession(day: session.day, task: session.task);
  }

  /// يبدّل حالة عدّاد المحاكاة: تشغيل، أو إيقاف مؤقت، أو استكمال.
  ///
  /// عند انتهاء الوقت يعود العدّاد لساعتين متوقفًا، فيبدأ الضغط التالي
  /// محاكاة جديدة من الأول.
  void toggleSimulation() {
    if (state.simulationRunning) {
      _timer?.cancel();
      emit(state.copyWith(simulationRunning: false));
      return;
    }
    if (state.simulationRemaining <= Duration.zero) {
      emit(state.copyWith(simulationRemaining: simulationDuration));
    }
    emit(state.copyWith(simulationRunning: true));
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  /// ينقص ثانية واحدة من عدّاد المحاكاة، ويوقفه عند الصفر.
  ///
  /// منفصلة عن المؤقّت حتى يمكن اختبار العدّ دون انتظار حقيقي.
  void tick() {
    final next = state.simulationRemaining - const Duration(seconds: 1);
    if (next <= Duration.zero) {
      _timer?.cancel();
      emit(
        state.copyWith(
          simulationRemaining: Duration.zero,
          simulationRunning: false,
        ),
      );
      return;
    }
    emit(state.copyWith(simulationRemaining: next));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
