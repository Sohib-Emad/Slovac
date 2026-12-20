// Tests for Sohib's upgrades: UI language, ghost typing speed, the
// ghost's problem differing from the player's, and each problem's editor.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/features/race/domain/entities/race.dart';
import 'package:slovac/features/race/presentation/cubit/race_cubit.dart';
import 'package:slovac/features/workspace/domain/entities/workspace_result.dart';
import 'package:slovac/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:slovac/features/workspace/presentation/cubit/workspace_cubit.dart';

void main() {
  test('تبديل اللغة عربي إنجليزي يشتغل ويرجع', () {
    AppLocale.set('ar');
    expect(AppLocale.isEnglish, isFalse);
    AppLocale.toggle();
    expect(AppLocale.isEnglish, isTrue);
    AppLocale.toggle();
    expect(AppLocale.isEnglish, isFalse);
  });

  testWidgets('زرار اللغة ظاهر وقابل للضغط', (tester) async {
    AppLocale.set('ar');
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LanguageToggle())),
    );
    expect(find.text('AR'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
    await tester.tap(find.text('EN'));
    expect(AppLocale.isEnglish, isTrue);
    AppLocale.set('ar');
  });

  test('الشبح يكتب حرفًا واحدًا كل نبضة والفاصل يقصر مع المستوى', () {
    expect(
      RaceCubit.ghostTickInterval(RaceDifficulty.easy),
      greaterThan(RaceCubit.ghostTickInterval(RaceDifficulty.medium)),
    );
    expect(
      RaceCubit.ghostTickInterval(RaceDifficulty.medium),
      greaterThan(RaceCubit.ghostTickInterval(RaceDifficulty.fast)),
    );
    // Even the fastest level stays calm: under 6 characters/second.
    expect(
      RaceCubit.ghostTickInterval(RaceDifficulty.fast).inMilliseconds,
      greaterThanOrEqualTo(170),
    );
    // Thinking pauses at line ends and braces.
    expect(RaceCubit.ghostPauseMultiplier('\n'), greaterThan(2));
    expect(RaceCubit.ghostPauseMultiplier('{'), greaterThan(1));
    expect(RaceCubit.ghostPauseMultiplier('a'), 1);
  });

  test('الشبح على مسألة مختلفة عن اللاعب وكوده يظهر تدريجيًا', () {
    const problems = [
      RaceProblem(code: '1730C', title: 'أ', topic: 'DP', points: 100),
      RaceProblem(code: '1791F', title: 'ب', topic: 'Graphs', points: 100),
    ];
    const state = RaceState(problems: problems, ghostTypedChars: 10);
    expect(state.ghostCurrentProblem!.code, isNot('1730C'));
    expect(state.ghostVisibleCode.length, greaterThan(10));
    expect(state.ghostCodeProgress, greaterThan(0));
  });

  test('محرر مسألة غير 1730C يبدأ بقالب عام لا حل DP جاهز', () {
    final cubit = WorkspaceCubit(
      const _FakeWorkspaceRepository(),
      '1791F',
    );
    expect(cubit.problemCode, '1791F');
    expect(cubit.state.code, contains('اكتب هنا'));
    expect(cubit.state.code, isNot(contains('TODO')));
    expect(cubit.state.code, isNot(contains('dp[i]')));
    cubit.close();
  });
}

/// Mock repository for the test only.
class _FakeWorkspaceRepository implements WorkspaceRepository {
  const _FakeWorkspaceRepository();

  @override
  Future<WorkspaceResult> runSamples(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async =>
      const WorkspaceResult(output: '', accepted: true, time: '0', memory: '0');

  @override
  Future<WorkspaceResult> runCustom(
    String code,
    String language,
    String input, {
    String problemCode = '1730C',
  }) async =>
      const WorkspaceResult(output: '', accepted: true, time: '0', memory: '0');

  @override
  Future<WorkspaceResult> submit(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async =>
      const WorkspaceResult(output: '', accepted: true, time: '0', memory: '0');
}
