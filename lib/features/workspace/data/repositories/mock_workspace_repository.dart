// Local simulation of the judge, for trying the code workspace without a server.
//
// Important to be clear: this simulation does not actually run the user's code.
// Running the examples only checks that the solution is written and is not a starter template with the Arabic "write here" placeholder, then
// returns the correct example output (12). Custom input is parsed here in Dart
// and the largest sum with no two adjacent is actually computed with DP, so the output is correct
// for the typed input. Submission looks for signs of DP use in the code according to
// the language. When a real judge is wired up, only this implementation is replaced.

import '../../domain/entities/workspace_result.dart';
import '../../domain/repositories/workspace_repository.dart';

/// Mock implementation of the code-workspace contract, with a short delay simulating judge time.
class MockWorkspaceRepository implements WorkspaceRepository {
  /// Const constructor, because the implementation holds no mutable state.
  const MockWorkspaceRepository();

  /// Whether the solution is still a starter template with the Arabic "write here" placeholder or empty, so it cannot be run.
  bool _isIncomplete(String code) =>
      code.trim().isEmpty || code.contains('TODO') || code.contains('اكتب هنا');

  /// A unified result for the incomplete-solution state, with a clear Arabic message.
  WorkspaceResult _incompleteResult() => const WorkspaceResult(
        output:
            'الحل لسه مش مكتمل. كمّل خطوة الحل مكان تعليق «اكتب هنا» وبعدين شغّل.',
        accepted: false,
        time: '0 ms',
        memory: '0 MB',
      );

  /// Runs the examples in simulation: a complete solution means the correct example output, 12.
  @override
  Future<WorkspaceResult> runSamples(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (_isIncomplete(code)) return _incompleteResult();
    if (problemCode != '1730C') {
      // For the other problems, the simulation only checks the solution's completeness and structure,
      // and says so explicitly instead of claiming real execution.
      final ok = _looksComplete(code, language);
      return WorkspaceResult(
        output: ok
            ? 'محاكاة محلية: الحل مكتمل البنية. الحكم النهائي يحتاج خادم تحكيم حقيقي.'
            : 'محاكاة محلية: الحل ناقص بنية أساسية (قراءة مدخلات أو طباعة ناتج).',
        accepted: ok,
        time: '0.01s',
        memory: '4 MB',
      );
    }
    return const WorkspaceResult(
      output: '12',
      accepted: true,
      time: '0.42s',
      memory: '18 MB',
    );
  }

  /// Runs the custom input: parses it and actually computes the largest sum with no two adjacent.
  ///
  /// Expected input format: n on the first line, then n numbers. Any shortage or non-numeric
  /// value returns a format error message instead of a misleading result.
  @override
  Future<WorkspaceResult> runCustom(
    String code,
    String language,
    String input, {
    String problemCode = '1730C',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (_isIncomplete(code)) return _incompleteResult();
    if (problemCode != '1730C') {
      return const WorkspaceResult(
        output:
            'الإدخال المخصص يُحسب فعليًا لمسألة 1730C فقط في المحاكاة الحالية. لباقي المسائل استخدم Run وSubmit كفحص بنية حتى يصل خادم التحكيم.',
        accepted: false,
        time: '0 ms',
        memory: '0 MB',
      );
    }
    final answer = _maxNonAdjacentSum(input);
    if (answer == null) {
      return const WorkspaceResult(
        output: 'صيغة الإدخال مش مظبوطة. اكتب n في أول سطر، وبعدها n عدد.',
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

  /// Simulates submission for judging by looking for a DP marker in the code.
  ///
  /// The expected solution builds a dp array, so its marker is the word dp in all three languages.
  @override
  Future<WorkspaceResult> submit(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (_isIncomplete(code)) return _incompleteResult();
    final accepted = problemCode == '1730C'
        ? code.contains('dp')
        : _looksComplete(code, language);
    return WorkspaceResult(
      output: accepted
          ? (problemCode == '1730C'
              ? 'Accepted — جميع اختبارات المحاكاة اجتازت الحل.'
              : 'Accepted (محاكاة محلية) — بنية الحل مكتملة، والتسليم اتسجل في حسابك.')
          : 'Wrong Answer — الحل ناقص أو لا يطابق فكرة المسألة. راجع الشرح البصري والتلميحات.',
      accepted: accepted,
      time: '0.42s',
      memory: '18 MB',
    );
  }

  /// Computes the largest sum with no two adjacent from text input, or null on a format error.
  ///
  /// dp[i] is the best result up to element i: either skip it so dp[i-1] remains, or
  /// take it with the best before its predecessor, dp[i-2] + a[i-1].
  int? _maxNonAdjacentSum(String input) {
    final numbers = <int>[];
    for (final word in input.trim().split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      final value = int.tryParse(word);
      if (value == null) return null;
      numbers.add(value);
    }
    if (numbers.length < 2) return null;
    final n = numbers[0];
    if (n < 1 || numbers.length != n + 1) return null;
    final a = numbers.sublist(1);
    final dp = List<int>.filled(n + 1, 0);
    for (var i = 1; i <= n; i++) {
      final take = (i >= 2 ? dp[i - 2] : 0) + a[i - 1];
      dp[i] = dp[i - 1] > take ? dp[i - 1] : take;
    }
    return dp[n];
  }

  /// A simple structure check for the other problems in the local simulation.
  bool _looksComplete(String code, String language) {
    final hasInput = code.contains('cin') ||
        code.contains('input') ||
        code.contains('Scanner') ||
        code.contains('readline') ||
        code.contains('sys.stdin');
    final hasOutput = code.contains('cout') ||
        code.contains('print') ||
        code.contains('System.out');
    return hasInput && hasOutput && code.trim().length > 80;
  }
}
