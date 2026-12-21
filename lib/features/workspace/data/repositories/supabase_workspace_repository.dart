// Code workspace: real execution and judging through the public Judge0 CE service,
// each problem's test cases from the database, and every submission really recorded
// in the submissions table with its verdict, language, code, and time, feeding
// the Problems, Dashboard, Analysis, and Team screens.
//
// No simulation here: when the execution service fails, an explicit error is shown to the student
// and no fake verdict is recorded.

import '../../../../core/code_runner/code_runner.dart';
import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/workspace_result.dart';
import '../../domain/repositories/workspace_repository.dart';

/// One test case for the problem, from the database.
class _TestCase {
  const _TestCase(this.input, this.expected, this.isSample);

  /// The case's input.
  final String input;

  /// The expected output from a correct solution.
  final String expected;

  /// Whether the case is the problem's example shown to the student.
  final bool isSample;
}

/// A real judge with submissions recorded in the database.
class SupabaseWorkspaceRepository implements WorkspaceRepository {
  SupabaseWorkspaceRepository({CodeRunner? runner})
      : _runner = runner ?? defaultCodeRunner();

  /// The actual code executor.
  final CodeRunner _runner;

  @override
  Future<WorkspaceResult> runSamples(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async {
    final cases = await _loadCases(problemCode);
    final sample = cases.firstWhere(
      (c) => c.isSample,
      orElse: () => cases.first,
    );
    final run = await _runner.run(
      code: code,
      language: language,
      stdin: sample.input,
    );
    return _describeRun(run, expected: sample.expected);
  }

  @override
  Future<WorkspaceResult> runCustom(
    String code,
    String language,
    String input, {
    String problemCode = '1730C',
  }) async {
    final run = await _runner.run(
      code: code,
      language: language,
      stdin: input,
    );
    return _describeRun(run);
  }

  @override
  Future<WorkspaceResult> submit(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async {
    final cases = await _loadCases(problemCode);
    var passed = 0;
    // Judge runtime is the slowest single case, never the sum over
    // cases (summing inflated every recorded time roughly 4x).
    int? maxMs;
    int? maxMemoryKb;
    WorkspaceResult? failure;
    // The cases run in parallel so the student does not wait for four sequential
    // rounds on a slow public service, and the verdict checks them in order.
    final runs = await Future.wait([
      for (final testCase in cases)
        _runner.run(code: code, language: language, stdin: testCase.input),
    ]);
    for (var i = 0; i < cases.length; i++) {
      final run = runs[i];
      // Only comparable judge times count; Codapi wall time would
      // pollute the recorded runtime and fastest-solve stats.
      if (!run.timeIsApproximate && run.timeSeconds != null) {
        final ms = (run.timeSeconds! * 1000).round();
        if (maxMs == null || ms > maxMs) maxMs = ms;
      }
      if (run.memoryKb != null &&
          (maxMemoryKb == null || run.memoryKb! > maxMemoryKb)) {
        maxMemoryKb = run.memoryKb;
      }
      if (run.isCompileError) {
        failure = _result(
          verdict: 'CE',
          accepted: false,
          output:
              'Compilation Error — الكود لم يترجم:\n${run.compileOutput.trim()}',
          passed: passed,
          total: cases.length,
          totalMs: maxMs,
          memoryKb: maxMemoryKb,
        );
        break;
      }
      if (run.isTimeLimit) {
        failure = _result(
          verdict: 'TLE',
          accepted: false,
          output:
              'Time Limit Exceeded — الحل تجاوز حد الوقت في الحالة ${i + 1} من ${cases.length}. راجع تعقيد الحل.',
          passed: passed,
          total: cases.length,
          totalMs: maxMs,
          memoryKb: maxMemoryKb,
        );
        break;
      }
      if (!run.ranOk) {
        failure = _result(
          verdict: 'RE',
          accepted: false,
          output:
              'Runtime Error — الحل وقع أثناء التشغيل في الحالة ${i + 1} من ${cases.length}:\n${run.stderr.trim()}',
          passed: passed,
          total: cases.length,
          totalMs: maxMs,
          memoryKb: maxMemoryKb,
        );
        break;
      }
      if (Judge0CodeRunner.normalizeOutput(run.stdout) !=
          Judge0CodeRunner.normalizeOutput(cases[i].expected)) {
        failure = _result(
          verdict: 'WA',
          accepted: false,
          output:
              'Wrong Answer — الناتج لا يطابق المتوقع في الحالة ${i + 1} من ${cases.length}. راجع الشرح البصري والتلميحات وجرّب إدخالًا مخصصًا.',
          passed: passed,
          total: cases.length,
          totalMs: maxMs,
          memoryKb: maxMemoryKb,
        );
        break;
      }
      passed++;
    }
    final result = failure ??
        _result(
          verdict: 'AC',
          accepted: true,
          output:
              'Accepted — الحل اجتاز حالات الاختبار كلها (${cases.length} من ${cases.length}).',
          passed: passed,
          total: cases.length,
          totalMs: maxMs,
          memoryKb: maxMemoryKb,
        );
    await _recordSubmission(code, language, result, problemCode);
    return result;
  }

  /// Loads the problem's test cases through a dedicated database function;
  /// the table itself has no client read policy, and the cases never appear in the UI.
  Future<List<_TestCase>> _loadCases(String problemCode) async {
    if (!SupabaseConfig.isReady) {
      throw const CodeRunnerException(
        'تعذر تحميل حالات اختبار المسألة. حاول مرة أخرى.',
      );
    }
    try {
      final rows = await SupabaseConfig.client.rpc(
        'get_problem_test_cases',
        params: {'p_code': problemCode},
      ) as List;
      final cases = [
        for (final raw in rows)
          () {
            final row = (raw as Map).map((k, v) => MapEntry('$k', v));
            return _TestCase(
              (row['input'] as String?) ?? '',
              (row['expected_output'] as String?) ?? '',
              row['is_sample'] == true,
            );
          }(),
      ];
      if (cases.isEmpty) {
        throw const CodeRunnerException(
          'لا توجد حالات اختبار لهذه المسألة بعد.',
        );
      }
      return cases;
    } on CodeRunnerException {
      rethrow;
    } catch (_) {
      throw const CodeRunnerException(
        'تعذر تحميل حالات اختبار المسألة. تأكد من تسجيل الدخول والشبكة وحاول مرة أخرى.',
      );
    }
  }

  /// Describes one run's result: the actual output and any errors, compared
  /// with the expected example when running the examples.
  WorkspaceResult _describeRun(CodeRunResult run, {String? expected}) {
    final totalMs =
        run.timeSeconds == null ? null : (run.timeSeconds! * 1000).round();
    if (run.isCompileError) {
      return _result(
        verdict: 'CE',
        accepted: false,
        output:
            'Compilation Error — الكود لم يترجم:\n${run.compileOutput.trim()}',
        totalMs: totalMs,
        memoryKb: run.memoryKb,
      );
    }
    if (run.isTimeLimit) {
      return _result(
        verdict: 'TLE',
        accepted: false,
        output: 'Time Limit Exceeded — الكود تجاوز حد الوقت. راجع الحلقات.',
        totalMs: totalMs,
        memoryKb: run.memoryKb,
      );
    }
    if (!run.ranOk) {
      return _result(
        verdict: 'RE',
        accepted: false,
        output:
            'Runtime Error — الكود وقع أثناء التشغيل:\n${run.stderr.trim()}',
        totalMs: totalMs,
        memoryKb: run.memoryKb,
      );
    }
    final stdout = run.stdout.trimRight();
    if (expected == null) {
      return _result(
        verdict: 'RUN',
        accepted: true,
        output: stdout.isEmpty ? '(لا ناتج)' : stdout,
        totalMs: totalMs,
        memoryKb: run.memoryKb,
      );
    }
    final matches = Judge0CodeRunner.normalizeOutput(stdout) ==
        Judge0CodeRunner.normalizeOutput(expected);
    return _result(
      verdict: matches ? 'AC' : 'WA',
      accepted: matches,
      output: matches
          ? stdout
          : 'ناتجك:\n${stdout.isEmpty ? '(لا ناتج)' : stdout}\nالمتوقع في المثال:\n$expected',
      passed: matches ? 1 : 0,
      total: 1,
      totalMs: totalMs,
      memoryKb: run.memoryKb,
    );
  }

  /// Builds a result with unified display formats for time and memory.
  /// Missing measurements display as a dash, never as a fake zero.
  WorkspaceResult _result({
    required String verdict,
    required bool accepted,
    required String output,
    int? passed,
    int? total,
    required int? totalMs,
    required int? memoryKb,
  }) =>
      WorkspaceResult(
        output: output,
        accepted: accepted,
        verdict: verdict,
        passedTests: passed,
        totalTests: total,
        runtimeMs: totalMs,
        time: totalMs == null
            ? '—'
            : totalMs >= 1000
                ? '${(totalMs / 1000).toStringAsFixed(2)} s'
                : '$totalMs ms',
        memory: memoryKb == null
            ? '—'
            : '${(memoryKb / 1024).toStringAsFixed(1)} MB',
      );

  /// Saves the submission in submissions for the signed-in user only, with its real verdict.
  Future<void> _recordSubmission(
    String code,
    String language,
    WorkspaceResult result,
    String problemCode,
  ) async {
    if (!SupabaseConfig.isSignedIn) return;
    try {
      final client = SupabaseConfig.client;
      final problem = await client
          .from('problems')
          .select('id')
          .eq('code', problemCode)
          .maybeSingle();
      await client.from('submissions').insert({
        'user_id': SupabaseConfig.currentUser!.id,
        'problem_id': problem?['id'],
        'language': language,
        'code': code,
        'verdict': result.verdict.isEmpty
            ? (result.accepted ? 'AC' : 'WA')
            : result.verdict,
        'runtime_ms': result.runtimeMs,
      });
    } catch (_) {
      // Recording failure is deliberately silent so the judge's verdict is not lost to the user.
    }
  }
}
