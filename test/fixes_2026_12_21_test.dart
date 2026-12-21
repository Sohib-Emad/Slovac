// Regression tests for the 2026-12-21 fix list: real-time race clock,
// last-problem memory, link search, auth error clearing, onboarding
// handle prefill, race attempts in stats, honest judge numbers, and
// free practice for lessons without a practice record.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:slovac/core/code_runner/code_runner.dart';
import 'package:slovac/core/router/last_problem.dart';
import 'package:slovac/core/supabase/user_stats.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:slovac/features/learning/domain/entities/learning_lesson.dart';
import 'package:slovac/features/learning/domain/repositories/learning_repository.dart';
import 'package:slovac/features/learning/presentation/pages/lesson_page.dart';
import 'package:slovac/features/onboarding/domain/entities/training_plan.dart';
import 'package:slovac/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:slovac/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:slovac/features/problem_statement/domain/entities/problem_statement.dart';
import 'package:slovac/features/problems/domain/entities/problem.dart';
import 'package:slovac/features/problems/domain/repositories/problems_repository.dart';
import 'package:slovac/features/problems/presentation/cubit/problems_cubit.dart';
import 'package:slovac/features/race/data/repositories/mock_race_repository.dart';
import 'package:slovac/features/race/domain/entities/race.dart';
import 'package:slovac/features/race/presentation/cubit/race_cubit.dart';

class _FakeProblemsRepository implements ProblemsRepository {
  @override
  Future<List<Problem>> getProblems() async => const [
        Problem(
          id: '1730C',
          title: 'أكبر مجموع',
          topic: 'DP',
          rating: 1200,
          acceptance: 60,
          status: ProblemStatus.notTried,
          code: '1730C',
        ),
        Problem(
          id: '1791F',
          title: 'مكونات متصلة',
          topic: 'Graphs',
          rating: 1500,
          acceptance: 55,
          status: ProblemStatus.notTried,
          code: '1791F',
        ),
      ];
}

class _SavedHandleRepository implements OnboardingRepository {
  @override
  Future<String?> loadSavedHandle() async => 'sohib_cf';

  @override
  Future<TrainingPlan> createFirstPlan({
    required String handle,
    required String level,
    required int weeklyHours,
  }) async =>
      TrainingPlan(
        handle: handle,
        level: level,
        weeklyHours: weeklyHours,
        weeks: const [],
      );
}

/// One lesson with no practice record in the database.
class _NoPracticeRepository implements LearningRepository {
  @override
  Future<List<LearningLesson>> getLessons() async => const [
        LearningLesson(
          slug: 'free',
          stage: 'basics',
          unit: 'الوحدة 1',
          title: 'درس حر',
          goal: 'تجربة',
          frames: [
            ExplanationFrame(
              heading: 'مشهد',
              body: 'شرح',
              scene: VisualScene(kind: 'variables', data: {}),
            ),
          ],
          codeExamples: {ProgrammingLanguage.cpp: 'int x = 5;'},
          languageNotes: {},
          explanation: LessonExplanation(
            idea: 'فكرة',
            walkthrough: [],
            mistakes: [],
            exercise: 'اطبع رقمك المفضل',
          ),
          question: LessonQuestion(
            text: 'سؤال؟',
            options: ['أ', 'ب'],
            answer: 0,
            explanation: 'لأن',
          ),
        ),
      ];

  @override
  Future<Set<String>> getCompletedSlugs() async => const {};

  @override
  Future<void> markCompleted(String slug, {required bool correct}) async {}

  @override
  Future<void> markPracticeCompleted(
    String slug, {
    required String code,
  }) async {}

  @override
  Future<ProgrammingLanguage> getPreferredLanguage() async =>
      ProgrammingLanguage.cpp;

  @override
  Future<void> setPreferredLanguage(ProgrammingLanguage language) async {}
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('race clock follows real time and the configured duration', () async {
    var now = DateTime(2026, 12, 21, 22);
    final cubit = RaceCubit(
      repository: const MockRaceRepository(),
      durationSeconds: 90,
      clock: () => now,
    );
    addTearDown(cubit.close);
    expect(cubit.state.remainingSeconds, 90);
    cubit.start();
    // Countdown ticks are real timers; wait them out, then move the
    // wall clock instead of counting ticks.
    await Future<void>.delayed(const Duration(seconds: 4));
    expect(cubit.state.phase, RacePhase.running);
    now = now.add(const Duration(seconds: 30));
    cubit.refreshClock();
    expect(cubit.state.seconds, 30);
    expect(cubit.state.remainingSeconds, 60);
    // No fixed 75-second cap: still running at 80 seconds elapsed.
    now = now.add(const Duration(seconds: 50));
    cubit.refreshClock();
    expect(cubit.state.phase, RacePhase.running);
    expect(cubit.state.remainingSeconds, 10);
    // The configured duration ends the race.
    now = now.add(const Duration(seconds: 11));
    cubit.refreshClock();
    expect(cubit.state.phase, RacePhase.finished);
    expect(cubit.state.seconds, 90);
  });

  test('last problem is remembered instead of always 1730C', () {
    LastProblem.reset();
    expect(LastProblem.code, '1730C');
    LastProblem.remember('1791F');
    expect(LastProblem.code, '1791F');
    LastProblem.remember('');
    LastProblem.remember(null);
    expect(LastProblem.code, '1791F');
    LastProblem.reset();
  });

  test('problems search arriving in the link is applied', () async {
    final cubit = ProblemsCubit(_FakeProblemsRepository(), '1791');
    addTearDown(cubit.close);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.query, '1791');
    expect(cubit.state.visible.map((p) => p.id), ['1791F']);
  });

  testWidgets('auth field error disappears once the field is fixed',
      (tester) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: Scaffold(
          body: Form(
            key: formKey,
            child: AuthTextField(
              label: 'البريد الإلكتروني',
              controller: controller,
              validator: validateEmail,
            ),
          ),
        ),
      ),
    );
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('اكتب البريد الإلكتروني'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'sohib@example.com');
    await tester.pump();
    expect(find.text('اكتب البريد الإلكتروني'), findsNothing);
    expect(formKey.currentState!.validate(), isTrue);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
  });

  test('onboarding handle is prefilled from the profile', () async {
    final cubit = OnboardingCubit(_SavedHandleRepository());
    addTearDown(cubit.close);
    await cubit.loadSavedHandle();
    expect(cubit.state.handle, 'sohib_cf');
    // Typing is never overwritten by a late prefill.
    cubit.setHandle('other_handle');
    await cubit.loadSavedHandle();
    expect(cubit.state.handle, 'other_handle');
  });

  test('race attempts count in stats without faking acceptance', () {
    final now = DateTime.now();
    final stats = UserStats(
      const [],
      raceAttempts: [
        RaceAttemptRow(
          problemCode: '1730C',
          topic: 'DP',
          solved: true,
          seconds: 600,
          createdAt: now,
        ),
        RaceAttemptRow(
          problemCode: '1791F',
          topic: 'Graphs',
          solved: false,
          seconds: 900,
          createdAt: now,
        ),
      ],
    );
    expect(stats.hasData, isTrue);
    expect(stats.attemptsCount, 2);
    expect(stats.raceSolvedCount, 1);
    expect(stats.weeklyRaceMinutes, 25);
    expect(stats.streakDays, 1);
    // Self-reported race solves never become judge acceptance/fastest.
    expect(stats.acceptanceRate, 0);
    expect(stats.fastestSecondsOrNull, isNull);
    expect(stats.solveStrength, isNull);
  });

  test('Codapi numbers stay honest: no fake zero time or memory', () async {
    final runner = CodapiCodeRunner(
      client: MockClient(
        (request) async => http.Response(
          jsonEncode({'ok': true, 'stdout': '7\n', 'stderr': ''}),
          200,
        ),
      ),
    );
    final run = await runner.run(code: 'x', language: 'cpp', stdin: '');
    expect(run.ranOk, isTrue);
    expect(run.timeSeconds, isNull);
    expect(run.memoryKb, isNull);
    expect(run.source, 'codapi');
    expect(run.timeIsApproximate, isTrue);
  });

  testWidgets('lesson without a practice record still opens a working editor',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: LessonPage(slug: 'free', repository: _NoPracticeRepository()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('تدريب عملي: اكتب وشغّل بنفسك'), findsOneWidget);
    expect(find.text('اطبع رقمك المفضل'), findsWidgets);
    expect(find.text('شغّل كودي'), findsOneWidget);
    // The editor is seeded with a runnable starter, not empty.
    final field = tester.widget<TextField>(
      find.byWidgetPredicate(
        (w) => w is TextField && (w.maxLines ?? 1) > 1,
      ),
    );
    expect(field.controller!.text, contains('int main()'));
    expect(tester.takeException(), isNull);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
  });
}
