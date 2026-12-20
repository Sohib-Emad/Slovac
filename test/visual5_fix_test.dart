// Tests for the Run/Submit fix and the Accepted celebration:
// the Codapi fallback when Judge0 is down, an explicit service error,
// and confetti, then back to the dashboard, with proof shots in test/shots.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:slovac/core/code_runner/code_runner.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/workspace/domain/entities/workspace_result.dart';
import 'package:slovac/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:slovac/features/workspace/presentation/cubit/workspace_cubit.dart';
import 'package:slovac/features/workspace/presentation/pages/workspace_page.dart';

import 'problem_details_test.dart' show FixtureProblemRepository;

/// Mock judge repository: a successful Run and an accepted Submit with all cases passing.
class _FakeJudgeRepository implements WorkspaceRepository {
  @override
  Future<WorkspaceResult> runSamples(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async =>
      const WorkspaceResult(
        accepted: true,
        output: '2',
        time: '2100 ms',
        memory: '—',
        verdict: 'AC',
        passedTests: 1,
        totalTests: 1,
        runtimeMs: 2100,
      );

  @override
  Future<WorkspaceResult> runCustom(
    String code,
    String language,
    String input, {
    String problemCode = '1730C',
  }) =>
      runSamples(code, language, problemCode: problemCode);

  @override
  Future<WorkspaceResult> submit(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async =>
      const WorkspaceResult(
        accepted: true,
        output: 'Accepted — الحل اجتاز حالات الاختبار كلها (4 من 4).',
        time: '4200 ms',
        memory: '—',
        verdict: 'AC',
        passedTests: 4,
        totalTests: 4,
        runtimeMs: 4200,
      );
}

/// Repository that fails like a down execution service, to test the service-error display.
class _DownRepository implements WorkspaceRepository {
  @override
  Future<WorkspaceResult> runSamples(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async =>
      throw const CodeRunnerException('خدمة تنفيذ الكود ردت بخطأ (502).');

  @override
  Future<WorkspaceResult> runCustom(
    String code,
    String language,
    String input, {
    String problemCode = '1730C',
  }) =>
      runSamples(code, language, problemCode: problemCode);

  @override
  Future<WorkspaceResult> submit(
    String code,
    String language, {
    String problemCode = '1730C',
  }) =>
      runSamples(code, language, problemCode: problemCode);
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final (family, files) in [
      (
        'Cairo',
        [
          'Cairo-Regular',
          'Cairo-SemiBold',
          'Cairo-Bold',
          'Cairo-ExtraBold',
          'Cairo-Black',
        ],
      ),
      (
        'IBM Plex Sans Arabic',
        [
          'IBMPlexSansArabic-Regular',
          'IBMPlexSansArabic-Medium',
          'IBMPlexSansArabic-SemiBold',
          'IBMPlexSansArabic-Bold',
        ],
      ),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        final bytes = File('assets/google_fonts/$file.ttf').readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
      await loader.load();
    }
    for (final (family, file) in [
      ('monospace', 'Cairo-Regular'),
      ('Cairo_regular', 'Cairo-Regular'),
      ('Cairo_bold', 'Cairo-Bold'),
      ('Cairo_extrabold', 'Cairo-ExtraBold'),
      ('IBMPlexSansArabic_regular', 'IBMPlexSansArabic-Regular'),
      ('IBMPlexSansArabic_medium', 'IBMPlexSansArabic-Medium'),
      ('IBMPlexSansArabic_semibold', 'IBMPlexSansArabic-SemiBold'),
      ('IBMPlexSansArabic_bold', 'IBMPlexSansArabic-Bold'),
    ]) {
      final loader = FontLoader(family);
      final bytes = File('assets/google_fonts/$file.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      await loader.load();
    }
  });

  group('CodapiCodeRunner والبديل', () {
    test('يضمّن الإدخال في غلاف كل لغة دون تغيير منطق الحل', () {
      const stdin = '6 3\n1 2 4 7 8 10\n';
      final java = CodapiCodeRunner.wrapWithStdin(
        'import java.util.*;\npublic class Main { }',
        'Java',
        stdin,
      );
      expect(java, contains('System.setIn'));
      expect(java, contains('SlovacSolution'));
      expect(java, contains('input.txt'));
      final cpp =
          CodapiCodeRunner.wrapWithStdin('int main() {}', 'C++17', stdin);
      expect(cpp, contains('freopen'));
      final python =
          CodapiCodeRunner.wrapWithStdin('print(1)', 'Python', stdin);
      expect(python, contains('input.txt'));
    });

    test('عند سقوط Judge0 يعمل البديل ويصنّف الأخطاء', () async {
      final runner = FallbackCodeRunner(
        Judge0CodeRunner(
          client: MockClient((_) async => http.Response('bad gateway', 502)),
        ),
        CodapiCodeRunner(
          client: MockClient((request) async {
            final body = jsonDecode(request.body) as Map;
            expect(body['sandbox'], 'java');
            return http.Response(
              jsonEncode({
                'ok': true,
                'duration': 2100,
                'stdout': '2\n',
                'stderr': '',
              }),
              200,
            );
          }),
        ),
      );
      final run = await runner.run(
        code: 'public class Main {}',
        language: 'Java',
        stdin: '6 3\n1 2 4 7 8 10\n',
      );
      expect(run.ranOk, isTrue);
      expect(run.stdout, '2\n');

      final compile = CodapiCodeRunner(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'ok': false,
              'duration': 500,
              'stdout': '',
              'stderr': 'main.cpp:1:1: error: expected ;',
            }),
            200,
          ),
        ),
      );
      final ce = await compile.run(code: 'x', language: 'cpp', stdin: '');
      expect(ce.isCompileError, isTrue);
    });

    test('فشل الخدمة في الـ Cubit خطأ خدمة لا Not accepted', () async {
      final cubit = WorkspaceCubit(_DownRepository(), '1829G');
      addTearDown(cubit.close);
      await cubit.submit();
      expect(cubit.state.result?.verdict, 'SERVICE');
      expect(cubit.state.result?.output, contains('502'));
      expect(cubit.state.result?.output, contains('تاني'));
    });
  });

  Future<void> pumpWorkspace(
    WidgetTester tester, {
    required WorkspaceRepository repository,
  }) async {
    AppLocale.set('ar');
    tester.view.physicalSize = const Size(1600, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/workspace',
      routes: [
        GoRoute(
          path: '/workspace',
          builder: (_, __) => WorkspacePage(
            problemCode: '1829G',
            statementRepository: const FixtureProblemRepository(),
            workspaceRepository: repository,
          ),
        ),
        GoRoute(
          path: '/dashboard',
          builder: (_, __) => const Scaffold(body: Text('لوحة التحكم')),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: SlovacTheme.light, routerConfig: router),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 800));
  }

  testWidgets('shot visual5-run', (tester) async {
    await pumpWorkspace(tester, repository: _FakeJudgeRepository());
    await tester.tap(find.text('Run'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/visual5-run.png'),
    );
  });

  testWidgets('Accepted ينزّل قصاقيص ثم يرجع للوحة التحكم', (tester) async {
    await pumpWorkspace(tester, repository: _FakeJudgeRepository());
    await tester.tap(find.text('Submit'));
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('slovac-confetti')), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/visual5-ac-confetti.png'),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.text('لوحة التحكم'), findsOneWidget);
  });
}
