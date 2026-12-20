// Training plan screen, implemented from the Figma frame "08 Training — Haneen".
//
// Layout as in the frame: the shared app scaffold (black sidebar and top
// bar), then a row with a black contest-simulation card on the right and a white
// week-plan card on the left, and below, three statistics cards: plan adherence,
// week hours, and week focus. On narrow screens the cards stack
// vertically in the same order.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../data/repositories/supabase_training_repository.dart';
import '../../domain/entities/training_data.dart';
import '../cubit/training_cubit.dart';
import '../../domain/repositories/training_repository.dart';

/// Training screen entry point: creates the Cubit with the mock repository
/// and starts loading the week plan as soon as the screen opens.
class TrainingPage extends StatelessWidget {
  const TrainingPage({super.key, this.repository});

  /// Data source; null means the real Supabase repository,
  /// and tests pass their mock repository here.
  final TrainingRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => TrainingCubit(
          repository: repository ?? const SupabaseTrainingRepository(),
        )..load(),
        child: const _TrainingView(),
      );
}

/// Screen body inside the shared app scaffold, rebuilding with every new state.
class _TrainingView extends StatelessWidget {
  const _TrainingView();

  @override
  Widget build(BuildContext context) {
    return AppShell(
      activeRoute: AppRoutes.training,
      title: 'أنت هنا: خطة تدريبك',
      subtitle:
          'جلستك التالية من خطتك في الأسفل، والمحاكاة تضغطك زي المسابقة الحقيقية.',
      child: BlocBuilder<TrainingCubit, TrainingState>(
        builder: (context, state) {
          final plan = state.plan;
          if (state.loading && plan == null) {
            return const Padding(
              padding: EdgeInsets.all(64),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (plan == null) {
            return Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                children: [
                  Text(
                    state.error ??
                        'لسه مفيش خطة — أكمل إعداد مستواك وساعاتك وهنبني '
                            'لك خطة أسبوعية على مقاسك.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.go(AppRoutes.onboarding),
                    child: const Text('ابدأ إعداد خطتك'),
                  ),
                ],
              ),
            );
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 900;
              final simulation = _SimulationCard(state: state);
              final week = _WeekPlanCard(plan: plan);
              final stats = _StatsRow(plan: plan, wide: wide);
              if (!wide) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    simulation,
                    const SizedBox(height: 20),
                    week,
                    const SizedBox(height: 20),
                    stats,
                    const SizedBox(height: 20),
                    _NextActionBanner(plan: plan),
                  ],
                );
              }
              // In RTL the first element in the row appears on the right: the black simulation card
              // on the right as in the frame, and the wider week plan on the left.
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: simulation),
                      const SizedBox(width: 24),
                      Expanded(flex: 7, child: week),
                    ],
                  ),
                  const SizedBox(height: 24),
                  stats,
                  const SizedBox(height: 24),
                  _NextActionBanner(plan: plan),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Black contest-simulation card: a two-hour timer and a real start/pause button.
class _SimulationCard extends StatelessWidget {
  const _SimulationCard({required this.state});

  final TrainingState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TrainingCubit>();
    final started = state.simulationRemaining < simulationDuration;
    return BentoCard(
      color: AppColors.ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'محاكاة مسابقة',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          // The timer is a huge number as in the Slovac identity, always LTR direction.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              state.simulationClock,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 56,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            '5 مسائل · ترتيب مباشر',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 4),
          const Text(
            'عقوبة 20 دقيقة لكل محاولة غلط',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 22),
          // Four small chart columns in identity colors as in the frame.
          const Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _SimBar(height: 34, color: AppColors.lime),
              SizedBox(width: 8),
              _SimBar(height: 52, color: AppColors.lavender),
              SizedBox(width: 8),
              _SimBar(height: 26, color: Color(0xFF55564F)),
              SizedBox(width: 8),
              _SimBar(height: 44, color: AppColors.lime),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: cubit.toggleSimulation,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.lime,
              foregroundColor: AppColors.onLime,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              textStyle: GoogleFonts.ibmPlexSansArabic(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: Text(
              state.simulationRunning
                  ? 'إيقاف مؤقت'
                  : started
                      ? 'استكمال المحاكاة'
                      : 'ابدأ المحاكاة',
            ),
          ),
        ],
      ),
    );
  }
}

/// One small chart column inside the black simulation card.
class _SimBar extends StatelessWidget {
  const _SimBar({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 26,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
      );
}

/// White week-plan card: title, week pill, and session rows.
class _WeekPlanCard extends StatelessWidget {
  const _WeekPlanCard({required this.plan});

  final TrainingPlanData plan;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'خطة الأسبوع',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(width: 12),
              // Gray pill with the current week label beside the title.
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: context.bg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  plan.weekLabel,
                  style: TextStyle(
                    color: context.subText,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (final session in plan.sessions) _SessionRow(session: session),
        ],
      ),
    );
  }
}

/// One session row: day on the right, then the task, then the status pill on the left.
/// The "Today" row is highlighted with a light background and a lime pill as in the frame.
class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});

  final TrainingSession session;

  @override
  Widget build(BuildContext context) {
    final isToday = session.status == TrainingSessionStatus.today;
    final (label, pillColor, labelColor) = switch (session.status) {
      TrainingSessionStatus.done => ('تم', context.bg, context.subText),
      TrainingSessionStatus.today => (
          'اليوم',
          AppColors.lime,
          AppColors.onLime
        ),
      TrainingSessionStatus.upcoming => ('التالي', context.bg, context.subText),
    };
    return InkWell(
      // Tapping the session marks it completed and saves it in the database.
      onTap: () => context.read<TrainingCubit>().completeSession(session),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isToday ? context.limePale : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 76,
              child: Text(
                session.day,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            Expanded(child: Text(session.task)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: pillColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: labelColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Row of the three statistics cards at the bottom of the screen, turning into a column on narrow width.
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.plan, required this.wide});

  final TrainingPlanData plan;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      // Plan adherence: a huge number and a lime pill with the improvement amount.
      _StatCard(
        title: 'التزامك بالخطة',
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '${plan.commitmentPercent}%',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.lime,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '+${plan.commitmentDeltaPercent}%',
                  style: const TextStyle(
                    color: AppColors.onLime,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      // Week hours: completed as a huge number with the goal beside it.
      _StatCard(
        title: 'ساعات الأسبوع',
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '${plan.hoursDone}h',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                'من ${plan.hoursGoal.toInt()}h',
                style: TextStyle(color: context.subText, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
      // Week focus: the weakest topic, a violet progress bar, and a short description.
      _StatCard(
        title: 'تركيز الأسبوع',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                plan.focusTopic,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: plan.focusProgress,
                minHeight: 10,
                color: AppColors.lavenderDeep,
                backgroundColor: context.borderColor,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'أضعف موضوع عندك حاليًا — الخطة مركزة عليه',
              style: TextStyle(color: context.subText, fontSize: 13),
            ),
          ],
        ),
      ),
    ];
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            cards[i],
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(width: 24),
          Expanded(child: cards[i]),
        ],
      ],
    );
  }
}

/// One statistic card: a small secondary title with the numeric content below it.
class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => BentoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyle(
                color: context.subText,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      );
}

/// Next-action banner below the training plan: the first not-yet-completed session from
/// the plan data itself, or an invitation to a ghost race when the whole week is complete.
class _NextActionBanner extends StatelessWidget {
  const _NextActionBanner({required this.plan});

  final TrainingPlanData plan;

  @override
  Widget build(BuildContext context) {
    TrainingSession? next;
    for (final session in plan.sessions) {
      if (session.status != TrainingSessionStatus.done) {
        next = session;
        break;
      }
    }
    final done = next == null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Wrap(
        spacing: 20,
        runSpacing: 14,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                done ? 'أسبوعك خلص — اختبر نفسك' : 'خطوتك التالية من الخطة',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                done
                    ? 'كل جلسات الأسبوع منجزة. ادخل سباق شبح وقارن سرعتك.'
                    : '${next.day}: ${next.task} — موضوع تركيزك '
                        '${plan.focusTopic}، ودي الجلسة اللي هتحركه.',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Colors.white70,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
            ],
          ),
          FilledButton(
            onPressed: () =>
                context.go(done ? AppRoutes.race : AppRoutes.problems),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.lime,
              foregroundColor: AppColors.onLime,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              shape: const StadiumBorder(),
              textStyle: GoogleFonts.ibmPlexSansArabic(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: Text(done ? 'ادخل سباق الشبح' : 'ابدأ جلسة اليوم'),
          ),
        ],
      ),
    );
  }
}
