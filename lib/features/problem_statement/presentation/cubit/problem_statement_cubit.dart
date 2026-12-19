// إدارة حالة شاشة نص المسألة وشرحها البصري في أربع خطوات.
//
// الـ Cubit يجلب محتوى المسألة، ويحتفظ برقم الخطوة والإطار الحاليين،
// ويشغّل التقدّم التلقائي بين الإطارات بمؤقّت عند ضغط «شغّل»
// ويوقفه عند الإيقاف أو التنقّل اليدوي أو إغلاق الشاشة.
// الشاشة تعرض الحالة وترسل أفعال المستخدم فقط.

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_problem_statement_repository.dart';
import '../../domain/entities/problem_statement.dart';
import '../../domain/repositories/problem_statement_repository.dart';

/// حالة شاشة نص المسألة في لحظة معيّنة؛ ثابتة وتتغيّر بنسخ جديدة.
class ProblemStatementState extends Equatable {
  /// ينشئ حالة افتراضية: بلا محتوى بعد، عند الخطوة الثالثة كما في
  /// فريم Figma (خطوة 3 من 4)، والتشغيل التلقائي متوقف، وبلا خطأ.
  const ProblemStatementState({
    this.statement,
    this.step = 0,
    this.frame = 0,
    this.playing = false,
    this.loading = false,
    this.error,
  });

  /// محتوى المسألة بعد وصوله، أو null أثناء التحميل أو عند الخطأ.
  final ProblemStatement? statement;

  /// رقم الخطوة الحالية من صفر إلى ثلاث (الخطوات الأربع).
  final int step;

  /// رقم الإطار الحالي داخل الخطوة الحالية، يبدأ من صفر.
  final int frame;

  /// هل التشغيل التلقائي للإطارات يعمل الآن؟
  final bool playing;

  /// هل يجري تحميل المحتوى الآن؟
  final bool loading;

  /// رسالة خطأ عربية جاهزة للعرض عند فشل التحميل، أو null عند النجاح.
  final String? error;

  /// عدد إطارات الخطوة الحالية، أو صفر قبل وصول المحتوى.
  int get frameCount => statement?.steps[step].frames.length ?? 0;

  /// هل نحن عند أول إطار في أول خطوة فلا يوجد سابق؟
  bool get isFirst => step == 0 && frame == 0;

  /// هل نحن عند آخر إطار في آخر خطوة فلا يوجد تالٍ؟
  bool get isLast =>
      statement != null &&
      step == statement!.steps.length - 1 &&
      frame == frameCount - 1;

  /// ينتج نسخة جديدة من الحالة مع استبدال الحقول الممرّرة فقط.
  ///
  /// حقل [error] يُمرَّر صراحة في كل مرة (قيمة أو null) حتى لا يبقى
  /// خطأ قديم ظاهرًا بعد نجاح تحميل لاحق.
  ProblemStatementState copyWith({
    ProblemStatement? statement,
    int? step,
    int? frame,
    bool? playing,
    bool? loading,
    String? error,
  }) {
    return ProblemStatementState(
      statement: statement ?? this.statement,
      step: step ?? this.step,
      frame: frame ?? this.frame,
      playing: playing ?? this.playing,
      loading: loading ?? this.loading,
      error: error,
    );
  }

  /// الحقول التي تُبنى عليها مساواة حالتين.
  @override
  List<Object?> get props => [statement, step, frame, playing, loading, error];
}

/// منطق الشرح البصري: التحميل والتنقّل بين الخطوات والإطارات والتشغيل.
class ProblemStatementCubit extends Cubit<ProblemStatementState> {
  /// ينشئ الـ Cubit ويبدأ تحميل محتوى المسألة فورًا.
  ///
  /// المستودع قابل للحقن للاختبارات أو ربط API، وافتراضيًّا تجريبي.
  ProblemStatementCubit([
    ProblemStatementRepository repository =
        const SupabaseProblemStatementRepository(),
    this.problemCode = '1730C',
  ])  : _repository = repository,
        super(const ProblemStatementState()) {
    load();
  }

  /// مصدر جلب محتوى المسألة عبر العقد فقط.
  final ProblemStatementRepository _repository;

  /// كود المسألة المطلوب شرحها، يصل من قائمة المسائل.
  final String problemCode;

  /// مؤقّت التقدّم التلقائي أثناء التشغيل، أو null عند الإيقاف.
  Timer? _timer;

  /// مدة عرض كل إطار أثناء التشغيل التلقائي قبل الانتقال للتالي.
  static const _frameDuration = Duration(milliseconds: 1800);

  /// يجلب محتوى المسألة ويعرض الشرح عند خطوته الافتراضية (الثالثة).
  ///
  /// لا يُصدر حالة جديدة إذا أُغلق الـ Cubit أثناء انتظار الجلب.
  Future<void> load() async {
    _stopTimer();
    emit(const ProblemStatementState(loading: true));
    try {
      final statement = await _repository.getStatement(problemCode);
      if (isClosed) return;
      emit(ProblemStatementState(statement: statement));
    } catch (_) {
      if (isClosed) return;
      emit(
        const ProblemStatementState(
          error: 'ماقدرناش نحمّل نص المسألة. حاول مرة أخرى.',
        ),
      );
    }
  }

  /// ينتقل إلى خطوة بعينها عند الضغط على بطاقتها، من أول إطار فيها،
  /// ويوقف التشغيل التلقائي حتى يتحكّم المستخدم بنفسه.
  void selectStep(int step) {
    final statement = state.statement;
    if (statement == null || step < 0 || step >= statement.steps.length) {
      return;
    }
    _stopTimer();
    emit(state.copyWith(step: step, frame: 0, playing: false));
  }

  /// يتقدّم إطارًا واحدًا، وينتقل لأول إطار في الخطوة التالية عند
  /// نهاية إطارات الخطوة الحالية. لا يفعل شيئًا عند آخر إطار.
  void next() {
    if (state.statement == null || state.isLast) return;
    if (state.frame < state.frameCount - 1) {
      emit(state.copyWith(frame: state.frame + 1));
    } else {
      emit(state.copyWith(step: state.step + 1, frame: 0));
    }
  }

  /// يرجع إطارًا واحدًا، وينتقل لآخر إطار في الخطوة السابقة عند
  /// بداية إطارات الخطوة الحالية. لا يفعل شيئًا عند أول إطار.
  void previous() {
    if (state.statement == null || state.isFirst) return;
    _stopTimer();
    if (state.frame > 0) {
      emit(state.copyWith(frame: state.frame - 1, playing: false));
    } else {
      final previousStep = state.step - 1;
      final lastFrame = state.statement!.steps[previousStep].frames.length - 1;
      emit(
        state.copyWith(step: previousStep, frame: lastFrame, playing: false),
      );
    }
  }

  /// يبدّل التشغيل التلقائي: يبدأه أو يوقفه بحسب الحالة الحالية.
  ///
  /// إذا كنا عند آخر إطار وضغط المستخدم تشغيلًا، يبدأ الشرح من
  /// أول خطوة وأول إطار من جديد بدل ألا يحدث شيء.
  void togglePlay() {
    if (state.statement == null) return;
    if (state.playing) {
      _stopTimer();
      emit(state.copyWith(playing: false));
      return;
    }
    if (state.isLast) {
      emit(state.copyWith(step: 0, frame: 0, playing: true));
    } else {
      emit(state.copyWith(playing: true));
    }
    _timer = Timer.periodic(_frameDuration, (_) {
      // عند بلوغ آخر إطار يتوقف التشغيل وحده دون تجاوز النهاية.
      if (state.isLast) {
        _stopTimer();
        emit(state.copyWith(playing: false));
      } else {
        next();
      }
    });
  }

  /// يوقف مؤقّت التشغيل التلقائي إن كان يعمل، دون تغيير الحالة.
  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// عند إغلاق الـ Cubit نلغي المؤقّت حتى لا يعمل بعد مغادرة الشاشة.
  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }
}
