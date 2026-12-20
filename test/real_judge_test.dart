// Tests for the real judge and hands-on practice without hitting the
// network: a mock HTTP client simulating Judge0 responses, and mock lesson data.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:slovac/core/code_runner/code_runner.dart';

import 'learning_path_test.dart' show FixtureLearningRepository;

void main() {
  group('Judge0CodeRunner', () {
    test('يرسل معرفات لغات Judge0 الصحيحة للغات الثلاث', () async {
      final sent = <int>[];
      final runner = Judge0CodeRunner(
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map;
          sent.add(body['language_id'] as int);
          return http.Response(
            jsonEncode({
              'stdout': '7\n',
              'stderr': null,
              'compile_output': null,
              'status': {'id': 3, 'description': 'Accepted'},
              'time': '0.010',
              'memory': 1024,
            }),
            200,
          );
        }),
      );
      for (final language in ['cpp', 'java', 'python']) {
        final run = await runner.run(code: 'x', language: language, stdin: '');
        expect(run.ranOk, isTrue);
        expect(run.stdout, '7\n');
      }
      // C++ GCC 14.1, Java JDK 17, and Python 3.11 on Judge0 CE.
      expect(sent, [105, 91, 92]);
    });

    test('خطأ الترجمة وتجاوز الوقت يظهران بحالتهما الحقيقية', () async {
      var call = 0;
      final runner = Judge0CodeRunner(
        client: MockClient((request) async {
          call++;
          return http.Response(
            jsonEncode(call == 1
                ? {
                    'stdout': null,
                    'stderr': null,
                    'compile_output': 'error: expected ;',
                    'status': {'id': 6, 'description': 'Compilation Error'},
                    'time': null,
                    'memory': null,
                  }
                : {
                    'stdout': null,
                    'stderr': null,
                    'compile_output': null,
                    'status': {'id': 5, 'description': 'Time Limit Exceeded'},
                    'time': '2.001',
                    'memory': 2048,
                  }),
            200,
          );
        }),
      );
      final ce = await runner.run(code: 'x', language: 'cpp', stdin: '');
      expect(ce.isCompileError, isTrue);
      expect(ce.compileOutput, contains('error'));
      final tle = await runner.run(code: 'x', language: 'cpp', stdin: '');
      expect(tle.isTimeLimit, isTrue);
    });

    test('فشل الخدمة خطأ صريح لا نتيجة مزيفة', () async {
      final runner = Judge0CodeRunner(
        client: MockClient((request) async => http.Response('busy', 429)),
      );
      expect(
        () => runner.run(code: 'x', language: 'python', stdin: ''),
        throwsA(isA<CodeRunnerException>()),
      );
    });

    test('تطبيع الناتج يتجاهل المسافات الطرفية فقط', () {
      expect(Judge0CodeRunner.normalizeOutput(' 7 \n\n'), '7');
      expect(Judge0CodeRunner.normalizeOutput('4  3\n1 '), '4 3\n1');
      expect(
        Judge0CodeRunner.normalizeOutput('7'),
        isNot(Judge0CodeRunner.normalizeOutput('8')),
      );
    });
  });

  test('كل درس من الـ26 له تدريب عملي كامل باللغات الثلاث', () async {
    final lessons = await FixtureLearningRepository().getLessons();
    expect(lessons.length, 26);
    for (final lesson in lessons) {
      final practice = lesson.practice;
      expect(practice, isNotNull, reason: lesson.slug);
      expect(practice!.task.length, greaterThan(10), reason: lesson.slug);
      expect(practice.expectedOutput, isNotEmpty, reason: lesson.slug);
      expect(practice.starters.length, 3, reason: lesson.slug);
      for (final starter in practice.starters.values) {
        expect(starter, isNotEmpty, reason: lesson.slug);
      }
    }
  });

  test('إتمام التدريب يُحفظ في تقدم الدرس', () async {
    final repository = FixtureLearningRepository();
    await repository.markPracticeCompleted('loops', code: 'print(8)');
    expect(repository.practiceSaved['loops'], 'print(8)');
    expect(await repository.getCompletedSlugs(), contains('loops'));
  });
}
