// إدارة حالة مساحة الكود: اللغة ونص الحل والتلميحات ونتائج المحكّم.
//
// الـ Cubit يحتفظ بلغة البرمجة المختارة ونص الكود والإدخال المخصص
// وعدد التلميحات المكشوفة وآخر نتيجة، وينفّذ التشغيل والإرسال عبر
// مستودع المحكّم. قوالب البداية والحلول الكاملة لكل لغة معرّفة هنا
// لأن تبديل اللغة والتصفير وكشف التلميح الرابع كلها قرارات حالة.
// الشاشة تعرض الحالة وترسل أفعال المستخدم فقط.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/mock_workspace_repository.dart';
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
        CodeLanguage.python => 'Python 3',
        CodeLanguage.java => 'Java',
      };

  /// اسم الملف الافتراضي للغة، يظهر بجانب عدد أسطر الكود.
  String get fileName => switch (this) {
        CodeLanguage.cpp17 || CodeLanguage.cpp20 => 'main.cpp',
        CodeLanguage.python => 'main.py',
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
  /// ينشئ الحالة الافتراضية: C++17 بقالب بدايتها، وإدخال مخصص
  /// بمثال Figma الجاهز، وبلا نتيجة أو تلميحات مكشوفة.
  const WorkspaceState({
    this.language = CodeLanguage.cpp17,
    this.code = WorkspaceCubit.cppStarter,
    this.customInput = '3 2\n1 2 4\n2 3 4\n1 3',
    this.result,
    this.action = WorkspaceAction.idle,
    this.hints = 0,
    this.codeRevision = 0,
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
    );
  }

  /// قيمة حراسة داخلية تعني إبقاء النتيجة الحالية كما هي.
  static const Object _keepResult = Object();

  /// الحقول التي تُبنى عليها مساواة حالتين.
  @override
  List<Object?> get props =>
      [language, code, customInput, result, action, hints, codeRevision];
}

/// منطق مساحة الكود: تحرير الحل والتلميحات والتشغيل والإرسال.
class WorkspaceCubit extends Cubit<WorkspaceState> {
  /// ينشئ الـ Cubit بحالته الافتراضية دون أي عملية جارية.
  ///
  /// المستودع قابل للحقن للاختبارات أو ربط محكّم حقيقي،
  /// وافتراضيًّا هو المحاكاة المحلية.
  WorkspaceCubit([
    WorkspaceRepository repository = const MockWorkspaceRepository(),
  ])  : _repository = repository,
        super(const WorkspaceState());

  /// مصدر عمليات المحكّم عبر العقد فقط.
  final WorkspaceRepository _repository;

  /// قالب بداية C++ كما في Figma: قراءة n وm وتعليق مكان الحل،
  /// في اثني عشر سطرًا بالضبط كما يظهر في شريط المحرر.
  static const cppStarter = '#include <bits/stdc++.h>\n'
      'using namespace std;\n'
      '\n'
      'int main() {\n'
      '    ios::sync_with_stdio(false);\n'
      '    cin.tie(nullptr);\n'
      '    int n, m;\n'
      '    cin >> n >> m;\n'
      '    // اقرأ الطرق وابنِ الجراف هنا\n'
      '    // TODO: نفّذ Dijkstra واطبع أقل وقت\n'
      '    return 0;\n'
      '}';

  /// قالب بداية Python: دالة main فارغة مكان الحل.
  static const pythonStarter = 'import sys\n'
      'import heapq\n'
      '\n'
      'def main():\n'
      '    data = list(map(int, sys.stdin.read().split()))\n'
      '    # TODO: ابنِ الجراف ونفّذ Dijkstra واطبع أقل وقت\n'
      '    pass\n'
      '\n'
      'if __name__ == "__main__":\n'
      '    main()';

  /// قالب بداية Java: كلاس Main ودالة main فارغة مكان الحل.
  static const javaStarter = 'import java.util.*;\n'
      '\n'
      'public class Main {\n'
      '    public static void main(String[] args) {\n'
      '        Scanner sc = new Scanner(System.in);\n'
      '        // TODO: اقرأ الطرق ونفّذ Dijkstra واطبع أقل وقت\n'
      '    }\n'
      '}';

  /// حل C++ الكامل الذي ينزّل في المحرر عند كشف التلميح الرابع.
  static const cppSolution = '#include <bits/stdc++.h>\n'
      'using namespace std;\n'
      '\n'
      'int main() {\n'
      '    ios::sync_with_stdio(false);\n'
      '    cin.tie(nullptr);\n'
      '\n'
      '    int n, m;\n'
      '    if (!(cin >> n >> m)) return 0;\n'
      '    vector<vector<pair<int, int>>> adj(n + 1);\n'
      '    for (int i = 0; i < m; i++) {\n'
      '        int u, v, w;\n'
      '        cin >> u >> v >> w;\n'
      '        adj[u].push_back({v, w});\n'
      '        adj[v].push_back({u, w});\n'
      '    }\n'
      '    int s, t;\n'
      '    cin >> s >> t;\n'
      '\n'
      '    const long long INF = (long long)4e18;\n'
      '    vector<long long> dist(n + 1, INF);\n'
      '    dist[s] = 0;\n'
      '    using pli = pair<long long, int>;\n'
      '    priority_queue<pli, vector<pli>, greater<pli>> pq;\n'
      '    pq.push({0, s});\n'
      '    while (!pq.empty()) {\n'
      '        auto [d, u] = pq.top();\n'
      '        pq.pop();\n'
      '        if (d != dist[u]) continue;\n'
      '        for (auto [v, w] : adj[u]) {\n'
      '            if (dist[v] > d + w) {\n'
      '                dist[v] = d + w;\n'
      '                pq.push({dist[v], v});\n'
      '            }\n'
      '        }\n'
      '    }\n'
      '    cout << (dist[t] == INF ? -1 : dist[t]) << "\\n";\n'
      '    return 0;\n'
      '}';

  /// حل Python الكامل الذي ينزّل في المحرر عند كشف التلميح الرابع.
  static const pythonSolution = 'import sys\n'
      'import heapq\n'
      '\n'
      'def main():\n'
      '    data = list(map(int, sys.stdin.read().split()))\n'
      '    if not data:\n'
      '        return\n'
      '    it = iter(data)\n'
      '    n = next(it); m = next(it)\n'
      '    adj = [[] for _ in range(n + 1)]\n'
      '    for _ in range(m):\n'
      '        u = next(it); v = next(it); w = next(it)\n'
      '        adj[u].append((v, w))\n'
      '        adj[v].append((u, w))\n'
      '    s = next(it); t = next(it)\n'
      '    INF = 10 ** 18\n'
      '    dist = [INF] * (n + 1)\n'
      '    dist[s] = 0\n'
      '    pq = [(0, s)]\n'
      '    while pq:\n'
      '        d, u = heapq.heappop(pq)\n'
      '        if d != dist[u]:\n'
      '            continue\n'
      '        for v, w in adj[u]:\n'
      '            if dist[v] > d + w:\n'
      '                dist[v] = d + w\n'
      '                heapq.heappush(pq, (dist[v], v))\n'
      '    print(-1 if dist[t] == INF else dist[t])\n'
      '\n'
      'if __name__ == "__main__":\n'
      '    main()';

  /// حل Java الكامل الذي ينزّل في المحرر عند كشف التلميح الرابع.
  static const javaSolution = 'import java.util.*;\n'
      '\n'
      'public class Main {\n'
      '    public static void main(String[] args) {\n'
      '        Scanner sc = new Scanner(System.in);\n'
      '        if (!sc.hasNextInt()) return;\n'
      '        int n = sc.nextInt();\n'
      '        int m = sc.nextInt();\n'
      '        List<List<int[]>> adj = new ArrayList<>();\n'
      '        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());\n'
      '        for (int i = 0; i < m; i++) {\n'
      '            int u = sc.nextInt();\n'
      '            int v = sc.nextInt();\n'
      '            int w = sc.nextInt();\n'
      '            adj.get(u).add(new int[]{v, w});\n'
      '            adj.get(v).add(new int[]{u, w});\n'
      '        }\n'
      '        int s = sc.nextInt();\n'
      '        int t = sc.nextInt();\n'
      '        long[] dist = new long[n + 1];\n'
      '        Arrays.fill(dist, Long.MAX_VALUE);\n'
      '        dist[s] = 0;\n'
      '        PriorityQueue<long[]> pq =\n'
      '            new PriorityQueue<>(Comparator.comparingLong(a -> a[0]));\n'
      '        pq.add(new long[]{0, s});\n'
      '        while (!pq.isEmpty()) {\n'
      '            long[] cur = pq.poll();\n'
      '            long d = cur[0];\n'
      '            int u = (int) cur[1];\n'
      '            if (d != dist[u]) continue;\n'
      '            for (int[] e : adj.get(u)) {\n'
      '                int v = e[0];\n'
      '                long nd = d + e[1];\n'
      '                if (nd < dist[v]) {\n'
      '                    dist[v] = nd;\n'
      '                    pq.add(new long[]{nd, v});\n'
      '                }\n'
      '            }\n'
      '        }\n'
      '        System.out.println(\n'
      '            dist[t] == Long.MAX_VALUE ? -1 : dist[t]);\n'
      '    }\n'
      '}';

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
  static const _starters = {cppStarter, pythonStarter, javaStarter};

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
    final untouched = _starters.contains(state.code);
    emit(
      state.copyWith(
        language: value,
        code: untouched ? starterFor(value) : state.code,
        codeRevision: untouched ? state.codeRevision + 1 : state.codeRevision,
      ),
    );
  }

  /// يصفّر المحرر إلى قالب بداية اللغة الحالية ويمسح آخر نتيجة.
  void reset() {
    emit(
      state.copyWith(
        code: starterFor(state.language),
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
          code: solutionFor(state.language),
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
        () => _repository.runSamples(state.code, state.language.label),
      );

  /// يشغّل الحل على الإدخال المخصص الحالي ويعرض النتيجة.
  Future<void> runCustom() => _run(
        WorkspaceAction.running,
        () => _repository.runCustom(
          state.code,
          state.language.label,
          state.customInput,
        ),
      );

  /// يرسل الحل للتحكيم الكامل ويعرض الحكم النهائي.
  Future<void> submit() => _run(
        WorkspaceAction.submitting,
        () => _repository.submit(state.code, state.language.label),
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
