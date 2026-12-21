// Actually executing the student's code through the public Judge0 CE service.
//
// The service is free with no key and allows browser requests (open CORS),
// but it is public and shared: it may slow down, stop, or impose usage
// limits. So every failure is shown to the student explicitly with a retry
// option, and there is no fallback simulation pretending to be a verdict.

import 'dart:convert';

import 'package:http/http.dart' as http;

/// One execution result as returned by the execution service.
class CodeRunResult {
  const CodeRunResult({
    required this.stdout,
    required this.stderr,
    required this.compileOutput,
    required this.statusId,
    required this.statusDescription,
    required this.timeSeconds,
    required this.memoryKb,
    this.source = 'judge0',
  });

  /// The program's standard output.
  final String stdout;

  /// Runtime errors.
  final String stderr;

  /// Compile errors, if any.
  final String compileOutput;

  /// Judge0 status ID: 3 accepted, 5 time limit exceeded, 6 compile error.
  final int statusId;

  /// Status description as returned by the service.
  final String statusDescription;

  /// Execution time in seconds as measured by the service.
  final double? timeSeconds;

  /// Memory in kilobytes as measured by the service.
  final int? memoryKb;

  /// Which service produced this result: 'judge0' or 'codapi'. Codapi's
  /// duration is whole-sandbox wall time (compile and startup included),
  /// not comparable to Judge0's execution time, so callers must not
  /// record it as a judge runtime.
  final String source;

  /// Whether [timeSeconds] is only an approximate wall-clock duration
  /// rather than a comparable judge execution time.
  bool get timeIsApproximate => source != 'judge0';

  /// Whether execution finished successfully with no compile, runtime, or time error.
  bool get ranOk => statusId == 3;

  /// Whether the status is a compile error.
  bool get isCompileError => statusId == 6;

  /// Whether the status is time limit exceeded.
  bool get isTimeLimit => statusId == 5;
}

/// Failure of the execution service itself: network, usage limit, or invalid response.
class CodeRunnerException implements Exception {
  const CodeRunnerException(this.message);

  /// A clear Arabic message shown to the student with a retry button.
  final String message;

  @override
  String toString() => message;
}

/// Code-execution contract, replaceable in tests with a fake runner.
abstract interface class CodeRunner {
  /// Runs [code] in [language] on [stdin] and returns the real result.
  ///
  /// [language] is the language display name: C++17, C++20, Java, or Python,
  /// or the route values cpp/java/python.
  Future<CodeRunResult> run({
    required String code,
    required String language,
    required String stdin,
  });
}

/// Public Judge0 CE runner: one request per run, waiting for the result.
class Judge0CodeRunner implements CodeRunner {
  Judge0CodeRunner({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Public service URL; no key and no secret in the client.
  static const _endpoint =
      'https://ce.judge0.com/submissions?base64_encoded=false&wait=true';

  /// Judge0 language IDs: C++ GCC 14, Java JDK 17, and Python 3.11.
  static int languageIdFor(String language) {
    final name = language.toLowerCase();
    if (name.contains('java')) return 91;
    if (name.contains('python') || name == 'py') return 92;
    return 105;
  }

  /// Normalize output for comparison: unify line endings and trim outer
  /// whitespace and trailing spaces per line, so a correct solution does not fail on formatting.
  static String normalizeOutput(String value) => value
      .replaceAll('\r\n', '\n')
      .split('\n')
      .map((line) => line.trim().replaceAll(RegExp(r'\s+'), ' '))
      .join('\n')
      .trim();

  @override
  Future<CodeRunResult> run({
    required String code,
    required String language,
    required String stdin,
  }) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse(_endpoint),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'language_id': languageIdFor(language),
              'source_code': code,
              'stdin': stdin,
              // Reasonable limits for a shared public service and to prevent infinite loops.
              'cpu_time_limit': 2,
              'wall_time_limit': 5,
              'memory_limit': 262144,
            }),
          )
          .timeout(const Duration(seconds: 30));
    } catch (_) {
      throw const CodeRunnerException(
        'تعذر الوصول لخدمة تنفيذ الكود. تأكد من الشبكة وحاول مرة أخرى.',
      );
    }
    if (response.statusCode == 429) {
      throw const CodeRunnerException(
        'خدمة تنفيذ الكود وصلت لحد الاستخدام المؤقت. انتظر قليلًا وحاول مرة أخرى.',
      );
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw CodeRunnerException(
        'خدمة تنفيذ الكود ردت بخطأ (${response.statusCode}). حاول مرة أخرى.',
      );
    }
    final Map<String, dynamic> body;
    try {
      body = (jsonDecode(response.body) as Map).map(
        (key, value) => MapEntry('$key', value),
      );
    } catch (_) {
      throw const CodeRunnerException(
        'رد خدمة تنفيذ الكود غير مفهوم. حاول مرة أخرى.',
      );
    }
    final status = ((body['status'] as Map?) ?? const {})
        .map((key, value) => MapEntry('$key', value));
    return CodeRunResult(
      stdout: (body['stdout'] as String?) ?? '',
      stderr: (body['stderr'] as String?) ?? '',
      compileOutput: (body['compile_output'] as String?) ?? '',
      statusId: (status['id'] as num?)?.toInt() ?? 0,
      statusDescription: (status['description'] as String?) ?? '',
      timeSeconds: double.tryParse('${body['time'] ?? ''}'),
      memoryKb: (body['memory'] as num?)?.toInt(),
    );
  }
}

/// Public Codapi runner: a free service with no key and open CORS, acting as
/// a fallback when Judge0 is down. It does not accept stdin directly, so we embed
/// the input in a small per-language wrapper that routes it to the program's input
/// before running the student's code as-is, so the student reads from System.in,
/// cin, or sys.stdin as usual without knowing anything about the wrapper.
class CodapiCodeRunner implements CodeRunner {
  CodapiCodeRunner({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Public service URL; no key and no secret in the client.
  static const _endpoint = 'https://api.codapi.org/v1/exec';

  /// Codapi sandbox name for each language.
  static String sandboxFor(String language) {
    final name = language.toLowerCase();
    if (name.contains('java')) return 'java';
    if (name.contains('python') || name == 'py') return 'python';
    return 'cpp';
  }

  /// Wrap the student's code in a wrapper that routes its standard input to the
  /// attached input file, so the student reads as usual without changing their code.
  ///
  /// Python: replace sys.stdin with the input file before the student's code.
  /// C++: a static initializer redirects stdin to the file before main, and stays
  /// effective even with ios::sync_with_stdio in the student's code.
  /// Java: rename the student's Main class to SlovacSolution and add a Main
  /// wrapper class that sets System.in to the file then calls the solution,
  /// keeping the student's imports at the top.
  static String wrapWithStdin(String code, String language, String stdin) {
    switch (sandboxFor(language)) {
      case 'python':
        return 'import sys as _slovac_sys\n'
            '_slovac_sys.stdin = open("input.txt")\n'
            '$code';
      case 'java':
        final imports = RegExp(r'^\s*import\s+[^;]+;', multiLine: true)
            .allMatches(code)
            .map((m) => m.group(0)!.trim())
            .join('\n');
        final body = code
            .replaceAll(RegExp(r'^\s*import\s+[^;]+;', multiLine: true), '')
            .replaceAll(RegExp(r'\bMain\b'), 'SlovacSolution');
        return '$imports\n'
            'public class Main {\n'
            '    public static void main(String[] args) throws Exception {\n'
            '        System.setIn(new java.io.FileInputStream("input.txt"));\n'
            '        SlovacSolution.main(args);\n'
            '    }\n'
            '}\n'
            '$body';
      default:
        return '#include <bits/stdc++.h>\n'
            'namespace { struct SlovacStdin { SlovacStdin() { '
            'std::freopen("input.txt", "r", stdin); } } slovacStdin; }\n'
            '$code';
    }
  }

  /// Classify a Codapi error from stderr text: timeout, compile, or runtime.
  static int _statusIdFor(String stderr) {
    final text = stderr.toLowerCase();
    if (text.contains('timeout')) return 5;
    if (text.contains('syntaxerror') ||
        text.contains('indentationerror') ||
        text.contains('error:') ||
        text.contains('errors')) {
      return 6;
    }
    return 11;
  }

  @override
  Future<CodeRunResult> run({
    required String code,
    required String language,
    required String stdin,
  }) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse(_endpoint),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'sandbox': sandboxFor(language),
              'command': 'run',
              'files': {
                '': wrapWithStdin(code, language, stdin),
                'input.txt': stdin,
              },
            }),
          )
          .timeout(const Duration(seconds: 45));
    } catch (_) {
      throw const CodeRunnerException(
        'تعذر الوصول لخدمة تنفيذ الكود. تأكد من الشبكة وحاول مرة أخرى.',
      );
    }
    if (response.statusCode == 429) {
      throw const CodeRunnerException(
        'خدمة تنفيذ الكود وصلت لحد الاستخدام المؤقت. انتظر قليلًا وحاول مرة أخرى.',
      );
    }
    if (response.statusCode != 200) {
      throw CodeRunnerException(
        'خدمة تنفيذ الكود ردت بخطأ (${response.statusCode}). حاول مرة أخرى.',
      );
    }
    final Map<String, dynamic> body;
    try {
      body = (jsonDecode(response.body) as Map).map(
        (key, value) => MapEntry('$key', value),
      );
    } catch (_) {
      throw const CodeRunnerException(
        'رد خدمة تنفيذ الكود غير مفهوم. حاول مرة أخرى.',
      );
    }
    final ok = body['ok'] == true;
    final stderr = (body['stderr'] as String?) ?? '';
    final statusId = ok ? 3 : _statusIdFor(stderr);
    return CodeRunResult(
      stdout: (body['stdout'] as String?) ?? '',
      stderr: statusId == 6 ? '' : stderr,
      compileOutput: statusId == 6 ? stderr : '',
      statusId: statusId,
      statusDescription: ok ? 'Accepted' : stderr.split('\n').first,
      // Codapi duration is sandbox wall time in milliseconds; a missing
      // value stays null instead of becoming a fake zero.
      timeSeconds: (body['duration'] as num?) == null
          ? null
          : (body['duration'] as num) / 1000,
      memoryKb: null,
      source: 'codapi',
    );
  }
}

/// Input-size guard shared by both execution services: oversized code
/// or stdin is rejected locally instead of abusing a free public API.
void guardRunSize(String code, String stdin) {
  if (code.length > 65536) {
    throw const CodeRunnerException(
      'الكود أطول من الحد المسموح (64 ألف حرف). اختصره وحاول تاني.',
    );
  }
  if (stdin.length > 32768) {
    throw const CodeRunnerException(
      'الإدخال أطول من الحد المسموح (32 ألف حرف). اختصره وحاول تاني.',
    );
  }
}

/// Runner with fallback: tries the primary, and when the service itself fails
/// tries the backup, so judging does not break when one public service goes down.
/// Errors in the student's own code (compile or runtime) are real results, not retried.
class FallbackCodeRunner implements CodeRunner {
  FallbackCodeRunner(this._primary, this._fallback);

  final CodeRunner _primary;
  final CodeRunner _fallback;

  @override
  Future<CodeRunResult> run({
    required String code,
    required String language,
    required String stdin,
  }) async {
    guardRunSize(code, stdin);
    try {
      return await _primary.run(code: code, language: language, stdin: stdin);
    } on CodeRunnerException {
      return _fallback.run(code: code, language: language, stdin: stdin);
    }
  }
}

/// The site's default runner: Judge0 first, Codapi as fallback when it is down.
CodeRunner defaultCodeRunner() =>
    FallbackCodeRunner(Judge0CodeRunner(), CodapiCodeRunner());
