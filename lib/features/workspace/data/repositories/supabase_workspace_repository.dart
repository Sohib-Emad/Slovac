// مساحة الكود: تنفيذ وحكم حقيقيان عبر خدمة Judge0 CE العامة،
// وحالات اختبار كل مسألة من قاعدة البيانات، وكل تسليم يُسجَّل
// حقيقيًا في جدول submissions بحكمه ولغته وكوده وزمنه، فتتغذى
// منه شاشات المسائل وDashboard وAnalysis والفريق.
//
// لا محاكاة هنا: عند فشل خدمة التنفيذ يظهر خطأ صريح للطالب
// ولا يُسجَّل أي حكم وهمي.

import '../../../../core/code_runner/code_runner.dart';
import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/workspace_result.dart';
import '../../domain/repositories/workspace_repository.dart';

/// حالة اختبار واحدة للمسألة من قاعدة البيانات.
class _TestCase {
  const _TestCase(this.input, this.expected, this.isSample);

  /// إدخال الحالة.
  final String input;

  /// الناتج المتوقع من الحل الصحيح.
  final String expected;

  /// هل الحالة هي مثال المسألة الظاهر للطالب؟
  final bool isSample;
}

/// محكّم حقيقي مع تسجيل التسليمات في قاعدة البيانات.
class SupabaseWorkspaceRepository implements WorkspaceRepository {
  SupabaseWorkspaceRepository({CodeRunner? runner})
      : _runner = runner ?? Judge0CodeRunner();

  /// منفّذ الكود الفعلي.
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
    var totalMs = 0;
    var maxMemoryKb = 0;
    WorkspaceResult? failure;
    for (var i = 0; i < cases.length; i++) {
      final run = await _runner.run(
        code: code,
        language: language,
        stdin: cases[i].input,
      );
      totalMs += ((run.timeSeconds ?? 0) * 1000).round();
      if ((run.memoryKb ?? 0) > maxMemoryKb) maxMemoryKb = run.memoryKb!;
      if (run.isCompileError) {
        failure = _result(
          verdict: 'CE',
          accepted: false,
          output:
              'Compilation Error — الكود لم يترجم:\n${run.compileOutput.trim()}',
          passed: passed,
          total: cases.length,
          totalMs: totalMs,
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
          totalMs: totalMs,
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
          totalMs: totalMs,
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
          totalMs: totalMs,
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
          totalMs: totalMs,
          memoryKb: maxMemoryKb,
        );
    await _recordSubmission(code, language, result, problemCode);
    return result;
  }

  /// تحميل حالات اختبار المسألة عبر دالة قاعدة بيانات مخصصة؛
  /// الجدول نفسه بلا سياسة قراءة للعميل، والحالات لا تظهر في الواجهة.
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

  /// وصف نتيجة تشغيل واحد: الناتج الفعلي وأي أخطاء، ومقارنته
  /// بالمثال المتوقع عند تشغيل الأمثلة.
  WorkspaceResult _describeRun(CodeRunResult run, {String? expected}) {
    final totalMs = ((run.timeSeconds ?? 0) * 1000).round();
    if (run.isCompileError) {
      return _result(
        verdict: 'CE',
        accepted: false,
        output:
            'Compilation Error — الكود لم يترجم:\n${run.compileOutput.trim()}',
        totalMs: totalMs,
        memoryKb: run.memoryKb ?? 0,
      );
    }
    if (run.isTimeLimit) {
      return _result(
        verdict: 'TLE',
        accepted: false,
        output: 'Time Limit Exceeded — الكود تجاوز حد الوقت. راجع الحلقات.',
        totalMs: totalMs,
        memoryKb: run.memoryKb ?? 0,
      );
    }
    if (!run.ranOk) {
      return _result(
        verdict: 'RE',
        accepted: false,
        output:
            'Runtime Error — الكود وقع أثناء التشغيل:\n${run.stderr.trim()}',
        totalMs: totalMs,
        memoryKb: run.memoryKb ?? 0,
      );
    }
    final stdout = run.stdout.trimRight();
    if (expected == null) {
      return _result(
        verdict: 'RUN',
        accepted: true,
        output: stdout.isEmpty ? '(لا ناتج)' : stdout,
        totalMs: totalMs,
        memoryKb: run.memoryKb ?? 0,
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
      memoryKb: run.memoryKb ?? 0,
    );
  }

  /// بناء نتيجة بصيغ عرض موحدة للوقت والذاكرة.
  WorkspaceResult _result({
    required String verdict,
    required bool accepted,
    required String output,
    int? passed,
    int? total,
    required int totalMs,
    required int memoryKb,
  }) =>
      WorkspaceResult(
        output: output,
        accepted: accepted,
        verdict: verdict,
        passedTests: passed,
        totalTests: total,
        runtimeMs: totalMs,
        time: totalMs >= 1000
            ? '${(totalMs / 1000).toStringAsFixed(2)} s'
            : '$totalMs ms',
        memory: '${(memoryKb / 1024).toStringAsFixed(1)} MB',
      );

  /// حفظ التسليم في submissions للمستخدم المسجّل فقط، بحكمه الحقيقي.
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
      // فشل التسجيل صامت عمدًا حتى لا يضيع حكم المحكّم عن المستخدم.
    }
  }
}
