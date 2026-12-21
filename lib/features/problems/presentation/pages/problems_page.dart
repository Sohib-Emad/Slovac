// Problem-list screen as in the real Figma frame.
//
// Layout: the shared app shell (a black sidebar on the left and a top bar
// with search), then the "Problems" title and its description, topic filters as
// pills ("All" is black when selected), and a white table with problem,
// code, topic, level, and colored status columns, with a black
// "Suggested for you today" card with a lime button below it. Search and filtering come from ProblemsCubit,
// and tapping a row opens the visual explanation.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/app_shell.dart';

import '../../data/repositories/supabase_problems_repository.dart';
import '../../domain/entities/problem.dart';
import '../cubit/problems_cubit.dart';
import '../../domain/repositories/problems_repository.dart';

/// Training problem-list screen with search and filtering by topic.
class ProblemsPage extends StatelessWidget {
  const ProblemsPage({super.key, this.repository, this.initialQuery = ''});

  /// The data source; null means the real Supabase repository,
  /// and tests pass their mock repository here.
  final ProblemsRepository? repository;

  /// Search text arriving in the link (?q=...), applied immediately
  /// and shown in the top-bar search field.
  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A new link query while already on this screen recreates the
      // Cubit so the search actually applies instead of being ignored.
      key: ValueKey(initialQuery),
      create: (_) => repository == null
          ? ProblemsCubit(
              const SupabaseProblemsRepository(),
              initialQuery,
            )
          : ProblemsCubit(repository!, initialQuery),
      child: _ProblemsView(initialQuery: initialQuery),
    );
  }
}

/// The screen body after creating the Cubit, so the top-bar search,
/// the filters, and the table all reach the same state.
class _ProblemsView extends StatelessWidget {
  const _ProblemsView({this.initialQuery = ''});

  /// Link search text shown in the top-bar field on arrival.
  final String initialQuery;

  /// The topic filters as in Figma, where null means "All".
  static const _topics = <String?>[
    null,
    'DP',
    'Graphs',
    'Greedy',
    'Math',
    'Strings',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProblemsCubit, ProblemsState>(
      builder: (context, state) {
        return AppShell(
          activeRoute: AppRoutes.problems,
          title: 'أنت هنا: اختر مسألتك التالية',
          subtitle:
              'مسألة اليوم المقترحة في الأعلى بسببها، وكل مسألة تقولك هتتعلم إيه ووقتها المتوقع وحالتك معها.',
          // Top-bar search filters the table instantly by name or code.
          onSearch: context.read<ProblemsCubit>().search,
          initialSearch: initialQuery,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TodaySuggestion(state: state),
              const SizedBox(height: 22),
              _TopicFilters(
                topics: _topics,
                selected: state.topic,
                onSelect: context.read<ProblemsCubit>().setTopic,
              ),
              const SizedBox(height: 22),
              if (state.loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 64),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.error != null)
                _ErrorCard(
                  message: state.error!,
                  onRetry: context.read<ProblemsCubit>().load,
                )
              else if (state.visible.isEmpty)
                _EmptyCard(onClear: context.read<ProblemsCubit>().clearFilters)
              else
                _ProblemsTable(problems: state.visible),
            ],
          ),
        );
      },
    );
  }
}

/// Topic-filter row: white pills, with the selected one black with white text.
/// "All" is the first pill on the right, as in Figma.
class _TopicFilters extends StatelessWidget {
  const _TopicFilters({
    required this.topics,
    required this.selected,
    required this.onSelect,
  });

  final List<String?> topics;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final topic in topics)
          Material(
            color: topic == selected ? AppColors.ink : context.card,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: () => onSelect(topic),
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 13),
                child: Text(
                  topic ?? 'الكل',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: topic == selected ? Colors.white : context.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The white problems table with large rounded corners: a column header, then a row per problem,
/// with thin divider lines between rows, as in Figma.
class _ProblemsTable extends StatelessWidget {
  const _ProblemsTable({required this.problems});

  final List<Problem> problems;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 10),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          const _TableHeader(),
          for (var i = 0; i < problems.length; i++) ...[
            _ProblemRow(problem: problems[i]),
            if (i != problems.length - 1)
              Divider(
                height: 1,
                color: context.subText.withValues(alpha: 0.18),
              ),
          ],
        ],
      ),
    );
  }
}

/// Table column header: Problem, Code, Topic, Level, Status.
/// Column proportions are fixed here and in the rows so values align under their headings.
class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final style = GoogleFonts.ibmPlexSansArabic(
      color: context.subText,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(flex: 34, child: Text('المسألة', style: style)),
          Expanded(flex: 14, child: Text('الكود', style: style)),
          Expanded(flex: 16, child: Text('الموضوع', style: style)),
          Expanded(flex: 14, child: Text('المستوى', style: style)),
          Expanded(
            flex: 22,
            child: Text('الحالة', style: style, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

/// A single problem row; tapping it opens the visual explanation screen.
class _ProblemRow extends StatelessWidget {
  const _ProblemRow({required this.problem});

  final Problem problem;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      // Tapping opens the visual explanation for the same problem first, not the editor directly.
      onTap: () =>
          context.go('${AppRoutes.problemStatement}?code=${problem.code}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 17),
        child: Row(
          children: [
            Expanded(
              flex: 34,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    problem.title,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: context.text,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _learnLine(problem),
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: context.subText,
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 14,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  problem.code,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 16,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                  decoration: BoxDecoration(
                    color: context.bg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      problem.topic,
                      style: GoogleFonts.ibmPlexSansArabic(
                        color: context.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 14,
              child: Text(
                problem.level,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: context.subText,
                  fontSize: 15,
                ),
              ),
            ),
            Expanded(
              flex: 22,
              child: _StatusBadge(problem: problem),
            ),
          ],
        ),
      ),
    );
  }
}

/// A "What you will learn" line for each problem: the skill from its topic and the expected time
/// from its level, so the student chooses knowing what they will gain and how long it will take.
String _learnLine(Problem problem) {
  final skill = switch (problem.topic) {
    'DP' => 'هتتعلم قرار آخد/أسيب وبناء جدول dp',
    'Graphs' => 'هتتعلم البحث في الرسم وانتشار الزيارة',
    'Greedy' => 'هتتعلم الاختيار الجشع الآمن وترتيبه الصحيح',
    'Math' => 'هتتعلم المجاميع التراكمية وشرط الإمكان',
    'Strings' => 'هتتعلم دالة البادئة pi من KMP',
    'Trees' => 'هتتعلم بحثين على الشجرة وقياس القطر',
    'Binary Search' => 'هتتعلم البحث الثنائي على الإجابة',
    'Data Structures' => 'هتتعلم الكومتين وموازنة الوسيط',
    _ => 'هتتعلم فكرة ${problem.topic} بمشهد بصري',
  };
  final minutes = switch (problem.level) {
    'سهل' => 20,
    'صعب' => 50,
    _ => 35,
  };
  return '$skill · وقت متوقع $minutes دقيقة';
}

/// The problem's colored status badge as in Figma: lime for accepted, lavender
/// for attempts, yellow for a wrong answer, and light gray for not started.
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.problem});

  final Problem problem;

  @override
  Widget build(BuildContext context) {
    final color = switch (problem.status) {
      ProblemStatus.accepted => AppColors.lime,
      ProblemStatus.attempted => AppColors.lavender,
      ProblemStatus.wrongAnswer => const Color(0xFFF2C94C),
      ProblemStatus.timeLimit => const Color(0xFFF2C94C),
      ProblemStatus.notTried => context.bg,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        problem.statusDetail,
        textAlign: TextAlign.center,
        style: GoogleFonts.ibmPlexSansArabic(
          color: AppColors.onLime,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// The black "Suggested for you today" card below the table as in Figma: a title
/// and description on the right, and a lime "Start the plan" button on the left that opens training.
class _TodaySuggestion extends StatelessWidget {
  const _TodaySuggestion({required this.state});

  /// The problems state, for computing the suggestion from the user's data.
  final ProblemsState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مقترح لك اليوم',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  state.suggested == null
                      ? state.suggestedReason
                      : '${state.suggested!.title} — ${state.suggested!.code} · ${state.suggested!.topic}\n${state.suggestedReason}',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: Colors.white70,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: state.suggested == null
                  ? () => context.go(AppRoutes.training)
                  : () => context.go(
                        '${AppRoutes.problemStatement}?code=${state.suggested!.code}',
                      ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.lime,
                foregroundColor: AppColors.onLime,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 44),
                textStyle: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(
                state.suggested == null ? 'شوف خطتك' : 'افتح شرحها البصري',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Load-error card with a retry button.
class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Text(
            message,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.text,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onRetry,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            child: const Text('حاول تاني'),
          ),
        ],
      ),
    );
  }
}

/// Empty-state card for no results for the current search or filter, with a way to clear them.
class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Text(
            'مفيش مسائل مطابقة لبحثك أو الفلتر ده.',
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.text,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onClear,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            child: const Text('امسح البحث والفلتر'),
          ),
        ],
      ),
    );
  }
}
