// تنفيذ تجريبي محلي لمحتوى مسألة «أكبر مجموع من غير تجاور» 1730C.
//
// المحتوى مطابق لفريم Figma الحقيقي لشاشة شرح المسألة: مصفوفة من n
// عنصر، وكل خطوة تأخذ العنصر الحالي أو تتخطاه، وممنوع أخذ عنصرين
// متجاورين، والمطلوب أكبر مجموع ممكن. الحل DP بتعريف dp[i] أفضل
// نتيجة حتى العنصر i، وعلاقته dp[i] = max(dp[i-1], dp[i-2] + a[i-1]).
// المثال: [2, 7, 9, 3, 1] وأفضل مجموع 2 + 9 + 1 = 12.

import '../../domain/entities/problem_statement.dart';
import '../../domain/repositories/problem_statement_repository.dart';

/// مصدر محتوى تجريبي يُرجع مسألة 1730C ثابتة من الذاكرة.
class MockProblemStatementRepository implements ProblemStatementRepository {
  /// منشئ ثابت، لأن التنفيذ لا يحمل أي حالة متغيّرة.
  const MockProblemStatementRepository();

  /// محتوى المسألة الكامل كما يظهر في الشاشة، بلا أي تغيير بين النداءات.
  static const _statement = ProblemStatement(
    title: 'أكبر مجموع من غير تجاور',
    description: 'عندك مصفوفة من n عنصر. في كل خطوة تقدر تاخد العنصر '
        'الحالي أو تتخطاه، وممنوع تاخد عنصرين متجاورين. هات أكبر '
        'مجموع ممكن.',
    codeLabel: '1730C',
    rating: 1730,
    timeLimit: '2s',
    memoryLimit: '256MB',
    tags: ['DP'],
    inputSpec: 'المدخلات: n وبعدها n عدد. اطبع أكبر مجموع من غير تجاور.',
    steps: [
      // الخطوة الأولى: فهم نص المسألة قبل أي خوارزمية.
      ExplanationStep(
        title: 'معنى النص',
        frames: [
          ExplanationFrame(
            heading: '1 — معنى النص',
            body: 'عندنا مصفوفة، وعاوزين نختار عناصر منها بشرط ألا يكون '
                'أي عنصرين مختارين متجاورين، وبأكبر مجموع ممكن.',
            scene: VisualScene(kind: 'dp_array', data: {
              'kind': 'dp_array',
              'values': [2, 7, 9, 3, 1],
              'cursor': -1,
              'dp': [null, null, null, null, null, null],
              'chosen': <int>[],
              'rejected': <int>[],
              'formula': 'ممنوع اختيار جارين معًا'
            }),
          ),
        ],
      ),
      // الخطوة الثانية: تحويل النص إلى نموذج DP.
      ExplanationStep(
        title: 'تحويله لموديل',
        frames: [
          ExplanationFrame(
            heading: '2 — تحويله لموديل',
            body: 'نعرّف dp[i] بأنها أفضل نتيجة حتى العنصر i، فتصبح '
                'المسألة حساب dp[n] من قيم أصغر منها.',
            scene: VisualScene(kind: 'dp_array', data: {
              'kind': 'dp_array',
              'values': [2, 7, 9, 3, 1],
              'cursor': -1,
              'dp': [0, null, null, null, null, null],
              'chosen': <int>[],
              'rejected': <int>[],
              'formula': 'dp[0] = 0'
            }),
          ),
        ],
      ),
      // الخطوة الثالثة: لماذا تنجح علاقة DP هذه؟
      ExplanationStep(
        title: 'ليه الطريقة دي؟',
        frames: [
          ExplanationFrame(
            heading: '3 — ليه الطريقة دي؟',
            body: 'dp[i] = max(dp[i-1], dp[i-2] + a[i-1]) لأن عند كل '
                'عنصر قراران فقط: تتخطاه أو تأخذه مع ما قبل سابقه.',
            scene: VisualScene(kind: 'dp_array', data: {
              'kind': 'dp_array',
              'values': [2, 7, 9, 3, 1],
              'cursor': 2,
              'dp': [0, 2, 7, 11, null, null],
              'chosen': [0, 2],
              'rejected': [1],
              'formula': 'max(7 , 2 + 9) = 11'
            }),
          ),
        ],
      ),
      // الخطوة الرابعة: تنفيذ العلاقة في كود.
      ExplanationStep(
        title: 'التنفيذ',
        frames: [
          ExplanationFrame(
            heading: '4 — التنفيذ',
            body: 'نملأ dp من اليسار إلى اليمين بحلقة واحدة، والجواب '
                'الأخير هو dp[n]، بزمن O(n) وذاكرة O(n).',
            scene: VisualScene(kind: 'dp_array', data: {
              'kind': 'dp_array',
              'values': [2, 7, 9, 3, 1],
              'cursor': 4,
              'dp': [0, 2, 7, 11, 11, 12],
              'chosen': [0, 2, 4],
              'rejected': [1, 3],
              'formula': '2 + 9 + 1 = 12'
            }),
          ),
        ],
      ),
    ],
    referenceCode: 'long long dp[n+1] = {0};\n'
        'for (int i = 1; i <= n; i++)\n'
        '  dp[i] = max(dp[i-1],\n'
        '              dp[i-2] + a[i-1]);\n'
        'cout << dp[n];',
    mistakes: [
      CommonMistake(text: 'نسيان حالة n = 1', result: 'WA'),
      CommonMistake(text: 'استخدام int بدل long long', result: 'WA'),
      CommonMistake(text: 'بداية dp من غير dp[0]', result: 'WA'),
    ],
    quickRule: 'قراران عند كل عنصر (تاخده أو تتخطاه) يعني DP غالبًا.',
  );

  /// يُرجع محتوى المسألة فورًا دون أي انتظار شبكة.
  @override
  Future<ProblemStatement> getStatement(String problemId) async => _statement;
}
