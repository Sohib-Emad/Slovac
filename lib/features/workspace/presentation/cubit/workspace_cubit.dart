// إدارة حالة مساحة الكود: اللغة ونص الحل والتلميحات ونتائج المحكّم.
//
// الـ Cubit يحتفظ بلغة البرمجة المختارة ونص الكود والإدخال المخصص
// وعدد التلميحات المكشوفة وآخر نتيجة، وينفّذ التشغيل والإرسال عبر
// مستودع المحكّم. قوالب البداية والحلول الكاملة لكل لغة معرّفة هنا
// لأن تبديل اللغة والتصفير وكشف التلميح الرابع كلها قرارات حالة.
// الشاشة تعرض الحالة وترسل أفعال المستخدم فقط.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_workspace_repository.dart';
import '../../domain/entities/workspace_result.dart';
import '../../domain/repositories/workspace_repository.dart';

/// لغات البرمجة المتاحة في محرر مساحة الكود.
enum CodeLanguage {
  /// لغة C++ بمعيار 17، وهي الافتراضية كما في Figma.
  cpp17,

  /// لغة C++ بمعيار 20، وقالبها وحلها نفس نسخة C++17 هنا.
  cpp20,

  /// لغة Python 3.
  python,

  /// لغة Java.
  java,
}

/// امتداد يعطي كل لغة اسم عرضها واسم ملفها في شريط المحرر.
extension CodeLanguageLabel on CodeLanguage {
  /// اسم اللغة كما يظهر في قائمة الاختيار، مثل C++17.
  String get label => switch (this) {
        CodeLanguage.cpp17 => 'C++17',
        CodeLanguage.cpp20 => 'C++20',
        CodeLanguage.python => 'Python',
        CodeLanguage.java => 'Java',
      };

  /// اسم الملف الافتراضي للغة، يظهر بجانب عدد أسطر الكود.
  String get fileName => switch (this) {
        CodeLanguage.cpp17 || CodeLanguage.cpp20 => 'solution.cpp',
        CodeLanguage.python => 'solution.py',
        CodeLanguage.java => 'Main.java',
      };
}

/// العملية الجارية الآن في مساحة الكود، لمنع تداخل العمليات.
enum WorkspaceAction {
  /// لا عملية جارية؛ الأزرار متاحة.
  idle,

  /// يجري تشغيل الأمثلة أو الإدخال المخصص.
  running,

  /// يجري إرسال الحل للتحكيم الكامل.
  submitting,
}

/// حالة مساحة الكود في لحظة معيّنة؛ ثابتة وتتغيّر بنسخ جديدة.
class WorkspaceState extends Equatable {
  /// ينشئ الحالة الابتدائية: C++17 بقالب بدايتها، وإدخال مخصص
  /// بمثال المسألة، وبلا أي نتيجة أو تلميحات مفتوحة قبل أن
  /// يشغّل المستخدم حله بنفسه.
  const WorkspaceState({
    this.language = CodeLanguage.cpp17,
    this.code = WorkspaceCubit.cppStarter,
    this.customInput = '5\n2 7 9 3 1',
    this.result,
    this.action = WorkspaceAction.idle,
    this.hints = 0,
    this.codeRevision = 0,
    this.hintTexts = const [],
    this.starterCpp = '',
    this.starterPython = '',
    this.solutionCpp = '',
    this.solutionPython = '',
    this.expectedOutput = '',
  });

  /// لغة البرمجة المختارة حاليًّا في المحرر.
  final CodeLanguage language;

  /// نص الحل الحالي في المحرر كما كتبه المستخدم أو نزل من تلميح.
  final String code;

  /// نص الإدخال المخصص الحالي.
  final String customInput;

  /// آخر نتيجة محكّم وصلت، أو null قبل أي تشغيل أو إرسال.
  final WorkspaceResult? result;

  /// العملية الجارية الآن، لتعطيل الأزرار وإظهار الانتظار.
  final WorkspaceAction action;

  /// عدد التلميحات المكشوفة، من صفر إلى أربعة.
  final int hints;

  /// عدّاد يتزايد كلما استُبدل الكود من الخارج (تصفير أو تبديل لغة
  /// أو حل التلميح الرابع)، ليعرف المحرر أن يحدّث نصه المعروض.
  final int codeRevision;

  /// تلميحات المسألة الحالية من قاعدة البيانات، فارغة قبل تحميلها.
  final List<String> hintTexts;

  /// قالب بداية C++ الخاص بالمسألة الحالية.
  final String starterCpp;

  /// قالب بداية Python الخاص بالمسألة الحالية.
  final String starterPython;

  /// حل C++ الكامل للمسألة، ينزّل عند كشف التلميح الرابع.
  final String solutionCpp;

  /// حل Python الكامل للمسألة.
  final String solutionPython;

  /// ناتج مثال المسألة المتوقع لشريط المقارنة أسفل التلميحات.
  final String expectedOutput;

  /// ينتج نسخة جديدة من الحالة مع استبدال الحقول الممرّرة فقط.
  ///
  /// حقل [result] قابل للإلغاء صراحة، لذلك يُميَّز «لم يُمرَّر» عن
  /// «مُرِّر null» بقيمة حراسة داخلية.
  WorkspaceState copyWith({
    CodeLanguage? language,
    String? code,
    String? customInput,
    Object? result = _keepResult,
    WorkspaceAction? action,
    int? hints,
    int? codeRevision,
    List<String>? hintTexts,
    String? starterCpp,
    String? starterPython,
    String? solutionCpp,
    String? solutionPython,
    String? expectedOutput,
  }) {
    return WorkspaceState(
      language: language ?? this.language,
      code: code ?? this.code,
      customInput: customInput ?? this.customInput,
      result: identical(result, _keepResult)
          ? this.result
          : result as WorkspaceResult?,
      action: action ?? this.action,
      hints: hints ?? this.hints,
      codeRevision: codeRevision ?? this.codeRevision,
      hintTexts: hintTexts ?? this.hintTexts,
      starterCpp: starterCpp ?? this.starterCpp,
      starterPython: starterPython ?? this.starterPython,
      solutionCpp: solutionCpp ?? this.solutionCpp,
      solutionPython: solutionPython ?? this.solutionPython,
      expectedOutput: expectedOutput ?? this.expectedOutput,
    );
  }

  /// قيمة حراسة داخلية تعني إبقاء النتيجة الحالية كما هي.
  static const Object _keepResult = Object();

  /// الحقول التي تُبنى عليها مساواة حالتين.
  @override
  List<Object?> get props => [
        language,
        code,
        customInput,
        result,
        action,
        hints,
        codeRevision,
        hintTexts,
        starterCpp,
        starterPython,
        solutionCpp,
        solutionPython,
        expectedOutput,
      ];
}

/// منطق مساحة الكود: تحرير الحل والتلميحات والتشغيل والإرسال.
class WorkspaceCubit extends Cubit<WorkspaceState> {
  /// ينشئ الـ Cubit بحالته الافتراضية دون أي عملية جارية.
  ///
  /// المستودع قابل للحقن للاختبارات أو ربط محكّم حقيقي،
  /// وافتراضيًّا هو الحكم الحقيقي عبر خدمة تنفيذ عامة.
  WorkspaceCubit([
    WorkspaceRepository? repository,
    this.problemCode = '1730C',
  ])  : _repository = repository ?? SupabaseWorkspaceRepository(),
        super(
          WorkspaceState(
            code: problemCode == '1730C' ? cppStarter : genericCppStarter,
            customInput: problemCode == '1730C' ? '5\n2 7 9 3 1' : '',
          ),
        );

  /// مصدر عمليات المحكّم عبر العقد فقط.
  final WorkspaceRepository _repository;

  /// كود المسألة الحالية في المحرر.
  final String problemCode;

  /// قالب بداية عام لباقي المسائل: هيكل قراءة وطباعة ومكان للحل.
  static const genericCppStarter = r'''#include <bits/stdc++.h>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    // اكتب هنا قراءة مدخلات المسألة وتطبيق فكرة الشرح البصري
    // ثم اطبع الناتج المطلوب
    return 0;
}''';

  /// حل C++ كما في فريم Figma الحقيقي (solution.cpp)، وهو نفسه الحل
  /// الكامل الذي ينزّل عند كشف التلميح الرابع. ملحوظة: كود الفريم
  /// يقرأ dp[i - 2] عند i = 1، فأضفنا حارسًا حتى لا يقرأ خارج المصفوفة.
  static const cppStarter = r'''#include <bits/stdc++.h>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int n;
    if (!(cin >> n)) return 0;
    vector<long long> a(n);
    for (auto &x : a) cin >> x;

    vector<long long> dp(n + 1, 0);
    for (int i = 1; i <= n; i++) {
        dp[i] = max(dp[i - 1],
                    (i >= 2 ? dp[i - 2] : 0) + a[i - 1]);
    }
    cout << dp[n] << "\n";
    return 0;
}''';

  /// قالب بداية Python بحل DP نفسه.
  static const pythonStarter = r'''import sys

def main():
    data = list(map(int, sys.stdin.read().split()))
    if not data:
        return
    n, a = data[0], data[1:1 + data[0]]
    dp = [0] * (n + 1)
    for i in range(1, n + 1):
        take = (dp[i - 2] if i >= 2 else 0) + a[i - 1]
        dp[i] = max(dp[i - 1], take)
    print(dp[n])

if __name__ == "__main__":
    main()''';

  /// قالب بداية Java: كلاس Main ودالة main فارغة مكان الحل.
  static const javaStarter = r'''import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        // اكتب هنا حساب أكبر مجموع من غير تجاور بـ DP
    }
}''';

  /// حل C++ الكامل الذي ينزّل في المحرر عند كشف التلميح الرابع، وهو
  /// نفسه المعروض ابتداءً كما في Figma.
  static const cppSolution = cppStarter;

  /// حل Python الكامل الذي ينزّل في المحرر عند كشف التلميح الرابع.
  static const pythonSolution = pythonStarter;

  /// حل Java الكامل الذي ينزّل في المحرر عند كشف التلميح الرابع.
  static const javaSolution = r'''import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();
        long[] dp = new long[n + 1];
        for (int i = 1; i <= n; i++) {
            long take = (i >= 2 ? dp[i - 2] : 0) + a[i - 1];
            dp[i] = Math.max(dp[i - 1], take);
        }
        System.out.println(dp[n]);
    }
}''';

  /// قالب بداية لغة معيّنة؛ نسختا C++ تتشاركان القالب نفسه.
  static String starterFor(CodeLanguage language) => switch (language) {
        CodeLanguage.cpp17 || CodeLanguage.cpp20 => cppStarter,
        CodeLanguage.python => pythonStarter,
        CodeLanguage.java => javaStarter,
      };

  /// الحل الكامل بلغة معيّنة؛ نسختا C++ تتشاركان الحل نفسه.
  static String solutionFor(CodeLanguage language) => switch (language) {
        CodeLanguage.cpp17 || CodeLanguage.cpp20 => cppSolution,
        CodeLanguage.python => pythonSolution,
        CodeLanguage.java => javaSolution,
      };

  /// كل قوالب البداية، لمعرفة هل الكود الحالي قالب لم يُعدَّل بعد.
  static const _starters = {
    cppStarter,
    genericCppStarter,
    pythonStarter,
    javaStarter,
  };

  /// قالب بداية اللغة الحالية لهذه المسألة إن حُمّلت بياناتها،
  /// وإلا القالب الافتراضي حتى لا تفرغ الشاشة أثناء التحميل.
  String _starterForState(CodeLanguage language) => switch (language) {
        CodeLanguage.cpp17 ||
        CodeLanguage.cpp20 =>
          state.starterCpp.isNotEmpty ? state.starterCpp : cppStarter,
        CodeLanguage.python =>
          state.starterPython.isNotEmpty ? state.starterPython : pythonStarter,
        CodeLanguage.java => javaStarter,
      };

  /// حل اللغة الحالية لهذه المسألة إن حُمّلت بياناتها.
  String _solutionForState(CodeLanguage language) => switch (language) {
        CodeLanguage.cpp17 ||
        CodeLanguage.cpp20 =>
          state.solutionCpp.isNotEmpty ? state.solutionCpp : cppSolution,
        CodeLanguage.python => state.solutionPython.isNotEmpty
            ? state.solutionPython
            : pythonSolution,
        CodeLanguage.java => javaSolution,
      };

  /// هل الكود الحالي قالب بداية لم يلمسه المستخدم بعد؟
  bool get _codeUntouched =>
      _starters.contains(state.code) ||
      state.code == state.starterCpp ||
      state.code == state.starterPython;

  /// تحميل بيانات المسألة الحالية من قاعدة البيانات في الحالة:
  /// تلميحاتها وقالبها الخاص وحلها وناتج مثالها، واستبدال القالب
  /// العام بقالبها إن لم يكن المستخدم قد كتب شيئًا بعد، وضبط
  /// الإدخال المخصص على مثالها إن كان فارغًا أو مثالًا افتراضيًا.
  void loadProblem({
    required List<String> hintTexts,
    required String starterCpp,
    required String starterPython,
    required String solutionCpp,
    required String solutionPython,
    required String sampleInput,
    required String expectedOutput,
  }) {
    final untouched = _codeUntouched;
    final starter = switch (state.language) {
      CodeLanguage.cpp17 || CodeLanguage.cpp20 => starterCpp,
      CodeLanguage.python => starterPython,
      CodeLanguage.java => javaStarter,
    };
    emit(
      state.copyWith(
        hintTexts: hintTexts,
        starterCpp: starterCpp,
        starterPython: starterPython,
        solutionCpp: solutionCpp,
        solutionPython: solutionPython,
        expectedOutput: expectedOutput,
        code: untouched && starter.isNotEmpty ? starter : state.code,
        codeRevision: untouched && starter.isNotEmpty
            ? state.codeRevision + 1
            : state.codeRevision,
        customInput:
            state.customInput.isEmpty || state.customInput == '5\n2 7 9 3 1'
                ? sampleInput
                : state.customInput,
      ),
    );
  }

  /// يحدّث نص الحل مع كل كتابة في المحرر، دون أي معالجة إضافية.
  void setCode(String value) => emit(state.copyWith(code: value));

  /// يحدّث نص الإدخال المخصص مع كل كتابة في حقله.
  void setInput(String value) => emit(state.copyWith(customInput: value));

  /// يبدّل لغة البرمجة مع الحفاظ على كود المستخدم إن كان قد كتب شيئًا.
  ///
  /// إذا كان الكود الحالي قالب بداية أي لغة دون تعديل، يُستبدل بقالب
  /// اللغة الجديدة. أما إذا كتب المستخدم حلًّا فلا يُمسّ، حتى لا يضيع
  /// عمله بمجرد تجربة لغة أخرى.
  void setLanguage(CodeLanguage value) {
    if (value == state.language) return;
    final untouched = _codeUntouched;
    emit(
      state.copyWith(
        language: value,
        code: untouched ? _starterForState(value) : state.code,
        codeRevision: untouched ? state.codeRevision + 1 : state.codeRevision,
      ),
    );
  }

  /// يصفّر المحرر إلى قالب بداية اللغة الحالية ويمسح آخر نتيجة.
  void reset() {
    emit(
      state.copyWith(
        code: _starterForState(state.language),
        result: null,
        codeRevision: state.codeRevision + 1,
      ),
    );
  }

  /// يكشف التلميح التالي، والرابع منه ينزّل الحل الكامل في المحرر
  /// كما تعد الشاشة المستخدم نصًّا. لا يتجاوز العدد أربعة تلميحات.
  void revealHint() {
    if (state.hints >= 4) return;
    final revealed = state.hints + 1;
    if (revealed == 4) {
      emit(
        state.copyWith(
          hints: revealed,
          code: _solutionForState(state.language),
          codeRevision: state.codeRevision + 1,
        ),
      );
    } else {
      emit(state.copyWith(hints: revealed));
    }
  }

  /// يشغّل الحل على أمثلة المسألة ويعرض النتيجة في حالة المحكّم.
  Future<void> runSamples() => _run(
        WorkspaceAction.running,
        () => _repository.runSamples(
          state.code,
          state.language.label,
          problemCode: problemCode,
        ),
      );

  /// يشغّل الحل على الإدخال المخصص الحالي ويعرض النتيجة.
  Future<void> runCustom() => _run(
        WorkspaceAction.running,
        () => _repository.runCustom(
          state.code,
          state.language.label,
          state.customInput,
          problemCode: problemCode,
        ),
      );

  /// يرسل الحل للتحكيم الكامل ويعرض الحكم النهائي.
  Future<void> submit() => _run(
        WorkspaceAction.submitting,
        () => _repository.submit(
          state.code,
          state.language.label,
          problemCode: problemCode,
        ),
      );

  /// ينفّذ عملية محكّم واحدة بأمان: يمنع التداخل، ويمسح النتيجة
  /// السابقة أثناء الانتظار، ويحوّل أي استثناء إلى نتيجة خطأ مفهومة،
  /// ولا يصدر حالة إذا أُغلق الـ Cubit أثناء انتظار العملية.
  Future<void> _run(
    WorkspaceAction action,
    Future<WorkspaceResult> Function() operation,
  ) async {
    if (state.action != WorkspaceAction.idle) return;
    emit(state.copyWith(action: action, result: null));
    try {
      final result = await operation();
      if (isClosed) return;
      emit(state.copyWith(action: WorkspaceAction.idle, result: result));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          action: WorkspaceAction.idle,
          result: const WorkspaceResult(
            output: 'حصلت مشكلة أثناء التشغيل. حاول مرة أخرى.',
            accepted: false,
            time: '0 ms',
            memory: '0 MB',
          ),
        ),
      );
    }
  }
}
