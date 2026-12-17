// محاكاة محلية للمحكّم (Judge) لتجربة مساحة الكود دون خادم.
//
// مهم أن يكون واضحًا: هذه المحاكاة لا تنفّذ كود المستخدم فعليًّا.
// تشغيل الأمثلة يتحقق فقط أن الحل مكتوب وليس قالب البداية، ثم يعيد
// ناتج المثال الأول الصحيح (7). الإدخال المخصص يُحلَّل هنا في Dart
// وتُحسب أقصر مسافة بـ Dijkstra فعلًا، فيكون الناتج صحيحًا للإدخال
// المكتوب. الإرسال يبحث عن علامات استخدام قائمة الأولوية في الكود
// بحسب اللغة. عند ربط محكّم حقيقي يُستبدل هذا التنفيذ وحده.

import '../../domain/entities/workspace_result.dart';
import '../../domain/repositories/workspace_repository.dart';

/// تنفيذ تجريبي لعقد مساحة الكود، بتأخير قصير يحاكي زمن المحكّم.
class MockWorkspaceRepository implements WorkspaceRepository {
  /// منشئ ثابت، لأن التنفيذ لا يحمل أي حالة متغيّرة.
  const MockWorkspaceRepository();

  /// هل الحل ما يزال قالب البداية أو فارغًا فلا يصح تشغيله؟
  ///
  /// قالب البداية يحمل كلمة TODO في تعليقه، فوجودها يعني أن المستخدم
  /// لم يكتب الحل بعد، وكذلك النص الفارغ تمامًا.
  bool _isIncomplete(String code) =>
      code.trim().isEmpty || code.contains('TODO');

  /// نتيجة موحّدة لحالة الحل غير المكتمل، برسالة عربية واضحة.
  WorkspaceResult _incompleteResult() => const WorkspaceResult(
        output: 'الحل لسه مش مكتمل. كمّل الكود مكان TODO وبعدين شغّل.',
        accepted: false,
        time: '0 ms',
        memory: '0 MB',
      );

  /// يشغّل الأمثلة محاكاةً: حل مكتمل يعني ناتج المثال الأول الصحيح.
  @override
  Future<WorkspaceResult> runSamples(String code, String language) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (_isIncomplete(code)) return _incompleteResult();
    return const WorkspaceResult(
      output: '7',
      accepted: true,
      time: '0.02 s',
      memory: '4.8 MB',
    );
  }

  /// يشغّل الإدخال المخصص: يحلّله ويحسب أقصر مسافة بـ Dijkstra فعلًا.
  ///
  /// صيغة الإدخال المتوقعة: n m، ثم m سطرًا كل منها u v w، ثم s t.
  /// أي نقص أو قيمة خارج النطاق أو وزن سالب يعيد رسالة خطأ في الصيغة
  /// بدل نتيجة مضللة، لأن Dijkstra لا تعمل مع الأوزان السالبة.
  @override
  Future<WorkspaceResult> runCustom(
    String code,
    String language,
    String input,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (_isIncomplete(code)) return _incompleteResult();
    final answer = _shortestPath(input);
    if (answer == null) {
      return const WorkspaceResult(
        output: 'صيغة الإدخال مش مظبوطة. اكتب n m، وبعدها m طريق u v w '
            'بأوزان موجبة، وفي الآخر s t.',
        accepted: false,
        time: '0 ms',
        memory: '0 MB',
      );
    }
    return WorkspaceResult(
      output: '$answer',
      accepted: true,
      time: '0.01 s',
      memory: '4.2 MB',
    );
  }

  /// يحاكي الإرسال للتحكيم بالبحث عن علامات الحل الصحيح في الكود.
  ///
  /// الحل المتوقع يستخدم قائمة أولوية، وعلامتها تختلف باختلاف اللغة:
  /// priority_queue في C++، وheapq في Python، وPriorityQueue في Java.
  @override
  Future<WorkspaceResult> submit(String code, String language) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (_isIncomplete(code)) return _incompleteResult();
    final marker = switch (language) {
      'Python 3' => 'heapq',
      'Java' => 'PriorityQueue',
      _ => 'priority_queue',
    };
    final accepted = code.contains(marker);
    return WorkspaceResult(
      output: accepted
          ? 'Accepted — جميع الاختبارات اجتازت الحل.'
          : 'Wrong Answer — راجع استخدام قائمة الأولوية في Dijkstra.',
      accepted: accepted,
      time: '42 ms',
      memory: '8.1 MB',
    );
  }

  /// يحسب أقصر مسافة من إدخال نصي بـ Dijkstra، أو null عند خطأ الصيغة.
  ///
  /// التنفيذ هنا بسيط باختيار العقدة الأقرب كل مرة دون قائمة أولوية،
  /// وهو كافٍ لأحجام الإدخال المخصص الصغيرة في التجربة. الطرق غير
  /// موجّهة كما في نص المسألة، فتُضاف الحافة في الاتجاهين.
  int? _shortestPath(String input) {
    // تحويل كل كلمات الإدخال إلى أعداد صحيحة، وفشل أي كلمة يعني خطأ.
    final numbers = <int>[];
    for (final word in input.trim().split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      final value = int.tryParse(word);
      if (value == null) return null;
      numbers.add(value);
    }
    // الحد الأدنى: n وm وسطرا البداية والهدف، أي أربعة أعداد على الأقل.
    if (numbers.length < 4) return null;
    final n = numbers[0];
    final m = numbers[1];
    if (n < 1 || m < 0) return null;
    // العدد الكلي المتوقع: عددان، ثم ثلاثة لكل طريق، ثم البداية والهدف.
    if (numbers.length != 2 + m * 3 + 2) return null;

    // بناء قائمة الجيران مع التحقق من نطاق العقد وإيجابية الأوزان.
    final adjacency = List.generate(n + 1, (_) => <(int, int)>[]);
    var index = 2;
    for (var i = 0; i < m; i++) {
      final u = numbers[index++];
      final v = numbers[index++];
      final w = numbers[index++];
      if (u < 1 || u > n || v < 1 || v > n || w < 0) return null;
      adjacency[u].add((v, w));
      adjacency[v].add((u, w));
    }
    final start = numbers[index++];
    final target = numbers[index];
    if (start < 1 || start > n || target < 1 || target > n) return null;

    // Dijkstra: مسافات تبدأ بما لا نهاية عدا البداية، وكل مرة نثبّت
    // العقدة غير المثبّتة صاحبة أصغر مسافة ونحدّث جيرانها.
    const infinity = 1 << 60;
    final distance = List.filled(n + 1, infinity);
    final settled = List.filled(n + 1, false);
    distance[start] = 0;
    for (var step = 0; step < n; step++) {
      var current = -1;
      for (var node = 1; node <= n; node++) {
        if (!settled[node] &&
            (current == -1 || distance[node] < distance[current])) {
          current = node;
        }
      }
      if (current == -1 || distance[current] == infinity) break;
      settled[current] = true;
      for (final (neighbor, weight) in adjacency[current]) {
        final candidate = distance[current] + weight;
        if (candidate < distance[neighbor]) {
          distance[neighbor] = candidate;
        }
      }
    }
    // مسافة لا نهائية للهدف تعني غياب أي طريق، والمطلوب طباعة -1.
    return distance[target] == infinity ? -1 : distance[target];
  }
}
