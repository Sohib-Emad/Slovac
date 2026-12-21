// Training dashboard screen (Dashboard), implemented from the Figma frame
// «04 Dashboard — Miron Amgad» (1440×1024).
//
// Layout as in the frame: the shared app scaffold (black sidebar on the left
// and a top bar), then in the content: on the right two small white cards ("Fastest solve"
// and "Accuracy") with a wide black card below them ("Performance analysis" with activity columns),
// and on the left a tall white card ("Problems solved" with a huge number, three overlapping colored
// topic circles, and two progress bars), and below everything a lime banner for the next
// session. On narrow screens the cards stack vertically in the same order.
//
// Data comes from [DashboardCubit] through a mock repository currently,
// and the screen draws the three states: loading, error with retry, and content.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/l10n/app_locale.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../../learning/data/repositories/supabase_learning_repository.dart';
import '../../../learning/domain/entities/learning_lesson.dart';
import '../../../learning/domain/repositories/learning_repository.dart';
import '../cubit/dashboard_cubit.dart';

/// Training dashboard screen entry point: creates the Cubit, which starts loading
/// the summary snapshot as soon as the screen opens, and shows the screen body inside it.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.repository, this.learningRepository});

  /// Data source; null means the real Supabase repository,
  /// and tests pass their mock repository here.
  final DashboardRepository? repository;

  /// Path-lessons source for the next-lesson card; injected only in tests.
  final LearningRepository? learningRepository;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => repository == null
            ? DashboardCubit()
            : DashboardCubit(repository: repository!),
        child: _DashboardView(learningRepository: learningRepository),
      );
}

/// Screen body inside the shared app scaffold, rebuilding with every new
/// state from the Cubit (loading, error, or ready data).
class _DashboardView extends StatelessWidget {
  const _DashboardView({this.learningRepository});

  final LearningRepository? learningRepository;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        // Choosing content by state: a loading indicator, an error message with
        // a retry button, or the frame cards when the data arrives.
        final Widget body;
        if (state.loading && state.snapshot == null) {
          body = const Padding(
            padding: EdgeInsets.all(64),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (state.snapshot == null) {
          body = Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              children: [
                Text(
                  state.error ?? 'تعذّر تحميل البيانات. حاول مرة أخرى.',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: context.read<DashboardCubit>().load,
                  child: Text(context.t('إعادة المحاولة', 'Retry')),
                ),
              ],
            ),
          );
        } else {
          body = _DashboardContent(
            data: state.snapshot!,
            learningRepository: learningRepository,
          );
        }

        return AppShell(
          activeRoute: AppRoutes.dashboard,
          title:
              context.t('أنت هنا: لوحة تدريبك', 'You are here: your training'),
          subtitle: context.t(
            'خطوتك التالية في الأعلى، وأرقامك تحتها بمعنى كل رقم',
            'Your next step is on top; your numbers and their meaning below',
          ),
          child: body,
        );
      },
    );
  }
}

/// The frame content itself: the main cards row, then the next-session banner.
///
/// On wide width the tall white card stands on the left with the two small cards and the black card
/// beside it on the right, and on narrow width the cards stack
/// vertically: the small ones, then the black one, then the tall one, then the banner.
class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.data, this.learningRepository});

  final LearningRepository? learningRepository;

  /// The ready summary snapshot whose numbers are drawn in the cards.
  final DashboardSnapshot data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Breakpoint: below 900 pixels the row does not fit two comfortable columns.
        final wide = constraints.maxWidth >= 900;
        final banner = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _NextLessonCard(repository: learningRepository),
            _NextSessionBanner(data: data),
          ],
        );

        if (!wide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              banner,
              const SizedBox(height: 20),
              _SmallStatsRow(data: data),
              const SizedBox(height: 20),
              _PerformanceCard(data: data, fill: false),
              const SizedBox(height: 20),
              _SolvedCard(data: data, fill: false),
            ],
          );
        }

        // In RTL the first element in the row is the rightmost: the column of the two small cards
        // and the black card on the right, and the tall card on the left as in the frame.
        // Row height is computed from the tall card's natural height (which contains
        // the circle cluster that scales proportionally with the card width), so the black card
        // stretches to fill the space under the two small cards, and flexible
        // space inside the tall card absorbs any small text-height differences.
        final tallInnerWidth = (constraints.maxWidth - 20) * 5 / 12 - 56;
        final circleScale = (tallInnerWidth / 370).clamp(0.72, 1.0);
        final rowHeight = 355 + 300 * circleScale;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            banner,
            const SizedBox(height: 20),
            SizedBox(
              height: rowHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 7,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SmallStatsRow(data: data),
                        const SizedBox(height: 20),
                        Expanded(
                          child: _PerformanceCard(data: data, fill: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    flex: 5,
                    child: _SolvedCard(data: data, fill: true),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Signed delta badge text: "+12%", "-5%", "0%", or an honest "new"
/// label when there is no previous period to compare against.
String _deltaBadge(BuildContext context, int? delta) => delta == null
    ? context.t('جديد', 'New')
    : delta > 0
        ? '+$delta%'
        : '$delta%';

/// Row of the two small white cards at the frame's top right:
/// "Fastest solve" with a lavender badge, and "Accuracy" with a lime badge.
class _SmallStatsRow extends StatelessWidget {
  const _SmallStatsRow({required this.data});

  /// The summary snapshot from which the two cards' values and badges are taken.
  final DashboardSnapshot data;

  @override
  Widget build(BuildContext context) {
    // In RTL the first card appears on the right: "Fastest solve", then "Accuracy", as in the frame.
    final cards = <Widget>[
      _StatCard(
        label: context.t('أسرع حل مقبول', 'Fastest accepted solve'),
        meaning: context.t(
          'أقل زمن تنفيذ لحل AC سجلته',
          'Lowest runtime of an accepted solve',
        ),
        // Fastest solve with two decimals; an honest dash until an
        // accepted solve with a recorded runtime exists.
        value: data.fastestSeconds > 0
            ? '${data.fastestSeconds.toStringAsFixed(2)}s'
            : '—',
        badge: 'AC',
        badgeColor: AppColors.lavender,
      ),
      _StatCard(
        label: context.t('دقة تسليماتك', 'Your submission accuracy'),
        meaning: context.t(
          'نسبة تسليماتك المقبولة من كل تسليماتك',
          'Accepted share of all your submissions',
        ),
        value: data.submissionsCount == 0 ? '—' : '${data.accuracy}%',
        badge: _deltaBadge(context, data.accuracyDeltaPercent),
        badgeColor: AppColors.lime,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // On the narrowest screens the two cards stack so the number is not squeezed.
        if (constraints.maxWidth < 330) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [cards[0], const SizedBox(height: 20), cards[1]],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 20),
              Expanded(child: cards[1]),
            ],
          ),
        );
      },
    );
  }
}

/// Small statistic card: a gray title, a huge Cairo number, and a colored badge.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.meaning,
    required this.value,
    required this.badge,
    required this.badgeColor,
  });

  /// The number's meaning in a short sentence so it is not a vague number.
  final String meaning;

  /// Statistic title (e.g. "Fastest solve").
  final String label;

  /// Value shown as a huge number (e.g. "0.42s" or "78%").
  final String value;

  /// Small badge text below the number (e.g. "AC" or "+10%").
  final String badge;

  /// Badge background color from the identity colors.
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          // The number is always Latin-direction so its unit or sign is not reversed,
          // and scales down proportionally on narrow cards instead of overflowing or wrapping.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                style: GoogleFonts.cairo(
                  color: context.text,
                  fontSize: 54,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            meaning,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          _Badge(label: badge, color: badgeColor),
        ],
      ),
    );
  }
}

/// The wide black "Performance analysis" card: two large white numbers
/// (solving strength and the week's training hours) and the six days' activity columns.
class _PerformanceCard extends StatelessWidget {
  const _PerformanceCard({required this.data, required this.fill});

  /// The summary snapshot from which the numbers and activity-column ratios are taken.
  final DashboardSnapshot data;

  /// Does the card fill a fixed height from the wide row? Then the columns area
  /// stretches; otherwise it takes a fixed height on narrow screens.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    // Converting the week's minutes into the frame format "7h 15m".
    final hours = data.weeklyMinutes ~/ 60;
    final minutes = data.weeklyMinutes % 60;

    return BentoCard(
      color: AppColors.ink,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: the title in white on the right, and a dark-gray "Weekly" pill
          // at the opposite end as in the frame.
          Row(
            children: [
              Expanded(
                child: Text(
                  context.t('تحليل الأداء', 'Performance Analysis'),
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  context.t('أسبوعي', 'Weekly'),
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // The two large numbers side by side, each with its description below it.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _DarkNumber(
                  value: data.submissionsCount == 0
                      ? '—'
                      : '${data.solutionStrength}%',
                  label: context.t('قوة الحل: المحلولة من اللي جرّبته',
                      'Solve strength: solved of attempted'),
                ),
              ),
              Expanded(
                child: _DarkNumber(
                  value:
                      data.weeklyMinutes == 0 ? '—' : '${hours}h ${minutes}m',
                  label: context.t(
                      'وقت سباقاتك هذا الأسبوع', 'Your race time this week'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          // Activity columns fill the rest of the card height when it stretches in the wide
          // row, and at a comfortable fixed height on narrow screens.
          if (fill)
            Expanded(child: _ActivityChart(values: data.activity))
          else
            SizedBox(
              height: 170,
              child: _ActivityChart(values: data.activity),
            ),
        ],
      ),
    );
  }
}

/// A large white number with its gray description below it, inside the black card.
class _DarkNumber extends StatelessWidget {
  const _DarkNumber({required this.value, required this.label});

  /// Displayed value (e.g. "85%" or "7h 15m").
  final String value;

  /// Description of the value below it (e.g. "Solving strength").
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The value scales down proportionally on narrow screens instead of wrapping to two lines
        // like "7h 15m" on a phone.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontSize: 52,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.ibmPlexSansArabic(
            color: Colors.white60,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}

/// The six weekly-activity columns inside the black card.
///
/// The columns are dark gray, the tallest lime and the next one lavender
/// as in the frame, all with rounded corners aligned on a single baseline.
class _ActivityChart extends StatelessWidget {
  const _ActivityChart({required this.values});

  /// Column height ratios between zero and one, in day order.
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    // Identifying the tallest column to color it lime, and the next one lavender.
    // With no activity at all (all values zero) no column is colored, so it does not look
    // as if there were fake activity.
    var tallest = -1;
    for (var i = 0; i < values.length; i++) {
      if (values[i] > 0 && (tallest < 0 || values[i] > values[tallest])) {
        tallest = i;
      }
    }
    final lavenderIndex =
        tallest >= 0 && tallest + 1 < values.length ? tallest + 1 : -1;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Column-area height: what is actually available, with a minimum so the
        // columns do not shrink on short screens, and a maximum so they do not
        // stretch needlessly on tall screens.
        final chartHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight.clamp(120.0, 220.0)
            : 160.0;
        return SizedBox(
          height: chartHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Container(
                      // Minimum height so even the weakest day stays visible.
                      height: 26 + (chartHeight - 26) * values[i],
                      decoration: BoxDecoration(
                        color: i == tallest
                            ? AppColors.lime
                            : i == lavenderIndex
                                ? AppColors.lavender
                                : Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The tall white card on the frame's left: "Problems solved", a huge number and a growth
/// badge, three overlapping colored topic circles, and two progress bars below it.
class _SolvedCard extends StatelessWidget {
  const _SolvedCard({required this.data, required this.fill});

  /// The summary snapshot from which the numbers and topics are taken.
  final DashboardSnapshot data;

  /// Does the card fill the wide row's height? Then flexible space before the two progress
  /// bars absorbs height differences; otherwise a fixed distance on narrow screens.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    // Progress-bar colors in order as in the frame: lavender, then black.
    const barColors = [AppColors.lavender, AppColors.ink];

    return BentoCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: the title on the right and the lime growth badge opposite it.
          Row(
            children: [
              Expanded(
                child: Text(
                  context.t('مسائل حللتها وقُبلت', 'Solved & accepted'),
                  style: GoogleFonts.cairo(
                    color: context.text,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _Badge(
                label: _deltaBadge(context, data.solvedDeltaPercent),
                color: AppColors.lime,
              ),
            ],
          ),
          const SizedBox(height: 8),
          // The huge number heading the card as in the frame.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '${data.solved}',
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 92,
                fontWeight: FontWeight.w900,
                height: 1.05,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // The overlapping topic circles, or an honest empty note when
          // nothing is solved yet (never padded starter topics).
          if (data.topics.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Text(
                context.t(
                  'لسه مفيش مسائل محلولة — أول حل هيظهر هنا '
                      'بتوزيعه على الموضوعات.',
                  'No solved problems yet — your first solve will '
                      'show up here by topic.',
                ),
                style: GoogleFonts.ibmPlexSansArabic(
                  color: context.subText,
                  fontSize: 16,
                  height: 1.7,
                ),
              ),
            )
          else
            _TopicCircles(topics: data.topics),
          if (fill) const Spacer() else const SizedBox(height: 24),
          if (fill) const SizedBox(height: 24),
          // Progress bars for the first two topics below the card.
          for (var i = 0; i < 2 && i < data.topics.length; i++) ...[
            if (i > 0) const SizedBox(height: 18),
            _TopicBar(topic: data.topics[i], color: barColors[i]),
          ],
        ],
      ),
    );
  }
}

/// Three overlapping colored circles showing the distribution of problems across topics:
/// large lavender for the first topic, medium black for the second with white text,
/// and small lime for the third, each circle holding the count and topic name.
class _TopicCircles extends StatelessWidget {
  const _TopicCircles({required this.topics});

  /// The three topics in circle order from largest to smallest.
  final List<TopicProgress> topics;

  @override
  Widget build(BuildContext context) {
    // Circle colors in order as in the frame.
    const colors = [AppColors.lavender, AppColors.ink, AppColors.lime];
    // Text colors inside each circle: dark on light, and white on the black one.
    const textColors = [AppColors.ink, Colors.white, AppColors.onLime];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Scaling the whole cluster down proportionally on cards narrower than the frame
        // so the circles do not overflow the card bounds on a phone.
        final scale = (constraints.maxWidth / 370).clamp(0.72, 1.0);
        double s(double value) => value * scale;

        // Only the topics that really exist are drawn (one to three);
        // missing slots stay empty instead of showing invented topics.
        final slots = <Widget Function(TopicProgress)>[
          (topic) => Positioned(
                right: s(24),
                top: 0,
                child: _Circle(
                  topic: topic,
                  diameter: s(230),
                  color: colors[0],
                  textColor: textColors[0],
                  numberSize: s(56),
                ),
              ),
          (topic) => Positioned(
                left: 0,
                top: s(78),
                child: _Circle(
                  topic: topic,
                  diameter: s(176),
                  color: colors[1],
                  textColor: textColors[1],
                  numberSize: s(44),
                ),
              ),
          (topic) => Positioned(
                left: s(118),
                bottom: 0,
                child: _Circle(
                  topic: topic,
                  diameter: s(126),
                  color: colors[2],
                  textColor: textColors[2],
                  numberSize: s(34),
                ),
              ),
        ];
        return SizedBox(
          height: s(300),
          child: Stack(
            children: [
              for (var i = 0; i < topics.length && i < slots.length; i++)
                slots[i](topics[i]),
            ],
          ),
        );
      },
    );
  }
}

/// One topic circle: the count in bold Cairo and the topic name below it.
class _Circle extends StatelessWidget {
  const _Circle({
    required this.topic,
    required this.diameter,
    required this.color,
    required this.textColor,
    required this.numberSize,
  });

  /// Data of the topic shown inside the circle.
  final TopicProgress topic;

  /// Circle diameter in pixels.
  final double diameter;

  /// Circle background color.
  final Color color;

  /// Text color inside the circle, suiting its background.
  final Color textColor;

  /// Font size of the count inside the circle.
  final double numberSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '${topic.solvedCount}',
              style: GoogleFonts.cairo(
                color: textColor,
                fontSize: numberSize,
                fontWeight: FontWeight.w900,
                height: 1.05,
              ),
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              topic.name,
              style: GoogleFonts.cairo(
                color: textColor,
                fontSize: numberSize * 0.42,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One topic's progress bar below the problems card: name and percentage above
/// a colored bar filling from the start side (the right in RTL).
class _TopicBar extends StatelessWidget {
  const _TopicBar({required this.topic, required this.color});

  /// Topic data: name and mastery percentage.
  final TopicProgress topic;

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
                '${topic.percent}%',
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
                  height: 12,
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
                    width: constraints.maxWidth * topic.percent / 100,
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

/// The lime banner at the bottom of the screen: "Your next session", the simulation description,
/// a white pill with the time, and a black button opening the training screen.
class _NextSessionBanner extends StatelessWidget {
  const _NextSessionBanner({required this.data});

  /// The summary snapshot from which the session description and time are taken.
  final DashboardSnapshot data;

  @override
  Widget build(BuildContext context) {
    // The weakest topic from the user's data is the reason for the next step,
    // and an empty account is guided to a first concrete action instead of vague zero numbers.
    final weakest = data.topics.isEmpty
        ? null
        : data.topics.reduce((a, b) => a.percent <= b.percent ? a : b);
    final why = data.solved == 0
        ? context.t(
            'لسه ما حللتش أول مسألة — ابدأ بمشهد بصري واحد واكتب حله، '
                'وبعدها أرقامك هنا هتتبني من تسليماتك الحقيقية.',
            'No solved problem yet — start with one visual scene and code it.',
          )
        : weakest == null
            ? data.nextSessionDescription
            : context.t(
                '${data.nextSessionDescription} — لأن أضعف موضوع عندك '
                    'دلوقتي هو ${weakest.name} بنسبة إتقان ${weakest.percent}%.',
                '${data.nextSessionDescription} — weakest topic: '
                    '${weakest.name} at ${weakest.percent}%.',
              );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('خطوتك التالية الآن', 'Your next step now'),
          style: GoogleFonts.cairo(
            color: AppColors.onLime,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          why,
          style: GoogleFonts.ibmPlexSansArabic(
            color: AppColors.onLime,
            fontSize: 16,
            height: 1.6,
          ),
        ),
      ],
    );

    // The white time pill.
    final whenPill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        data.nextSessionWhen,
        style: GoogleFonts.ibmPlexSansArabic(
          color: AppColors.ink,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    // The black start-simulation button, navigating to the training screen.
    final startButton = FilledButton(
      onPressed: () => context.go(AppRoutes.problems),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(context.t('افتح مسألة اليوم', "Open today's problem")),
    );

    return BentoCard(
      color: AppColors.lime,
      padding: const EdgeInsets.all(28),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // On wide width: text on the right, and the time and button at the opposite
          // end as in the frame; on narrow width everything stacks vertically.
          if (constraints.maxWidth >= 700) {
            return Row(
              children: [
                Expanded(child: texts),
                const SizedBox(width: 20),
                whenPill,
                const SizedBox(width: 14),
                startButton,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              texts,
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [whenPill, startButton],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Small colored pill badge with dark text, e.g. "+12%" or "AC".
class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  /// Badge text.
  final String label;

  /// Badge background color from the light identity colors.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          label,
          style: GoogleFonts.cairo(
            color: AppColors.onLime,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

/// Next-lesson card from the learning path: the first not-yet-completed lesson with
/// its goal and its stage completion percentage, computed from the user's real progress.
/// When loading fails the card disappears instead of showing mock data.
class _NextLessonCard extends StatefulWidget {
  const _NextLessonCard({this.repository});

  final LearningRepository? repository;

  @override
  State<_NextLessonCard> createState() => _NextLessonCardState();
}

class _NextLessonCardState extends State<_NextLessonCard> {
  LearningLesson? _next;
  int _stageDone = 0;
  int _stageTotal = 0;
  bool _allDone = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repository = widget.repository ?? const SupabaseLearningRepository();
    try {
      final lessons = await repository.getLessons();
      final completed = await repository.getCompletedSlugs();
      if (!mounted || lessons.isEmpty) return;
      LearningLesson? next;
      for (final lesson in lessons) {
        if (!completed.contains(lesson.slug)) {
          next = lesson;
          break;
        }
      }
      final stage = next?.stage ?? lessons.last.stage;
      final stageLessons = lessons.where((l) => l.stage == stage).toList();
      setState(() {
        _next = next;
        _allDone = next == null;
        _stageTotal = stageLessons.length;
        _stageDone =
            stageLessons.where((l) => completed.contains(l.slug)).length;
      });
    } catch (_) {
      // Without real data we do not show a mock lesson card.
    }
  }

  @override
  Widget build(BuildContext context) {
    final next = _next;
    if (next == null && !_allDone) return const SizedBox.shrink();
    final percent =
        _stageTotal == 0 ? 0 : (_stageDone * 100 / _stageTotal).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: BentoCard(
        color: AppColors.lavender,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _allDone
                        ? 'أكملت مسار التعلم كله'
                        : 'درسُك التالي في المسار: ${next!.title}',
                    style: GoogleFonts.cairo(
                      color: AppColors.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _allDone
                        ? 'راجع بسرعة أو ادخل مسائل ICPC مباشرة.'
                        : '${next!.goal} — أكملت $_stageDone من '
                            '$_stageTotal في هذه المرحلة ($percent%).',
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: AppColors.ink,
                      fontSize: 14.5,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            FilledButton(
              onPressed: () => context.go(
                _allDone
                    ? AppRoutes.learning
                    : '${AppRoutes.lesson}?slug=${next!.slug}',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: Colors.white,
              ),
              child: Text(_allDone ? 'خريطة المسار' : 'افتح الدرس'),
            ),
          ],
        ),
      ),
    );
  }
}
