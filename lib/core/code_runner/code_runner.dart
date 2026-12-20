// تنفيذ كود الطالب فعليًا عبر خدمة Judge0 CE العامة.
//
// الخدمة مجانية وبلا مفتاح، وتسمح بطلبات المتصفح (CORS مفتوح)،
// لكنها عامة ومشتركة: قد تبطأ أو تتوقف أو تفرض حدودًا على
// الاستخدام. لذلك كل فشل يظهر للطالب صراحة مع إمكانية إعادة
// المحاولة، ولا توجد أي محاكاة بديلة تتظاهر بأنها حكم.

import 'dart:convert';

import 'package:http/http.dart' as http;

/// نتيجة تنفيذ واحدة كما أعادتها خدمة التنفيذ.
class CodeRunResult {
  const CodeRunResult({
    required this.stdout,
    required this.stderr,
    required this.compileOutput,
    required this.statusId,
    required this.statusDescription,
    required this.timeSeconds,
    required this.memoryKb,
  });

  /// الناتج القياسي للبرنامج.
  final String stdout;

  /// أخطاء وقت التشغيل.
  final String stderr;

  /// أخطاء الترجمة إن وجدت.
  final String compileOutput;

  /// رقم حالة Judge0: 3 مقبول، 5 تجاوز الوقت، 6 خطأ ترجمة.
  final int statusId;

  /// وصف الحالة كما أعادته الخدمة.
  final String statusDescription;

  /// زمن التنفيذ بالثواني كما قاسته الخدمة.
  final double? timeSeconds;

  /// الذاكرة بالكيلوبايت كما قاستها الخدمة.
  final int? memoryKb;

  /// هل انتهى التنفيذ بنجاح دون خطأ ترجمة أو تشغيل أو وقت؟
  bool get ranOk => statusId == 3;

  /// هل الحالة خطأ ترجمة؟
  bool get isCompileError => statusId == 6;

  /// هل الحالة تجاوز حد الوقت؟
  bool get isTimeLimit => statusId == 5;
}

/// فشل خدمة التنفيذ نفسها: شبكة أو حد استخدام أو رد غير صالح.
class CodeRunnerException implements Exception {
  const CodeRunnerException(this.message);

  /// رسالة عربية صريحة تظهر للطالب مع زر إعادة محاولة.
  final String message;

  @override
  String toString() => message;
}

/// عقد تنفيذ الكود، قابل للاستبدال في التيستات بمنفّذ وهمي.
abstract interface class CodeRunner {
  /// ينفّذ [code] بلغة [language] على [stdin] ويعيد النتيجة الحقيقية.
  ///
  /// [language] اسم عرض اللغة: C++17 أو C++20 أو Java أو Python،
  /// أو قيم المسار cpp/java/python.
  Future<CodeRunResult> run({
    required String code,
    required String language,
    required String stdin,
  });
}

/// منفّذ Judge0 CE العام: طلب واحد لكل تشغيل مع انتظار النتيجة.
class Judge0CodeRunner implements CodeRunner {
  Judge0CodeRunner({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// عنوان الخدمة العامة؛ لا مفتاح ولا سر في العميل.
  static const _endpoint =
      'https://ce.judge0.com/submissions?base64_encoded=false&wait=true';

  /// أرقام لغات Judge0: C++ GCC 14، وJava JDK 17، وPython 3.11.
  static int languageIdFor(String language) {
    final name = language.toLowerCase();
    if (name.contains('java')) return 91;
    if (name.contains('python') || name == 'py') return 92;
    return 105;
  }

  /// تطبيع الناتج للمقارنة: توحيد نهايات الأسطر وقص المسافات الطرفية
  /// ومسافات آخر كل سطر، حتى لا يفشل حل صحيح بفرق شكلي.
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
              // حدود معقولة لخدمة عامة مشتركة ولمنع حلقات لا نهائية.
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
