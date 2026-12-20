// Timing and visual test for the calmer ghost: exactly one
// character per pulse, thinking pauses, progress derived from
// typed characters with no jumps, and a screenshot mid-line.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/race/data/repositories/mock_race_repository.dart';
import 'package:slovac/features/race/domain/entities/race.dart';
import 'package:slovac/features/race/presentation/cubit/race_cubit.dart';
import 'package:slovac/features/race/presentation/pages/race_page.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('ghost types one character per pulse with pauses',
      (tester) async {
    final cubit = RaceCubit(repository: const MockRaceRepository());
    addTearDown(cubit.close);
    cubit.start();
    // Three-second countdown, then the race runs.
    await tester.pump(const Duration(seconds: 3));
    expect(cubit.state.phase, RacePhase.running);
    expect(cubit.state.ghostTypedChars, 0);

    // Medium pace is one character every 300ms: nothing before
    // the first pulse, exactly one character at it.
    await tester.pump(const Duration(milliseconds: 299));
    expect(cubit.state.ghostTypedChars, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(cubit.state.ghostTypedChars, 1);
    await tester.pump(const Duration(milliseconds: 300));
    expect(cubit.state.ghostTypedChars, 2);

    // Progress only ever creeps forward with the typed code, and
    // no problem is solved before its code is fully typed.
    var lastProgress = cubit.state.ghostProgress;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 300));
      expect(cubit.state.ghostProgress, greaterThanOrEqualTo(lastProgress));
      expect(cubit.state.ghostProgress - lastProgress, lessThan(0.01));
      lastProgress = cubit.state.ghostProgress;
    }
    expect(cubit.state.ghostSolved, 0);
    expect(cubit.state.ghostVisibleCode, contains('▌'));
    cubit.finish();
  });

  testWidgets('ghost editor screenshot mid-line with visible cursor',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: RacePage(),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('ابدأ السباق').last);
    await tester.pump(const Duration(seconds: 3));
    // About eight seconds in: the ghost is mid-line in its code.
    for (var i = 0; i < 26; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    final ghostCode = find.textContaining('▌');
    expect(ghostCode, findsWidgets);
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/visual6-ghost-typing.png'),
    );
    await tester.tap(find.text('إنهاء السباق'));
    await tester.pump();
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
  });
}
