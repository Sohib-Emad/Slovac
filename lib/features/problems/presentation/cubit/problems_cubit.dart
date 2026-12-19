// إدارة حالة شاشة قائمة المسائل: التحميل والبحث والفلترة بالموضوع.
//
// الـ Cubit هنا هو صاحب منطق الشاشة كله: يجلب المسائل من المستودع،
// ويحتفظ بنص البحث والموضوع المختار، ويحسب القائمة الظاهرة منهما.
// الشاشة نفسها تعرض الحالة وترسل أفعال المستخدم فقط، فلا منطق فيها.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_problems_repository.dart';
import '../../domain/entities/problem.dart';
import '../../domain/repositories/problems_repository.dart';

/// حالة شاشة المسائل في لحظة معيّنة.
///
/// ثابتة لا تتغيّر؛ كل فعل من المستخدم ينتج حالة جديدة عبر [copyWith]
/// فتُعاد إعادة بناء الشاشة بالبيانات الجديدة فقط.
class ProblemsState extends Equatable {
  /// ينشئ حالة بقيم افتراضية آمنة: قائمة فارغة، بلا بحث أو فلتر،
  /// وبلا تحميل أو خطأ، حتى تُبنى الشاشة قبل وصول البيانات.
  const ProblemsState({
    this.problems = const [],
    this.query = '',
    this.topic,
    this.loading = false,
    this.error,
  });

  /// كل المسائل التي وصلت من المستودع، قبل البحث والفلترة.
  final List<Problem> problems;

  /// نص البحث الحالي كما كتبه المستخدم بعد قصّ المسافات الطرفية.
  final String query;

  /// الموضوع المختار للفلترة (مثل Graphs)، أو null لعرض كل الموضوعات.
  final String? topic;

  /// هل يجري تحميل المسائل الآن؟ تُظهر الشاشة مؤشر انتظار عندها.
  final bool loading;

  /// رسالة خطأ عربية جاهزة للعرض عند فشل التحميل، أو null عند النجاح.
  final String? error;

  /// المسائل الظاهرة فعلًا بعد تطبيق البحث وفلتر الموضوع معًا.
  ///
  /// البحث يطابق جزءًا من اسم المسألة دون حساسية لحالة الحروف اللاتينية،
  /// والفلتر يطابق الموضوع كاملًا. ترتيب النتائج هو ترتيب وصولها نفسه
  /// من المستودع، وهو ترتيب جدول Figma.
  List<Problem> get visible {
    final needle = query.trim().toLowerCase();
    return problems.where((problem) {
      // البحث يطابق اسم المسألة أو كودها (مثل 1730C) معًا.
      final matchesQuery = needle.isEmpty ||
          problem.title.toLowerCase().contains(needle) ||
          problem.code.toLowerCase().contains(needle);
      final matchesTopic = topic == null || problem.topic == topic;
      return matchesQuery && matchesTopic;
    }).toList();
  }

  /// المسألة المقترحة اليوم محسوبة من بيانات المستخدم الحقيقية:
  /// أضعف موضوع (حاول فيه ولسه ما حلش، أو أقل نسبة حل)، ثم أسهل
  /// مسألة غير محلولة فيه. لو مفيش نشاط، أسهل مسألة جديدة.
  Problem? get suggested {
    final unsolved = problems
        .where((p) => p.status != ProblemStatus.accepted)
        .toList()
      ..sort((a, b) => a.rating.compareTo(b.rating));
    if (unsolved.isEmpty) return null;
    // نقاط الضعف: موضوعات حاول فيها المستخدم ولم يقبل بعد.
    final weakTopics = <String>{
      for (final p in problems)
        if (p.status == ProblemStatus.wrongAnswer ||
            p.status == ProblemStatus.timeLimit)
          p.topic,
    };
    for (final topic in weakTopics) {
      final inTopic = unsolved.where((p) => p.topic == topic);
      if (inTopic.isNotEmpty) return inTopic.first;
    }
    return unsolved.first;
  }

  /// سبب الاقتراح بلغة بسيطة يشرح إنه محسوب من نشاط المستخدم.
  String get suggestedReason {
    final problem = suggested;
    if (problem == null) return 'حللت كل المسائل المتاحة. برافو!';
    final tried = problems.any(
      (p) =>
          p.topic == problem.topic &&
          (p.status == ProblemStatus.wrongAnswer ||
              p.status == ProblemStatus.timeLimit),
    );
    return tried
        ? 'لأن ${problem.topic} أضعف موضوع عندك من محاولاتك الأخيرة، ودي أسهل مسألة فيه لسه ما اتحلتش.'
        : 'أسلس بداية مناسبة لمستواك الحالي، وافتح شرحها البصري قبل الكود.';
  }

  /// ينتج نسخة جديدة من الحالة مع استبدال الحقول الممرّرة فقط.
  ///
  /// حقلا [topic] و[error] قابلان للإلغاء صراحة (العودة إلى null)،
  /// لذلك يُميَّز «لم يُمرَّر» عن «مُرِّر null» بقيمة حراسة داخلية.
  ProblemsState copyWith({
    List<Problem>? problems,
    String? query,
    Object? topic = _unset,
    bool? loading,
    Object? error = _unset,
  }) {
    return ProblemsState(
      problems: problems ?? this.problems,
      query: query ?? this.query,
      topic: identical(topic, _unset) ? this.topic : topic as String?,
      loading: loading ?? this.loading,
      error: identical(error, _unset) ? this.error : error as String?,
    );
  }

  /// قيمة حراسة داخلية تعني أن الحقل لم يُمرَّر إلى [copyWith] أصلًا.
  static const Object _unset = Object();

  /// الحقول التي تُبنى عليها مساواة حالتين، لاكتشاف التغيّر الفعلي.
  @override
  List<Object?> get props => [problems, query, topic, loading, error];
}

/// منطق شاشة المسائل: تحميل القائمة والاستجابة للبحث والفلترة.
class ProblemsCubit extends Cubit<ProblemsState> {
  /// ينشئ الـ Cubit ويبدأ تحميل المسائل فورًا.
  ///
  /// المستودع قابل للحقن لاستبداله في الاختبارات أو عند ربط API،
  /// وافتراضيًّا هو التنفيذ التجريبي المحلي.
  ProblemsCubit([
    ProblemsRepository repository = const SupabaseProblemsRepository(),
  ])  : _repository = repository,
        super(const ProblemsState()) {
    load();
  }

  /// مصدر جلب المسائل الذي يعتمد عليه الـ Cubit عبر العقد فقط.
  final ProblemsRepository _repository;

  /// يجلب المسائل من المستودع ويحدّث الحالة بالنتيجة أو بالخطأ.
  ///
  /// يُظهر مؤشر التحميل أولًا ويمسح أي خطأ سابق، فتصلح الدالة نفسها
  /// للتحميل الأول ولزر «حاول تاني» بعد فشل. لا يُصدر حالة جديدة
  /// إذا أُغلق الـ Cubit أثناء انتظار الجلب (مثل مغادرة الشاشة).
  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final problems = await _repository.getProblems();
      if (isClosed) return;
      emit(state.copyWith(problems: problems, loading: false));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          error: 'تعذّر تحميل المسائل. حاول مرة أخرى.',
        ),
      );
    }
  }

  /// يحدّث نص البحث؛ تُقصّ المسافات الطرفية حتى لا تؤثر في المطابقة.
  void search(String value) => emit(state.copyWith(query: value.trim()));

  /// يختار موضوعًا للفلترة، أو يلغي الفلتر بتمرير null («الكل»).
  void setTopic(String? value) => emit(state.copyWith(topic: value));

  /// يمسح البحث والفلتر معًا، فتعود القائمة كاملة كما وصلت.
  void clearFilters() => emit(state.copyWith(query: '', topic: null));
}
