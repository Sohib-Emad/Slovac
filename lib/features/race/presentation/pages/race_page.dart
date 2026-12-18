// شاشة سباق سلو: اختيار المستوى والمسألة، انطلاق متدرج، مسار حي وتقرير نهائي.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/slo_mascot.dart';
import '../../domain/entities/race.dart';
import '../cubit/race_cubit.dart';

class RacePage extends StatelessWidget {
  const RacePage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => RaceCubit(),
        child: const _RaceView(),
      );
}

class _RaceView extends StatelessWidget {
  const _RaceView();
  @override
  Widget build(BuildContext context) => BlocBuilder<RaceCubit, RaceState>(
        builder: (context, state) => AppShell(
          activeRoute: AppRoutes.race,
          title: 'سباق الشبح',
          subtitle: 'تسابق مع سلو، وتابع تقدمك مسألة بمسألة.',
          meta: const _RatingPill(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.phase == RacePhase.ready) _SetupPanel(state: state),
                if (state.phase == RacePhase.countdown)
                  _CountdownPanel(count: state.countdown),
                if (state.phase == RacePhase.running) _LivePanel(state: state),
                if (state.phase == RacePhase.finished && state.report != null)
                  _ReportPanel(report: state.report!),
              ],
            ),
          ),
        ),
      );
}

class _RatingPill extends StatelessWidget {
  const _RatingPill();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          'GHOST RATING 1520  ·  YOU 1485',
          textDirection: TextDirection.ltr,
          style: GoogleFonts.ibmPlexMono(fontSize: 10, color: context.text),
        ),
      );
}

class _SetupPanel extends StatelessWidget {
  const _SetupPanel({required this.state});
  final RaceState state;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RaceCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BentoCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('اختار منافسك', style: _heading(context, 19)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in RaceDifficulty.values)
                    _SelectChip(
                      label: _difficultyName(item),
                      selected: item == state.difficulty,
                      onTap: () => cubit.chooseDifficulty(item),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text('مسألة السباق', style: _heading(context, 16)),
              const SizedBox(height: 8),
              ...List.generate(cubit.problems.length, (i) {
                final p = cubit.problems[i];
                return InkWell(
                  onTap: () => cubit.chooseProblem(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 11,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: i == state.selectedProblem
                          ? context.limePale
                          : Colors.transparent,
                      border: Border(
                        bottom: BorderSide(color: context.borderColor),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          p.code,
                          textDirection: TextDirection.ltr,
                          style: _number(context, 14),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            p.title,
                            style: _body(context, 13, bold: true),
                          ),
                        ),
                        Text('${p.points} نقطة', style: _body(context, 11)),
                        const SizedBox(width: 8),
                        Icon(
                          i == state.selectedProblem
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          size: 18,
                          color: i == state.selectedProblem
                              ? AppColors.lavenderDeep
                              : context.subText,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        BentoCard(
          color: AppColors.ink,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const SloMascot(size: 54, bodyColor: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'سلو جاهز. سرعته تتغير حسب المستوى، وكل مسألة تقرّبكما من خط النهاية.',
                  style: _bodyLight(12),
                ),
              ),
              const Icon(Icons.flag_rounded, color: AppColors.lime),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PrimaryButton(
          label: 'ابدأ السباق',
          icon: Icons.play_arrow_rounded,
          expanded: true,
          onPressed: cubit.start,
        ),
      ],
    );
  }
}

class _SelectChip extends StatelessWidget {
  const _SelectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.lime,
        backgroundColor: context.surfaceAlt,
        labelStyle: _body(context, 12, bold: true),
      );
}

class _CountdownPanel extends StatelessWidget {
  const _CountdownPanel({required this.count});
  final int count;
  @override
  Widget build(BuildContext context) => BentoCard(
        color: AppColors.ink,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SloMascot(size: 80, bodyColor: Colors.white),
            const SizedBox(height: 8),
            Text(
              '$count',
              textDirection: TextDirection.ltr,
              style: GoogleFonts.cairo(
                fontSize: 72,
                fontWeight: FontWeight.w900,
                color: AppColors.lime,
              ),
            ),
            Text('استعد للانطلاق', style: _bodyLight(16)),
          ],
        ),
      );
}

class _LivePanel extends StatelessWidget {
  const _LivePanel({required this.state});
  final RaceState state;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BentoCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'المسألة ${state.playerSolved + 1} من 4',
                    style: _heading(context, 16),
                  ),
                ),
                Text(
                  _clock(state.seconds),
                  textDirection: TextDirection.ltr,
                  style: GoogleFonts.cairo(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: context.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _TrackCard(
            label: 'أنت — ${state.playerSolved} / 4',
            progress: state.playerProgress,
            isPlayer: true,
            points: state.playerPoints,
          ),
          const SizedBox(height: 10),
          _TrackCard(
            label: 'سلو — ${state.ghostSolved} / 4',
            progress: state.ghostProgress,
            isPlayer: false,
            points: state.ghostPoints,
          ),
          const SizedBox(height: 12),
          BentoCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded, color: AppColors.lavenderDeep),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'كمّل حل المسائل لتحريك متسابقك على المسار.',
                    style: _body(context, 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.label,
    required this.progress,
    required this.isPlayer,
    required this.points,
  });
  final String label;
  final double progress;
  final bool isPlayer;
  final int points;
  @override
  Widget build(BuildContext context) => BentoCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(label, style: _heading(context, 13))),
                Text('$points نقطة', style: _body(context, 11)),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 56,
              child: LayoutBuilder(
                builder: (context, box) {
                  final x = (box.maxWidth - 38) * progress;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 28,
                        child: Container(height: 2, color: context.borderColor),
                      ),
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        left: x,
                        top: 1,
                        child: isPlayer
                            ? Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: AppColors.lime,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  'أنت',
                                  style: GoogleFonts.ibmPlexSansArabic(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              )
                            : const SizedBox(
                                width: 36,
                                height: 36,
                                child: SloMascot(
                                  size: 36,
                                  bodyColor: AppColors.lavender,
                                ),
                              ),
                      ),
                      PositionedDirectional(
                        end: 0,
                        top: 4,
                        child: Text(
                          'FINISH',
                          textDirection: TextDirection.ltr,
                          style: GoogleFonts.ibmPlexMono(
                            fontSize: 9,
                            color: isPlayer
                                ? AppColors.lime
                                : AppColors.lavenderDeep,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      );
}

class _ReportPanel extends StatelessWidget {
  const _ReportPanel({required this.report});
  final RaceReport report;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BentoCard(
            color: AppColors.ink,
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const SloMascot(size: 60, bodyColor: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.playerWon
                            ? 'أحسنت، كسبت السباق!'
                            : 'سلو سبقك هذه المرة',
                        style: GoogleFonts.cairo(
                          color: AppColors.lime,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'الفرق ${(_clock((report.playerSeconds - report.ghostSeconds).abs()))} دقيقة وثانية',
                        style: _bodyLight(12),
                      ),
                      Text(
                        'أنت: ${report.playerPoints} نقطة  ·  سلو: ${report.ghostPoints} نقطة',
                        style: _bodyLight(11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          BentoCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('أداؤك في المسائل', style: _heading(context, 17)),
                const SizedBox(height: 8),
                for (final result in report.results)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Icon(
                          result.solved ? Icons.check_circle : Icons.schedule,
                          color: result.solved
                              ? AppColors.lime
                              : AppColors.lavenderDeep,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${result.problem.code} · ${result.problem.title}',
                            style: _body(context, 12, bold: true),
                          ),
                        ),
                        Text(
                          result.solved ? '${result.seconds} ث' : 'لم تُحل',
                          style: _body(context, 11),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          BentoCard(
            color: context.limePale,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('قراءة سريعة لأدائك', style: _heading(context, 16)),
                const SizedBox(height: 6),
                Text(
                  report.playerPoints >= 1500
                      ? 'قوتك: ثبات جيد في المسائل الأولى. ركّز على مراجعة المسألة الأخيرة لرفع نقاطك.'
                      : 'قوتك: بدأت بسرعة. للتحسن، خصص وقتًا أقل للمسائل السهلة وانتقل للأصعب بثقة.',
                  style: _body(context, 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              PrimaryButton(
                label: 'سباق تاني',
                icon: Icons.replay_rounded,
                onPressed: context.read<RaceCubit>().reset,
              ),
              SecondaryButton(
                label: 'تحليلي',
                icon: Icons.insights_rounded,
                onPressed: () => context.go(AppRoutes.analysis),
              ),
              SecondaryButton(
                label: 'Dashboard',
                icon: Icons.dashboard_rounded,
                onPressed: () => context.go(AppRoutes.dashboard),
              ),
            ],
          ),
        ],
      );
}

String _difficultyName(RaceDifficulty value) => switch (value) {
      RaceDifficulty.easy => 'سهل',
      RaceDifficulty.medium => 'متوسط',
      RaceDifficulty.fast => 'سريع'
    };
String _clock(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
TextStyle _heading(BuildContext c, double size) => GoogleFonts.cairo(
      fontSize: size,
      fontWeight: FontWeight.w800,
      color: c.text,
    );
TextStyle _body(BuildContext c, double size, {bool bold = false}) =>
    GoogleFonts.ibmPlexSansArabic(
      fontSize: size,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: c.text,
    );
TextStyle _bodyLight(double size) => GoogleFonts.ibmPlexSansArabic(
      fontSize: size,
      color: Colors.white70,
      height: 1.5,
    );
TextStyle _number(BuildContext c, double size) => GoogleFonts.ibmPlexMono(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: c.text,
    );
