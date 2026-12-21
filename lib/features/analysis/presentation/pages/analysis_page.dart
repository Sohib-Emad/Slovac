// Performance-analysis screen (Analysis), implemented from the Figma frame
// «05 Analysis — Miron Amgad» (1440×1024).
//
// Layout as in the frame: the shared app scaffold, then a row of four small white
// cards (strongest topic, average time, average attempts, and acceptance
// rate), then two large cards: "Last 8 weeks activity" on the right with a lavender dot
// grid, and "Your strength by topic" on the left, the wider one, with progress bars, and below
// everything a black summary banner with a lime button opening the training screen.
//
// The period selector (week/month/all) is a small pill beside the title via
// the meta property in the shared scaffold, so it does not crowd the frame cards; on
// narrow screens it moves to the top of the content. The "month" period's numbers are
// the frame numbers, and the numbers actually change when switching periods.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../domain/entities/analysis_report.dart';
import '../cubit/analysis_cubit.dart';
import '../../domain/repositories/analysis_repository.dart';

/// Analysis screen entry point: creates the Cubit, which starts loading the "month"
/// period report as soon as the screen opens, and shows the screen body inside it.
class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key, this.repository});

  /// Data source; null means the real Supabase repository,
  /// and tests pass their mock repository here.
  final AnalysisRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => repository == null
            ? AnalysisCubit()
            : AnalysisCubit(repository: repository!),
        child: const _AnalysisView(),
      );
}

/// Screen body inside the shared app scaffold, rebuilding with every new
/// state from the Cubit (loading, error, or ready report).
class _AnalysisView extends StatelessWidget {
  const _AnalysisView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnalysisCubit, AnalysisState>(
      builder: (context, state) {
        // On wide screens the period selector stands beside the title via
        // meta, and on narrow ones it moves to the top of the content so it does not squeeze
        // the title or overflow the screen.
        final wide = MediaQuery.sizeOf(context).width >= 760;
        final periodSelector = _PeriodSelector(
          selected: state.period,
          onSelected: context.read<AnalysisCubit>().setPeriod,
        );

        // Choosing content by state: a loading indicator on first fetch, an
        // error message with retry, or the frame cards when the report arrives.
        // When switching periods the previous report stays visible until the new one arrives.
        final Widget body;
        if (state.report == null && state.loading) {
          body = const Padding(
            padding: EdgeInsets.all(64),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (state.report == null) {
          body = Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              children: [
                Text(
                  state.error ?? 'تعذّر تحميل التحليل. حاول مرة أخرى.',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => context.read<AnalysisCubit>().load(),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        } else {
          body = _AnalysisContent(report: state.report!);
        }

        return AppShell(
          activeRoute: AppRoutes.analysis,
          title: 'أنت هنا: تحليل أدائك',
          // The description is built from the real report: the attempt
          // count when there is activity, an honest empty note when
          // there is none, and a loading line before it arrives.
          subtitle: state.report == null
              ? 'بنجهّز تحليلك من محاولاتك الحقيقية…'
              : state.report!.attemptsCount == 0
                  ? 'لسه مفيش محاولات في الفترة دي — أول حل أو سباق '
                      'هيبني تحليلك هنا'
                  : 'من آخر ${state.report!.attemptsCount} محاولة: قوي '
                      'في إيه، ضعيف في إيه، وخطوتك التالية في الأسفل',
          meta: wide ? periodSelector : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!wide) ...[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: periodSelector,
                ),
                const SizedBox(height: 18),
              ],
              body,
            ],
          ),
        );
      },
    );
  }
}

/// Report period selector: a white pill holding three small pills
/// (week/month/all), with the chosen one black with white text.
class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.selected, required this.onSelected});

  /// Currently chosen period.
  final AnalysisPeriod selected;

  /// Called when a new period is chosen, so the Cubit reloads the report.
  final ValueChanged<AnalysisPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    // Period labels in their order of appearance from the right in RTL.
    const labels = <AnalysisPeriod, String>{
      AnalysisPeriod.week: 'أسبوع',
      AnalysisPeriod.month: 'شهر',
      AnalysisPeriod.all: 'الكل',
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
          for (final entry in labels.entries)
            Material(
              color: entry.key == selected ? AppColors.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: () => onSelected(entry.key),
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  child: Text(
                    entry.value,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: entry.key == selected
                          ? Colors.white
                          : context.subText,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The frame content itself: the four-cards row, then the activity and strength cards,
/// then the black summary banner.
class _AnalysisContent extends StatelessWidget {
  const _AnalysisContent({required this.report});

  /// The ready report whose numbers are drawn in the cards.
  final AnalysisReport report;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StatCardsRow(report: report),
        const SizedBox(height: 20),
        // The two large cards: activity on the right and strength on the left, the wider one,
        // as in the frame, stacking vertically on narrow screens.
        LayoutBuilder(
          builder: (context, constraints) {
            final wideRow = constraints.maxWidth >= 900;
            final activity = _ActivityCard(report: report, fill: wideRow);
            final strength = _TopicStrengthCard(report: report, fill: wideRow);
            if (constraints.maxWidth < 900) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  activity,
                  const SizedBox(height: 20),
                  strength,
                ],
              );
            }
            // In RTL the first element is the rightmost: the activity card first with a smaller weight,
            // then the wider strength card on the left. Row height is fixed, computed
            // from the strength card's natural height, and flexible space inside both cards
            // absorbs height differences so they match as in the frame.
            return SizedBox(
              height: 432,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 5, child: activity),
                  const SizedBox(width: 20),
                  Expanded(flex: 7, child: strength),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        _SummaryBanner(report: report),
      ],
    );
  }
}

/// Row of the four statistic cards at the top of the frame, equal width on
/// wide screens, in two rows on medium, and vertical on the narrowest.
class _StatCardsRow extends StatelessWidget {
  const _StatCardsRow({required this.report});

  /// The report from which the four cards' values and badges are taken.
  final AnalysisReport report;

  @override
  Widget build(BuildContext context) {
    // Cards in frame order from the right: strongest topic, average time,
    // average attempts, and acceptance rate.
    final cards = <Widget>[
      _StatCard(
        label: 'أقوى موضوع',
        value: report.strongestTopic,
        badge: report.strongestScore == null
            ? 'لسه مفيش'
            : '${report.strongestScore}%',
        badgeColor: AppColors.lime,
      ),
      _StatCard(
        label: 'متوسط وقت السباق',
        // Real recorded race time per attempt; a dash until a race
        // attempt exists instead of an invented average.
        value:
            report.averageMinutes == null ? '—' : '${report.averageMinutes}m',
        badge: 'للمحاولة',
        badgeColor: context.surfaceAlt,
      ),
      _StatCard(
        label: 'متوسط المحاولات',
        // Always one decimal place as in the frame (1.8); a dash with
        // no submissions instead of a measured-looking 0.0.
        value: report.averageAttempts == 0
            ? '—'
            : report.averageAttempts.toStringAsFixed(1),
        badge: 'لكل مسألة',
        badgeColor: AppColors.lavender,
      ),
      _StatCard(
        label: 'نسبة القبول',
        value: report.submissionsCount == 0 ? '—' : '${report.acceptanceRate}%',
        badge: report.acceptanceDeltaPercent == null
            ? 'جديد'
            : report.acceptanceDeltaPercent! > 0
                ? '+${report.acceptanceDeltaPercent}%'
                : '${report.acceptanceDeltaPercent}%',
        badgeColor: AppColors.lime,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Column count by available width: four, then two, then one.
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 340
                ? 2
                : 1;
        const gap = 20.0;
        final cardWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: cardWidth, child: card),
          ],
        );
      },
    );
  }
}

/// Small statistic card: a gray title, a huge Cairo value, and a colored badge.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.badge,
    required this.badgeColor,
  });

  /// Statistic title (e.g. "Strongest topic").
  final String label;

  /// Value shown in a huge font (e.g. "DP", "24m", or "68%").
  final String value;

  /// Small badge text below the value.
  final String badge;

  /// Badge background color.
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          // The value is always Latin-direction so its unit or sign is not reversed.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 46,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(999),
            ),
            // Latin direction so a percentage sign like "+6%" is not reversed.
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                badge,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: AppColors.onLime,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Last 8 weeks activity" card: a dot grid in lavender shades, each column
/// a week and each dot a training day, with a lime day-streak pill.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.report, required this.fill});

  /// The report from which activity levels and streak length are taken.
  final AnalysisReport report;

  /// Does the card fill the wide row's height? Then flexible space before the bottom
  /// explanation line; otherwise a fixed distance on narrow screens.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: the title on the right and the lime streak pill opposite it.
          Row(
            children: [
              Expanded(
                child: Text(
                  'نشاط آخر 8 أسابيع',
                  style: GoogleFonts.cairo(
                    color: context.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.lime,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  report.streakDays == 0
                      ? 'لسه مفيش سلسلة'
                      : 'سلسلة ${report.streakDays} يوم',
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
          const SizedBox(height: 22),
          // The dot grid fills the card width, and each dot grows with the width.
          _Heatmap(levels: report.activityLevels),
          if (fill) const Spacer() else const SizedBox(height: 18),
          if (fill) const SizedBox(height: 18),
          Text(
            'كل نقطة = يوم تدريب',
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

/// Activity dot grid: 8 columns (weeks) by 7 rows (days), with each dot's color
/// a lavender shade according to that day's activity level.
class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.levels});

  /// Activity levels from zero to three, week by week (56 values).
  final List<int> levels;

  /// Dot color by level: light gray for an empty day, then increasing lavender
  /// shades up to deep lavender for the densest training days.
  Color _dotColor(BuildContext context, int level) => switch (level) {
        0 => context.surfaceAlt,
        1 => AppColors.lavender.withValues(alpha: 0.38),
        2 => AppColors.lavender.withValues(alpha: 0.72),
        _ => AppColors.lavenderDeep,
      };

  @override
  Widget build(BuildContext context) {
    // Columns in week order from oldest on the right to newest on the left,
    // which is the natural RTL order for the first element in the row.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var week = 0; week < 8; week++)
          Column(
            children: [
              for (var day = 0; day < 7; day++) ...[
                if (day > 0) const SizedBox(height: 9),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: _dotColor(context, levels[week * 7 + day]),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

/// The wider "Your strength by topic" card on the frame's left: five colored progress
/// bars with topic mastery percentages.
class _TopicStrengthCard extends StatelessWidget {
  const _TopicStrengthCard({required this.report, required this.fill});

  /// The report from which the strength topics and their percentages are taken.
  final AnalysisReport report;

  /// Does the card fill the wide row's height? Then flexible space below the
  /// bars absorbs height differences; otherwise natural height on narrow screens.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    // Bar colors in order as in the frame: lavender, then lime, then black,
    // then gray for the last two topics.
    final barColors = <Color>[
      AppColors.lavender,
      AppColors.lime,
      AppColors.ink,
      context.subText,
      context.subText,
    ];

    return BentoCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'قوتك حسب الموضوع',
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          // A real empty state before the first submission instead of fake bars.
          if (report.topics.isEmpty)
            Text(
              'لسه مفيش مواضيع اتدربت عليها — أول مسألة تحلها '
              'هتظهر قوتك هنا.',
              style: GoogleFonts.ibmPlexSansArabic(
                color: context.subText,
                fontSize: 15,
                height: 1.7,
              ),
            ),
          // A bar for each topic with a fixed distance between them.
          for (var i = 0; i < report.topics.length; i++) ...[
            if (i > 0) const SizedBox(height: 20),
            _TopicBar(
              topic: report.topics[i],
              color: barColors[i % barColors.length],
            ),
          ],
          if (fill) const Spacer(),
        ],
      ),
    );
  }
}

/// One topic's progress bar: name and percentage above a colored bar filling from
/// the start side (the right in RTL) by the mastery percentage.
class _TopicBar extends StatelessWidget {
  const _TopicBar({required this.topic, required this.color});

  /// Topic data: name and mastery percentage.
  final AnalysisTopic topic;

  /// Color of the filled part of the bar.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            // Topic name at the start side (the right in RTL), written
            // as an Arabic-direction paragraph so it settles at the start, not at the percentage.
            Expanded(
              child: Text(
                topic.name,
                style: GoogleFonts.cairo(
                  color: context.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '${topic.score}%',
                style: GoogleFonts.cairo(
                  color: context.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Light-gray track and a colored part as wide as the percentage from the start side.
        LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Container(
                  height: 13,
                  decoration: BoxDecoration(
                    color: context.surfaceAlt,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: constraints.maxWidth * topic.score / 100,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The black banner at the bottom of the screen: "Summary" and its white text, with a lime
/// "See the plan" button navigating to the training screen.
class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({required this.report});

  /// The report from which the summary text is taken.
  final AnalysisReport report;

  @override
  Widget build(BuildContext context) {
    // The banner's two texts: the bold white title and the summary below it in a calmer color.
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'خطوتك التالية من التحليل',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          report.summary,
          style: GoogleFonts.ibmPlexSansArabic(
            color: Colors.white70,
            fontSize: 16,
            height: 1.7,
          ),
        ),
      ],
    );

    // The lime plan button, navigating to the training screen.
    final planButton = FilledButton(
      onPressed: () => context.go(AppRoutes.training),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.onLime,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: const Text('افتح خطة تدريبك'),
    );

    return BentoCard(
      color: AppColors.ink,
      padding: const EdgeInsets.all(28),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // On wide width: text on the right and the button at the opposite end
          // as in the frame; on narrow width the button stacks under the text.
          if (constraints.maxWidth >= 700) {
            return Row(
              children: [
                Expanded(child: texts),
                const SizedBox(width: 24),
                planButton,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              texts,
              const SizedBox(height: 18),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: planButton,
              ),
            ],
          );
        },
      ),
    );
  }
}
