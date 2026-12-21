// Tests for the real empty state: a brand-new user with no activity
// should see zeros and empty states, not mock figures or names from
// the Figma frames. The mock repositories here mimic what Supabase
// returns for a new user, and the screens are rendered with them directly.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/analysis/domain/entities/analysis_report.dart';
import 'package:slovac/features/analysis/domain/repositories/analysis_repository.dart';
import 'package:slovac/features/analysis/presentation/pages/analysis_page.dart';
import 'package:slovac/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:slovac/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:slovac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:slovac/features/race/presentation/cubit/race_cubit.dart';
import 'package:slovac/features/team/domain/entities/team_student.dart';
import 'package:slovac/features/team/domain/repositories/team_repository.dart';
import 'package:slovac/features/team/presentation/pages/team_page.dart';
import 'package:slovac/core/theme/app_colors.dart';

/// Dashboard repository for a new user: every figure is a real zero.
class _EmptyDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardSnapshot> loadSnapshot() async => const DashboardSnapshot(
        solved: 0,
        solvedDeltaPercent: 0,
        accuracy: 0,
        accuracyDeltaPercent: 0,
        fastestSeconds: 0,
        solutionStrength: 0,
        weeklyMinutes: 0,
        activity: [0, 0, 0, 0, 0, 0],
        topics: [
          TopicProgress(name: 'DP', solvedCount: 0, percent: 0),
          TopicProgress(name: 'Graphs', solvedCount: 0, percent: 0),
          TopicProgress(name: 'Greedy', solvedCount: 0, percent: 0),
        ],
        nextSessionDescription: 'ابدأ أول جلسة تدريب',
        nextSessionWhen: 'اليوم',
      );
}

/// Analysis repository for a new user with no submissions.
class _EmptyAnalysisRepository implements AnalysisRepository {
  @override
  Future<AnalysisReport> loadReport(AnalysisPeriod period) async =>
      AnalysisReport(
        attemptsCount: 0,
        strongestTopic: '—',
        strongestScore: 0,
        averageMinutes: 0,
        averageAttempts: 0,
        acceptanceRate: 0,
        acceptanceDeltaPercent: 0,
        streakDays: 0,
        // All 56 days are zero, exactly as the real repository returns them.
        activityLevels: List.filled(56, 0),
        topics: const [],
        summary: 'لسه مفيش تسليمات — حل أول مسألة وهنبني لك تحليلًا حقيقيًا.',
      );
}

/// Team repository containing only the user, with zero progress.
class _SoloTeamRepository implements TeamRepository {
  @override
  String? get inviteLink => 'https://slovac.example/join?code=real-code';

  @override
  Future<List<TeamStudent>> loadStudents() async => const [
        TeamStudent(
          name: 'متدرب جديد',
          progress: 0,
          lateTopic: null,
          lastActivity: 'لسه مبدأش',
          avatarColor: AppColors.lime,
          progressTone: TeamProgressTone.amber,
        ),
      ];

  @override
  Future<String> createTeam(String name) async => 'real-code';

  @override
  Future<void> joinTeamByCode(String code) async {}

  @override
  Future<void> addMemberByHandle(String handle) async {}
}

/// Renders a screen at the frame size and waits for loading and fonts to finish.
Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1440, 1024);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: SlovacTheme.light,
      home: Directionality(textDirection: TextDirection.rtl, child: page),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
  await tester.runAsync(() => GoogleFonts.pendingFonts());
  await tester.pump();
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('لوحة التدريب للمستخدم الجديد أصفار بلا أرقام تجريبية',
      (tester) async {
    await _pump(
      tester,
      DashboardPage(repository: _EmptyDashboardRepository()),
    );
    // The huge number is zero, with no trace of the frame's mock figures.
    expect(find.text('128'), findsNothing);
    expect(find.text('64'), findsNothing);
    expect(find.text('78%'), findsNothing);
    expect(find.text('0.42s'), findsNothing);
    expect(find.textContaining('لسه ما حللتش أول مسألة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('التحليل للمستخدم الجديد بلا محاولات وهمية', (tester) async {
    await _pump(
      tester,
      AnalysisPage(repository: _EmptyAnalysisRepository()),
    );
    expect(find.textContaining('لسه مفيش محاولات في الفترة دي'), findsWidgets);
    expect(find.text('سلسلة 12 يوم'), findsNothing);
    expect(find.textContaining('أول حل أو سباق'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('الفريق يعرض المستخدم وحده بلا أسماء تجريبية', (tester) async {
    await _pump(tester, TeamPage(repository: _SoloTeamRepository()));
    expect(find.text('متدرب جديد'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('لسه مبدأش'), findsOneWidget);
    // The frame's mock member names never appear.
    expect(find.text('عبد الباقي'), findsNothing);
    expect(find.text('ميرون'), findsNothing);
    expect(find.text('حنين'), findsNothing);
    expect(find.textContaining('icpc-26'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('حالة السباق الابتدائية أصفار لا حالة عرض', () {
    const state = RaceState();
    expect(state.playerSolved, 0);
    expect(state.ghostSolved, 0);
    expect(state.playerPoints, 0);
    expect(state.ghostPoints, 0);
    expect(state.playerProgress, 0);
    expect(state.ghostProgress, 0);
    expect(state.remainingSeconds, RaceState.raceDurationSeconds);
    expect(state.report, isNull);
  });
}
