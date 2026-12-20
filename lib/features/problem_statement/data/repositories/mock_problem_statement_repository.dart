// Local mock implementation of the content of problem 1730C, "Largest sum with no two adjacent".
//
// The content matches the real Figma frame for the problem-explanation screen: an array of n
// elements, where each step takes the current element or skips it, taking two adjacent
// elements is forbidden, and the goal is the largest possible sum. The solution is DP with dp[i] defined as the best
// result up to element i, with the relation dp[i] = max(dp[i-1], dp[i-2] + a[i-1]).
// The example: [2, 7, 9, 3, 1], and the best sum is 2 + 9 + 1 = 12.

import '../../domain/entities/problem_statement.dart';
import '../../domain/repositories/problem_statement_repository.dart';

/// Mock content source that returns a fixed problem 1730C from memory.
class MockProblemStatementRepository implements ProblemStatementRepository {
  /// Const constructor, because the implementation holds no mutable state.
  const MockProblemStatementRepository();

  /// The full problem content as shown on screen, unchanged between calls.
  static const _statement = ProblemStatement(
    title: 'أكبر مجموع من غير تجاور',
    description:
        'عندك مصفوفة a فيها n عنصر. عاوز تختار مجموعة عناصر منها بحيث لا يكون أي عنصرين مختارين متجاورين في المصفوفة، ويكون مجموع العناصر المختارة أكبر ما يمكن. تقدر تسيب أي عنصر، ومش لازم تختار أي عنصر أصلًا لو كل القيم سالبة، وساعتها الإجابة صفر.',
    codeLabel: '1730C',
    rating: 1730,
    timeLimit: '2s',
    memoryLimit: '256MB',
    tags: ['DP'],
    inputSpec:
        'السطر الأول فيه العدد n (عدد العناصر). السطر الثاني فيه n عدد صحيح a[1..n]، وهي قيم العناصر بالترتيب.',
    outputSpec: 'اطبع عددًا واحدًا: أكبر مجموع ممكن لعناصر غير متجاورة.',
    sampleInput: '5\n2 7 9 3 1',
    sampleOutput: '12',
    sampleExplanation:
        'أفضل اختيار هو 2 + 9 + 1 = 12، ولا يوجد عنصران مختاران متجاوران. أي اختيار آخر مجموعه أقل، مثل 7 + 3 = 10.',
    constraints:
        '1 ≤ n ≤ 2·10^5 ، وقيم العناصر بين ‎-10^9‎ و10^9، فالمجموع قد يتجاوز int واستخدم long long.',
    hints: [
      'عند كل عنصر عندك قراران بس: تاخده أو تسيبه. فكّر في أفضل نتيجة بعد ما تعدّي أول i عناصر.',
      'عرّف dp[i] كأكبر مجموع من أول i عناصر، وdp[0] = 0 قبل أي عنصر.',
      'dp[i] = max(dp[i-1] , dp[i-2] + a[i]) لأن أخذ العنصر يمنع أخذ جاره السابق.',
      'الحل الكامل: املأ dp من الشمال لليمين بمعادلة القرارين واطبع dp[n]، واستخدم long long.'
    ],
    starterCpp: r'''#include <bits/stdc++.h>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int n;
    if (!(cin >> n)) return 0;
    vector<long long> a(n + 1);
    for (int i = 1; i <= n; i++) cin >> a[i];

    // dp[i]: أكبر مجموع من أول i عناصر من غير تجاور
    vector<long long> dp(n + 1, 0);
    for (int i = 1; i <= n; i++) {
        // اكتب هنا قرار العنصر a[i]: تسيبه فتفضل dp[i-1]،
        // أو تاخده مع dp[i-2]، وخد الأكبر في dp[i]
    }
    cout << dp[n] << "\n";
    return 0;
}''',
    starterPython: r'''import sys

def main():
    data = list(map(int, sys.stdin.read().split()))
    if not data:
        return
    n, a = data[0], data[1:1 + data[0]]
    # dp[i]: أكبر مجموع من أول i عناصر من غير تجاور
    dp = [0] * (n + 1)
    for i in range(1, n + 1):
        pass  # اكتب هنا قرار العنصر a[i-1]: تسيبه أو تاخده مع dp[i-2]
    print(dp[n])

if __name__ == "__main__":
    main()''',
    solutionCpp: r'''#include <bits/stdc++.h>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int n;
    if (!(cin >> n)) return 0;
    vector<long long> a(n + 1);
    for (int i = 1; i <= n; i++) cin >> a[i];

    // dp[i]: أكبر مجموع من أول i عناصر من غير تجاور
    vector<long long> dp(n + 1, 0);
    for (int i = 1; i <= n; i++) {
        long long skip = dp[i - 1];              // نسيب a[i]
        long long take = a[i] + (i >= 2 ? dp[i - 2] : 0);  // ناخده
        dp[i] = max(skip, take);
    }
    cout << dp[n] << "\n";
    return 0;
}''',
    solutionPython: r'''import sys

def main():
    data = list(map(int, sys.stdin.read().split()))
    if not data:
        return
    n, a = data[0], data[1:1 + data[0]]
    # dp[i]: أكبر مجموع من أول i عناصر من غير تجاور
    dp = [0] * (n + 1)
    for i in range(1, n + 1):
        take = a[i - 1] + (dp[i - 2] if i >= 2 else 0)
        dp[i] = max(dp[i - 1], take)
    print(dp[n])

if __name__ == "__main__":
    main()''',
    steps: [
      // Step one: understand the problem statement before any algorithm.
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
      // Step two: turn the statement into a DP model.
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
      // Step three: why does this DP relation work?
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
      // Step four: implement the relation in code.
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
    referenceCode: r'''#include <bits/stdc++.h>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int n;
    if (!(cin >> n)) return 0;
    vector<long long> a(n + 1);
    for (int i = 1; i <= n; i++) cin >> a[i];

    // dp[i]: أكبر مجموع من أول i عناصر من غير تجاور
    vector<long long> dp(n + 1, 0);
    for (int i = 1; i <= n; i++) {
        // اكتب هنا قرار العنصر a[i]: تسيبه فتفضل dp[i-1]،
        // أو تاخده مع dp[i-2]، وخد الأكبر في dp[i]
    }
    cout << dp[n] << "
";
    return 0;
}''',
    mistakes: [
      CommonMistake(text: 'نسيان حالة n = 1', result: 'WA'),
      CommonMistake(text: 'استخدام int بدل long long', result: 'WA'),
      CommonMistake(text: 'بداية dp من غير dp[0]', result: 'WA'),
    ],
    quickRule: 'قراران عند كل عنصر (تاخده أو تتخطاه) يعني DP غالبًا.',
  );

  /// Returns the problem content immediately, with no network wait.
  @override
  Future<ProblemStatement> getStatement(String problemId) async => _statement;
}
