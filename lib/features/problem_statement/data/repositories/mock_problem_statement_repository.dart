// تنفيذ تجريبي محلي لمحتوى مسألة «أقل وقت للوصول» وشرحها البصري.
//
// المحتوى مطابق لفريم Figma رقم 02: مدينة من 5 محطات و8 طرق موزونة،
// والمطلوب أسرع طريق من المحطة 1 إلى المحطة 5، وحلّه Dijkstra لأن
// كل الأوزان موجبة. أوزان الطرق في الرسم: 1-2 بوقت 2، و1-3 بوقت 5،
// و2-3 بوقت 1، و2-4 بوقت 4، و2-5 بوقت 7، و3-4 بوقت 1، و3-5 بوقت 6،
// و4-5 بوقت 3. أقصر مسار هو 1 ← 2 ← 3 ← 4 ← 5 بمجموع 2+1+1+3 = 7،
// وهو نفس ناتج المثال الأول في شاشة مساحة الكود. المسافات النهائية
// من المحطة 1 هي: 1=0، 2=2، 3=3، 4=4، 5=7، وإطارات الشرح تعرض
// تثبيت العقد بهذا الترتيب التصاعدي كما تفعل الخوارزمية فعلًا.

import '../../domain/entities/problem_statement.dart';
import '../../domain/repositories/problem_statement_repository.dart';

/// مصدر محتوى تجريبي يُرجع مسألة «أقل وقت للوصول» ثابتة من الذاكرة.
class MockProblemStatementRepository implements ProblemStatementRepository {
  /// منشئ ثابت، لأن التنفيذ لا يحمل أي حالة متغيّرة.
  const MockProblemStatementRepository();

  /// محتوى المسألة الكامل كما يظهر في الشاشة، بلا أي تغيير بين النداءات.
  static const _statement = ProblemStatement(
    title: 'أقل وقت للوصول',
    description: 'مدينة فيها محطات وطرق، وكل طريق بياخد وقت. عاوزين أسرع طريق '
        'من المحطة 1 للمحطة n.',
    codeLabel: 'CF 20C',
    rating: 1500,
    timeLimit: '2s',
    memoryLimit: '256MB',
    tags: ['Graphs', 'Dijkstra', 'Shortest Path'],
    inputSpec: 'المدخلات: n m وبعدها m طريق بصيغة u v w، وفي الآخر s t. '
        'اطبع أقل وقت، أو -1 لو مفيش طريق.',
    steps: [
      // الخطوة الأولى: فهم نص المسألة قبل أي خوارزمية.
      ExplanationStep(
        title: 'معنى النص',
        frames: [
          ExplanationFrame(
            heading: '1 — معنى النص',
            body: 'عندنا 5 محطات. بنبدأ من المحطة 1 — الخضراء — وعاوزين '
                'نوصل للمحطة 5، اللي عليها دايرة لافندر، في أقل وقت ممكن.',
          ),
          ExplanationFrame(
            heading: '1 — معنى النص',
            body: 'كل خط بين محطتين هو طريق، والرقم اللي عليه هو الوقت اللي '
                'بياخده. الطريق يمشي في الاتجاهين بنفس الوقت، فمن 1 نقدر '
                'نروح لـ 2 في وقت 2 أو لـ 3 في وقت 5.',
            highlightedEdges: ['1-2', '1-3'],
          ),
          ExplanationFrame(
            heading: '1 — معنى النص',
            body: 'المطلوب أقل مجموع أوقات على الطريق كله، مش أقل عدد '
                'محطات. الطريق المباشر من 2 لـ 5 وقته 7 لوحده، فممكن '
                'طريق أطول في المحطات يكون أسرع في الوقت.',
            highlightedEdges: ['2-5'],
          ),
        ],
      ),
      // الخطوة الثانية: تحويل القصة إلى نموذج رسم بياني موزون.
      ExplanationStep(
        title: 'تحويله لموديل',
        frames: [
          ExplanationFrame(
            heading: '2 — تحويله لموديل',
            body: 'بنحوّل المدينة لرسم بياني: كل محطة عقدة، وكل طريق حافة '
                'وزنها هو الوقت. كده المسألة بقت: أقصر مسار من عقدة '
                'البداية لعقدة الهدف في رسم أوزانه موجبة.',
          ),
          ExplanationFrame(
            heading: '2 — تحويله لموديل',
            body: 'بنخزّن الرسم في قائمة جيران: لكل محطة قائمة بالمحطات '
                'المتصلة بيها ووقت كل طريق. مثلًا جيران 2 هم 1 بوقت 2، '
                'و3 بوقت 1، و4 بوقت 4، و5 بوقت 7.',
            highlightedEdges: ['1-2', '2-3', '2-4', '2-5'],
          ),
          ExplanationFrame(
            heading: '2 — تحويله لموديل',
            body: 'هنحتفظ لكل محطة بأفضل وقت معروف للوصول ليها، اسمه dist. '
                'في الأول dist للبداية صفر، ولباقي المحطات ما لا نهاية '
                'لأننا لسه ما وصلنالهاش.',
            settled: [1],
            distances: [-1, 0, -1, -1, -1, -1],
          ),
        ],
      ),
      // الخطوة الثالثة: لماذا Dijkstra، وتتبّع تثبيتها للعقد بالترتيب.
      ExplanationStep(
        title: 'ليه الطريقة دي',
        frames: [
          ExplanationFrame(
            heading: '3 — ليه الطريقة دي',
            body: 'الأوزان كلها موجبة، فخوارزمية Dijkstra هي المناسبة: كل '
                'مرة تثبّت المحطة صاحبة أصغر dist غير مثبّتة، لأن أي '
                'طريق بديل ليها هيكون أطول. من 1 بنحدّث جيرانها: '
                'dist[2] = 2 وdist[3] = 5.',
            settled: [1],
            distances: [-1, 0, 2, 5, -1, -1],
            highlightedEdges: ['1-2', '1-3'],
          ),
          ExplanationFrame(
            heading: '3 — ليه الطريقة دي',
            body: 'أصغر dist غير مثبّتة هي المحطة 2 بوقت 2، فتتثبّت. '
                'منها بنحسّن جيرانها: dist[3] بقت 3 بدل 5، وdist[4] = 6، '
                'وdist[5] = 9.',
            settled: [1, 2],
            distances: [-1, 0, 2, 3, 6, 9],
            highlightedEdges: ['2-3', '2-4', '2-5'],
          ),
          ExplanationFrame(
            heading: '3 — ليه الطريقة دي',
            body: 'بعدها تتثبّت 3 بوقت 3 فتحسّن dist[4] إلى 4، ثم تتثبّت 4 '
                'فتحسّن dist[5] إلى 7، وأخيرًا تتثبّت 5. النتيجة أقل '
                'وقت للوصول هو 7.',
            settled: [1, 2, 3, 4, 5],
            distances: [-1, 0, 2, 3, 4, 7],
            showFinalPath: true,
          ),
        ],
      ),
      // الخطوة الرابعة: تنفيذ الخوارزمية بكفاءة بقائمة أولوية.
      ExplanationStep(
        title: 'التنفيذ',
        frames: [
          ExplanationFrame(
            heading: '4 — التنفيذ',
            body: 'بنستخدم قائمة أولوية (priority queue) فيها أزواج '
                '(dist, node) مرتّبة بالأصغر أولًا، فكل مرة نسحب المحطة '
                'الأقرب غير المثبّتة مباشرة دون بحث في الكل.',
            settled: [1, 2],
            distances: [-1, 0, 2, 3, 6, 9],
          ),
          ExplanationFrame(
            heading: '4 — التنفيذ',
            body: 'لما نلاقي طريقًا أسرع لمحطة بندخلها القائمة من جديد، '
                'فقد تظهر المحطة أكثر من مرة. عند السحب نتجاهل أي نسخة '
                'قديمة قيمتها أكبر من dist المسجّلة.',
            settled: [1, 2, 3],
            distances: [-1, 0, 2, 3, 4, 9],
            highlightedEdges: ['3-4', '3-5'],
          ),
          ExplanationFrame(
            heading: '4 — التنفيذ',
            body: 'في الآخر نطبع dist[t]، أو -1 لو فضلت ما لا نهاية يعني '
                'مفيش طريق. التعقيد O((n + m) log n)، والمسار الأقصر '
                'هنا 1 ← 2 ← 3 ← 4 ← 5 بمجموع 7.',
            settled: [1, 2, 3, 4, 5],
            distances: [-1, 0, 2, 3, 4, 7],
            showFinalPath: true,
          ),
        ],
      ),
    ],
    referenceCode: '#include <bits/stdc++.h>\n'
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
        '}',
    mistakes: [
      CommonMistake(
        text: 'استخدام BFS بدل Dijkstra رغم اختلاف أوزان الطرق.',
        result: 'WA',
      ),
      CommonMistake(
        text: 'نسيان إضافة الطريق في الاتجاهين رغم إنه رايح جاي.',
        result: 'WA',
      ),
      CommonMistake(
        text: 'عدم تجاهل النسخ القديمة في قائمة الأولوية.',
        result: 'TLE',
      ),
      CommonMistake(
        text: 'تخزين المسافات في int مع أوزان كبيرة فتفيض القيمة.',
        result: 'WA',
      ),
      CommonMistake(
        text: 'طباعة قيمة ما لا نهاية بدل -1 عند غياب أي طريق.',
        result: 'WA',
      ),
    ],
    quickRule: 'قاعدة سريعة: أوزان موجبة مختلفة يبقى Dijkstra، وكل الأوزان '
        'متساوية يبقى BFS، وفيه أوزان سالبة يبقى Bellman-Ford.',
  );

  /// يُرجع محتوى المسألة الثابت فورًا دون أي انتظار شبكة.
  ///
  /// المعرّف [problemId] غير مستخدم في التنفيذ التجريبي لأن العيّنة
  /// مسألة واحدة، لكنه جزء من العقد لاستخدامه عند ربط API حقيقي.
  @override
  Future<ProblemStatement> getStatement(String problemId) async => _statement;
}
