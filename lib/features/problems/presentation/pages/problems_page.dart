// شاشة قائمة المسائل كما في فريم Figma الحقيقي.
//
// التخطيط: هيكل التطبيق المشترك (شريط جانبي أسود شمالًا وشريط علوي
// فيه البحث)، ثم عنوان «المسائل» ووصفه، وفلاتر موضوعات على شكل
// كبسولات (الكل أسود عند اختياره)، وجدول أبيض بأعمدة المسألة
// والكود والموضوع والمستوى والحالة الملوّنة، وأسفله كارت أسود
// «مقترح لك اليوم» بزر ليموني. البحث والفلترة من ProblemsCubit،
// والضغط على صف يفتح الشرح البصري.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/app_shell.dart';

import '../../domain/entities/problem.dart';
import '../cubit/problems_cubit.dart';

/// شاشة قائمة مسائل التدريب مع البحث والفلترة بالموضوع.
class ProblemsPage extends StatelessWidget {
  const ProblemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProblemsCubit(),
      child: const _ProblemsView(),
    );
  }
}

/// جسم الشاشة بعد إنشاء الـ Cubit، حتى يصل البحث في الشريط العلوي
/// والفلاتر والجدول كلها إلى الحالة نفسها.
class _ProblemsView extends StatelessWidget {
  const _ProblemsView();

  /// فلاتر الموضوعات كما في Figma، وnull يعني «الكل».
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
          title: 'المسائل',
          subtitle:
              'اختار مسألة حسب الموضوع والمستوى، وابدأ بالشرح البصري قبل الكود.',
          // بحث الشريط العلوي يفلتر الجدول لحظيًّا بالاسم أو الكود.
          onSearch: context.read<ProblemsCubit>().search,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              const SizedBox(height: 22),
              const _TodaySuggestion(),
            ],
          ),
        );
      },
    );
  }
}

/// صف فلاتر الموضوعات: كبسولات بيضاء، والمختار منها أسود بنص أبيض.
/// «الكل» أول كبسولة على اليمين كما في Figma.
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

/// جدول المسائل الأبيض بحواف كبيرة: ترويسة أعمدة ثم صف لكل مسألة،
/// وبين الصفوف خطوط فاصلة رفيعة كما في Figma.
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

/// ترويسة أعمدة الجدول: المسألة، الكود، الموضوع، المستوى، الحالة.
/// نسب الأعمدة ثابتة هنا وفي الصفوف حتى تصطف القيم تحت عناوينها.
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

/// صف مسألة واحدة؛ الضغط عليه يفتح شاشة الشرح البصري.
class _ProblemRow extends StatelessWidget {
  const _ProblemRow({required this.problem});

  final Problem problem;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go(AppRoutes.problemStatement),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 17),
        child: Row(
          children: [
            Expanded(
              flex: 34,
              child: Text(
                problem.title,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: context.text,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                ),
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

/// شارة حالة المسألة الملوّنة كما في Figma: ليموني للمقبولة، ولافندر
/// للمحاولات، وأصفر للإجابة الخاطئة، ورمادي فاتح لمن لم تبدأ.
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

/// كارت «مقترح لك اليوم» الأسود أسفل الجدول كما في Figma: عنوان
/// ووصف على اليمين، وزر ليموني «ابدأ الخطة» على الشمال يفتح التدريب.
class _TodaySuggestion extends StatelessWidget {
  const _TodaySuggestion();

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
                  'مسألتان DP بمستوى متوسط + مراجعة خطأ Greedy الأخير',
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
              onPressed: () => context.go(AppRoutes.training),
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
              child: const Text('ابدأ الخطة'),
            ),
          ),
        ],
      ),
    );
  }
}

/// كارت خطأ التحميل مع زر إعادة المحاولة.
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

/// كارت حالة عدم وجود نتائج للبحث أو الفلتر الحالي، مع مسحهما.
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
