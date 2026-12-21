// Ghost race screen (Race), implemented from the Figma frame
// «06 Race — Miron Amgad» (1440×1024).
//
// Layout as in the frame: the shared app scaffold, then a huge black card
// at content width holding "Time remaining", a huge timer, a status pill, the two race
// progress bars (you in lime and the ghost in lavender), the current-problem
// line, and the white "End race" button. Below the card: a narrower lime
// card on the right for the race report, and a wider white card on the left for the problem list
// of the five race problems with their status badges.
//
// The default state when the screen opens is the frame state itself, and the race
// is actually playable: difficulty choice and the start button are pills beside the title
// via the meta property (moving to the top of the content on narrow screens), the timer
// and the two bars move from RaceCubit while running, "End race" finishes
// and shows the report, and after finishing the report and list update from the result.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/l10n/app_locale.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../domain/entities/race.dart';
import '../cubit/race_cubit.dart';

/// Ghost race screen entry point: creates the Cubit with the frame's default
/// state and shows the screen body inside it.
class RacePage extends StatelessWidget {
  const RacePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => RaceCubit(),
        child: const _RaceView(),
      );
}

/// Screen body inside the shared app scaffold, rebuilding with every new
/// state from the Cubit during the race's four phases.
class _RaceView extends StatelessWidget {
  const _RaceView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RaceCubit, RaceState>(
      // Alerts for challenge moments: the ghost finished a problem or got ahead of you.
      listenWhen: (previous, current) =>
          current.ghostSolved > previous.ghostSolved ||
          (current.phase == RacePhase.finished &&
              previous.phase != RacePhase.finished),
      listener: (context, state) {
        final message = state.phase == RacePhase.finished
            ? (state.report?.playerWon == true
                ? context.t(
                    'خلصت الأول وكسبت الشبح!',
                    'You finished first and beat the ghost!',
                  )
                : context.t(
                    'الشبح خلص الأول المرة دي. شوف التقرير وارجع أقوى.',
                    'The ghost finished first. Check the report and come back stronger.',
                  ))
            : context.t(
                'الشبح خلص مسألة وتقدم! نقاطه ${state.ghostPoints} مقابل ${state.playerPoints}',
                'Ghost solved a problem! ${state.ghostPoints} vs your ${state.playerPoints}',
              );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      },
      builder: (context, state) {
        // On wide screens the difficulty pills and start button stand beside
        // the title via meta, and on narrow ones they move to the top of the content so they do not
        // squeeze the title or overflow the screen.
        final wide = MediaQuery.sizeOf(context).width >= 900;
        final controls = _RaceControls(state: state);

        return AppShell(
          activeRoute: AppRoutes.race,
          title: context.t('أنت هنا: سباق الشبح', 'You are here: Ghost Race'),
          subtitle: context.t(
            'ليه السباق؟ ضغط وقت آمن ضد شبح بمستواك، من غير خصم حقيقي — اختر السرعة وابدأ',
            'Why race? Safe time pressure against a ghost at your level',
          ),
          meta: wide ? controls : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!wide) ...[
                // The control pills are wider than a phone screen, so they scale down
                // proportionally to fit the width instead of overflowing it.
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: controls,
                  ),
                ),
                const SizedBox(height: 18),
              ],
              // A one-sentence explanation before starting: what will happen and why.
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.lavender.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  context.t(
                    'إزاي بيشتغل؟ أنت على مسألة والشبح على مسألة تانية '
                        'بيكتب لايف قدامك بسرعة مستواك. اكتب وسلّم قبله، '
                        'وفي الآخر تقرير يقولك وقعت فين بالظبط.',
                    'You solve one problem while the ghost types live on '
                        'another at your speed. Finish first; get a report.',
                  ),
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 14.5,
                    height: 1.65,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // The huge black card with the timer and the two race bars.
              _RaceBoard(state: state),
              const SizedBox(height: 20),
              // The competition editors: you write, and the ghost writes live in front of you.
              _DuelEditors(state: state),
              const SizedBox(height: 20),
              // The report and problems cards: report on the right, the narrower one,
              // and the list on the left, the wider one, stacking vertically on
              // narrow screens.
              LayoutBuilder(
                builder: (context, constraints) {
                  final report = _ReportCard(
                    state: state,
                    fill: constraints.maxWidth >= 900,
                  );
                  final problems = _ProblemsCard(state: state);
                  if (constraints.maxWidth < 900) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        report,
                        const SizedBox(height: 20),
                        problems,
                      ],
                    );
                  }
                  // In RTL the first element is the rightmost: the report first with a smaller
                  // weight, then the wider problem list on the left, with equal heights
                  // as in the frame.
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 5, child: report),
                        const SizedBox(width: 20),
                        Expanded(flex: 7, child: problems),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Race control pills: ghost difficulty choice (easy/medium/fast)
/// and the start or restart button, in one white pill beside the title.
class _RaceControls extends StatelessWidget {
  const _RaceControls({required this.state});

  /// Current race state, to know the chosen difficulty and race phase.
  final RaceState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RaceCubit>();
    // Difficulty is chosen only before starting or after finishing, not while running.
    final canChoose =
        state.phase == RacePhase.ready || state.phase == RacePhase.finished;
    // The start button works before the race and after it ends, and is disabled during the countdown
    // and running so two races do not start on top of each other.
    final canStart = canChoose;

    // Difficulty-level labels in their order of appearance from the right.
    final labels = <RaceDifficulty, String>{
      RaceDifficulty.easy: context.t('مبتدئ', 'Beginner'),
      RaceDifficulty.medium: context.t('متوسط', 'Intermediate'),
      RaceDifficulty.fast: context.t('متقدم', 'Advanced'),
    };

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Difficulty pills: the chosen one black with white text.
          for (final entry in labels.entries)
            Material(
              color: entry.key == state.difficulty
                  ? AppColors.ink
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap:
                    canChoose ? () => cubit.chooseDifficulty(entry.key) : null,
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  child: Text(
                    entry.value,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: entry.key == state.difficulty
                          ? Colors.white
                          : context.subText,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 6),
          // The lime start button; its label changes according to the race phase.
          FilledButton(
            onPressed: canStart ? cubit.start : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.lime,
              foregroundColor: AppColors.onLime,
              disabledBackgroundColor: AppColors.lime.withValues(alpha: 0.45),
              disabledForegroundColor: AppColors.onLime,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              shape: const StadiumBorder(),
              textStyle: GoogleFonts.ibmPlexSansArabic(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(
              switch (state.phase) {
                RacePhase.ready => 'ابدأ السباق',
                RacePhase.countdown => 'استعد…',
                RacePhase.running => 'السباق جارٍ',
                RacePhase.finished => 'ابدأ من جديد',
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The huge black card at the top of the frame: time remaining, the huge timer,
/// the status pill, the player and ghost progress bars, the current-problem
/// line, and the white end-race button.
class _RaceBoard extends StatelessWidget {
  const _RaceBoard({required this.state});

  /// Current race state from which the timer and the two bars are drawn.
  final RaceState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RaceCubit>();
    final problems = cubit.problems;
    final current = problems[state.currentProblemIndex];
    final counting = state.phase == RacePhase.countdown;

    // Race status pill at the opposite end from the time title: "Ready"
    // before the race starts, the lime LIVE only while it is actually
    // running, then the countdown/finished labels.
    final (pillLabel, pillColor) = switch (state.phase) {
      RacePhase.ready => ('جاهز', AppColors.lavender),
      RacePhase.running => ('LIVE', AppColors.lime),
      RacePhase.countdown => ('استعد', AppColors.lavender),
      RacePhase.finished => ('انتهى', AppColors.lavender),
    };

    return BentoCard(
      color: AppColors.ink,
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: "Time remaining" on the right and the status pill opposite it.
          Row(
            children: [
              Expanded(
                child: Text(
                  'الوقت المتبقي',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: Colors.white70,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: pillColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    pillLabel,
                    style: GoogleFonts.cairo(
                      color: AppColors.onLime,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // The huge white timer in "04:12:38" format; during the countdown
          // it shows the start number instead. Font size responds
          // to screen width so the timer does not wrap to two lines on a phone.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              counting
                  ? '${state.countdown}'
                  : _formatClock(state.remainingSeconds),
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontSize: MediaQuery.sizeOf(context).width < 640
                    ? 54
                    : MediaQuery.sizeOf(context).width < 900
                        ? 72
                        : 88,
                fontWeight: FontWeight.w900,
                height: 1.05,
              ),
            ),
          ),
          const SizedBox(height: 26),
          // Player's lime progress bar, then the ghost's lavender bar.
          _RaceTrack(
            label: 'أنت',
            problemNumber: state.playerProblem,
            progress: state.playerProgress,
            color: AppColors.lime,
          ),
          const SizedBox(height: 22),
          _RaceTrack(
            label: 'الشبح',
            problemNumber: state.ghostProblem,
            progress: state.ghostProgress,
            color: AppColors.lavender,
          ),
          const SizedBox(height: 28),
          // Bottom line: current problem on the right and the white end button
          // at the opposite end, turning after finishing into "New race"
          // that returns the screen to the frame's default state.
          Wrap(
            spacing: 16,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                'المسألة الحالية: ${current.topic} — ${current.code}',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (state.phase == RacePhase.finished)
                FilledButton(
                  onPressed: cubit.reset,
                  style: _whiteButtonStyle(),
                  child: const Text('سباق جديد'),
                )
              else
                FilledButton(
                  // The button works only during the countdown and running; in the frame's
                  // default state it appears as-is but disabled until an actual race
                  // starts.
                  onPressed:
                      state.phase == RacePhase.ready ? null : cubit.finish,
                  style: _whiteButtonStyle(),
                  child: const Text('إنهاء السباق'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Formatting seconds in timer format "04:12:38" (hours:minutes:seconds).
  String _formatClock(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(hours)}:${two(minutes)}:${two(seconds)}';
  }

  /// Style of the white pill button inside the black card; it stays white even
  /// while disabled in the frame's default state.
  ButtonStyle _whiteButtonStyle() => FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        disabledBackgroundColor: Colors.white,
        disabledForegroundColor: AppColors.ink,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      );
}

/// One side's race progress bar: the label and problem number above a dark-gray
/// track, with a colored part filling from the start side and a round handle at its end.
class _RaceTrack extends StatelessWidget {
  const _RaceTrack({
    required this.label,
    required this.problemNumber,
    required this.progress,
    required this.color,
  });

  /// Side name: "You" or "Ghost".
  final String label;

  /// Its current problem number as in "3 / 5".
  final int problemNumber;

  /// Its progress on the track as a ratio between zero and one.
  final double progress;

  /// Color of the filled part and handle (lime for the player, lavender for the ghost).
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '$problemNumber / 5',
                style: GoogleFonts.cairo(
                  color: Colors.white70,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Track and handle: the handle position is computed from the track's actual width
        // so it always stands at the end of the filled part whatever the width.
        LayoutBuilder(
          builder: (context, constraints) {
            const knobSize = 26.0;
            final fillWidth = constraints.maxWidth * progress.clamp(0.0, 1.0);
            return SizedBox(
              height: knobSize,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // The dark-gray track across the whole card width.
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    top: (knobSize - 14) / 2,
                    child: Container(
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  // The colored filled part from the start side.
                  PositionedDirectional(
                    start: 0,
                    top: (knobSize - 14) / 2,
                    child: Container(
                      width: fillWidth,
                      height: 14,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  // The round handle at the end of the filled part, with a white border
                  // separating it from the track as in the frame.
                  PositionedDirectional(
                    start: (fillWidth - knobSize / 2)
                        .clamp(0.0, constraints.maxWidth - knobSize),
                    top: 0,
                    child: Container(
                      width: knobSize,
                      height: knobSize,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// The narrower lime "Race report" card on the right: three lines summarizing
/// performance and a black button opening the analysis screen. Before any race it shows an invitation
/// to start the first race, and after finishing the lines are built from the actual result.
class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.state, required this.fill});

  /// Current race state, and its report if a race has finished.
  final RaceState state;

  /// Does the card fill the wide row's height beside the problem list? Then
  /// flexible space before the button; otherwise natural height on narrow screens.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final report = state.report;

    // Report lines: an invitation to start the first race before any race, and lines built
    // from the actual result after a race finishes.
    final lines = report == null
        ? const [
            'لسه مفيش سباق خلص — ابدأ أول سباق شبح',
            'هتشوف هنا نتيجتك مقابل الشبح بعد الانتهاء',
            'كل سباق بيتسجل في حسابك تلقائيًا',
          ]
        : [
            report.playerWon
                ? 'كسبت السباق: حللت ${report.playerSolvedCount} من 5 مسائل'
                : 'الشبح سبقك: حللت ${report.playerSolvedCount} من 5 مسائل',
            'نقاطك ${report.playerPoints} مقابل ${report.ghostPoints} للشبح',
            'متوسط أول حل: ${report.averageFirstSolveMinutes} دقيقة',
          ];

    return BentoCard(
      color: AppColors.lime,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'تقرير السباق',
            style: GoogleFonts.cairo(
              color: AppColors.onLime,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          // Report lines, each preceded by a small black dot.
          for (final line in lines) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 9),
                  decoration: const BoxDecoration(
                    color: AppColors.onLime,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    line,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: AppColors.onLime,
                      fontSize: 16,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          // Flexible space pushing the button to the bottom of the card when its height matches
          // the problem-list card beside it in the wide row.
          if (fill) const Spacer(),
          const SizedBox(height: 8),
          // The full black report button, navigating to the analysis screen.
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton(
              onPressed: () => context.go(AppRoutes.analysis),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                shape: const StadiumBorder(),
                textStyle: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('التقرير الكامل'),
            ),
          ),
        ],
      ),
    );
  }
}

/// The wider white "Race problems" card on the left: five rows, each row holding
/// the problem number, code, topic, and status badge.
class _ProblemsCard extends StatelessWidget {
  const _ProblemsCard({required this.state});

  /// Current race state from which the problem status badges are built.
  final RaceState state;

  @override
  Widget build(BuildContext context) {
    final problems = context.read<RaceCubit>().problems;

    return BentoCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'مسائل السباق',
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          // A row for each problem, with thin dividers between rows.
          for (var i = 0; i < problems.length; i++) ...[
            if (i > 0) Divider(height: 1, color: context.borderColor),
            _ProblemRow(
              index: i,
              problem: problems[i],
              state: state,
            ),
          ],
        ],
      ),
    );
  }
}

/// One problem row in the race problem list: number circle, code,
/// topic, and status badge (solved lime, in progress lavender,
/// next gray, or not solved after the race ends).
class _ProblemRow extends StatelessWidget {
  const _ProblemRow({
    required this.index,
    required this.problem,
    required this.state,
  });

  /// Problem order in the list starting from zero.
  final int index;

  /// Problem data: code and topic.
  final RaceProblem problem;

  /// Current race state, to determine this problem's badge.
  final RaceState state;

  @override
  Widget build(BuildContext context) {
    // Determining the status badge from player progress and race phase: before the
    // current problem is solved, the current one is in progress, after it is next,
    // and after the race ends the unsolved ones become "Not solved".
    final (badgeLabel, badgeColor) = switch (state.phase) {
      RacePhase.finished => index < state.playerSolved
          ? ('اتحلت', AppColors.lime)
          : ('لم تُحل', context.surfaceAlt),
      _ => index < state.playerSolved
          ? ('اتحلت', AppColors.lime)
          : index == state.currentProblemIndex
              ? ('جارية', AppColors.lavender)
              : ('التالي', context.surfaceAlt),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          // Problem number circle.
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Problem code in bold Cairo and Latin direction.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              problem.code,
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Problem topic in a secondary color beside the code, written as an Arabic-direction
          // paragraph so it settles at the start side beside the code.
          Expanded(
            child: Text(
              problem.topic,
              style: GoogleFonts.cairo(
                color: context.subText,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // Problem status badge.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeLabel,
              style: GoogleFonts.ibmPlexSansArabic(
                color: AppColors.onLime,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The parallel competition editors: the player's writable, submittable editor,
/// and the ghost editor whose code appears character by character on a different problem.
class _DuelEditors extends StatelessWidget {
  const _DuelEditors({required this.state});

  /// Current race state.
  final RaceState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RaceCubit>();
    final playerProblem = cubit.problems.isEmpty
        ? null
        : cubit.problems[state.currentProblemIndex];
    final ghostProblem = state.ghostCurrentProblem;
    final player = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.t(
              'محررك — مسألتك ${playerProblem?.code ?? ''} ${playerProblem?.title ?? ''}',
              'Your editor — ${playerProblem?.code ?? ''}',
            ),
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.t(
              'اكتب الحل هنا ودوس تسليم المسألة عشان تتقدم. الشبح مش هيستناك.',
              'Write your solution and submit to advance. The ghost will not wait.',
            ),
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white70,
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 230,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                key: ValueKey('player-${state.playerSolved}'),
                onChanged: cubit.setPlayerCode,
                maxLines: null,
                expands: true,
                enabled: state.phase == RacePhase.running,
                style: const TextStyle(
                  color: Color(0xFFF2F2EC),
                  fontFamily: 'monospace',
                  fontSize: 14,
                  height: 1.6,
                ),
                decoration: InputDecoration(
                  hintText: '// write your solution here\n// cout << answer;',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.06),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: state.phase == RacePhase.running
                      ? () {
                          final ok = state.playerCode.contains('cout') ||
                              state.playerCode.contains('print');
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? context.t(
                                        'تشغيل محاكاة: الكود فيه طباعة ناتج، جاهز للتسليم.',
                                        'Simulation run: output found, ready to submit.',
                                      )
                                    : context.t(
                                        'تشغيل محاكاة: لسه مفيش طباعة ناتج في الكود.',
                                        'Simulation run: no output statement yet.',
                                      ),
                              ),
                            ),
                          );
                        }
                      : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(context.t('تشغيل', 'Run')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: state.phase == RacePhase.running
                      ? () {
                          final ok = cubit.submitPlayerProblem();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? context.t(
                                        'برافو! تقدمت مسألة. كمل قبل الشبح.',
                                        'Great! You advanced. Keep going.',
                                      )
                                    : context.t(
                                        'اكتب حلًا فيه طباعة ناتج الأول وبعدين سلّم.',
                                        'Write a solution that prints an answer first.',
                                      ),
                              ),
                            ),
                          );
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.lime,
                    foregroundColor: AppColors.onLime,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.rocket_launch_rounded),
                  label: Text(
                    context.t('تسليم المسألة والتقدم', 'Submit & advance'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final ghost = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF242424),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.lavender, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.visibility_rounded, color: AppColors.lavender),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.t(
                    'محرر الشبح لايف — مسألته ${ghostProblem?.code ?? ''} ${ghostProblem?.title ?? ''}',
                    'Ghost editor live — ${ghostProblem?.code ?? ''}',
                  ),
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.lavender,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  state.phase == RacePhase.running
                      ? context.t('بيكتب الآن', 'Typing now')
                      : context.t('جاهز', 'Ready'),
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: AppColors.ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            context.t(
              'بيكتب حرف حرف بهدوء على حسب مستواك: مبتدئ أبطأ، ومتقدم أسرع شوية من غير قفزات.',
              'Types calmly character by character: beginner slower, advanced a little faster, never in jumps.',
            ),
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white70,
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 230,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: SingleChildScrollView(
                  reverse: true,
                  child: SelectableText(
                    state.phase == RacePhase.ready
                        ? '// ghost is waiting for the race to start...'
                        : state.ghostVisibleCode,
                    style: const TextStyle(
                      color: Color(0xFFD9F24F),
                      fontFamily: 'monospace',
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: state.ghostCodeProgress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(999),
            backgroundColor: Colors.white12,
            color: AppColors.lavender,
          ),
          const SizedBox(height: 8),
          Text(
            context.t(
              'اكتمال كود الشبح الحالي ${(state.ghostCodeProgress * 100).round()}٪ — نقاطك ${state.playerPoints} مقابل نقاطه ${state.ghostPoints}',
              'Ghost code ${(state.ghostCodeProgress * 100).round()}% — your points ${state.playerPoints} vs ghost ${state.ghostPoints}',
            ),
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [player, const SizedBox(height: 20), ghost],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: player),
              const SizedBox(width: 20),
              Expanded(child: ghost),
            ],
          ),
        );
      },
    );
  }
}
