// شاشة استكشاف المسائل: إحصائيات سريعة، بحث وفلاتر، ثم بطاقات المسائل.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/bento_card.dart';
import 'package:slovac/core/widgets/pill_badge.dart';

import '../../domain/entities/problem.dart';
import '../cubit/problems_cubit.dart';

class ProblemsPage extends StatelessWidget {
  const ProblemsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => ProblemsCubit(),
        child: const _ProblemsView(),
      );
}

class _ProblemsView extends StatelessWidget {
  const _ProblemsView();

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 640;
    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: BlocBuilder<ProblemsCubit, ProblemsState>(
              builder: (context, state) => ListView(
                padding: EdgeInsets.all(mobile ? 16 : 30),
                children: [
                  Row(children: [
                    IconButton(onPressed: () => context.go(AppRoutes.landing), icon: const Icon(Icons.arrow_forward_rounded)),
                    const SizedBox(width: 8),
                    const Expanded(child: Text('مسائل التدريب', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800))),
                    const PillBadge(label: 'مسار التعلّم'),
                  ]),
                  const SizedBox(height: 8),
                  Text('كل مسألة خطوة تقرّبك من خط النهاية.', style: TextStyle(color: context.subText, fontSize: 16)),
                  const SizedBox(height: 22),
                  _Stats(problems: state.problems, mobile: mobile),
                  const SizedBox(height: 22),
                  BentoCard(padding: EdgeInsets.all(mobile ? 16 : 22), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    TextField(
                      onChanged: context.read<ProblemsCubit>().search,
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'ابحث باسم المسألة'),
                    ),
                    const SizedBox(height: 14),
                    Wrap(spacing: 10, runSpacing: 10, children: [
                      _FilterDropdown<String?>(label: 'كل الموضوعات', value: state.topic, items: const [null, 'DP', 'Graphs', 'Greedy', 'Math', 'Strings', 'Arrays'], names: const {null: 'كل الموضوعات', 'DP': 'DP', 'Graphs': 'Graphs', 'Greedy': 'Greedy', 'Math': 'Math', 'Strings': 'Strings', 'Arrays': 'Arrays'}, onChanged: context.read<ProblemsCubit>().setTopic),
                      _FilterDropdown<ProblemDifficulty?>(label: 'كل الصعوبات', value: state.difficulty, items: const [null, ProblemDifficulty.easy, ProblemDifficulty.medium, ProblemDifficulty.hard], names: const {null: 'كل الصعوبات', ProblemDifficulty.easy: 'سهل', ProblemDifficulty.medium: 'متوسط', ProblemDifficulty.hard: 'صعب'}, onChanged: context.read<ProblemsCubit>().setDifficulty),
                      _FilterDropdown<ProblemProgress?>(label: 'كل الحالات', value: state.progress, items: const [null, ProblemProgress.solved, ProblemProgress.attempted, ProblemProgress.newProblem], names: const {null: 'كل الحالات', ProblemProgress.solved: 'اتحلت', ProblemProgress.attempted: 'اتحاولت', ProblemProgress.newProblem: 'جديدة'}, onChanged: context.read<ProblemsCubit>().setProgress),
                      _FilterDropdown<ProblemsSort>(label: 'الأحدث', value: state.sort, items: ProblemsSort.values, names: const {ProblemsSort.newest: 'الأحدث', ProblemsSort.easiest: 'الأسهل', ProblemsSort.hardest: 'الأصعب'}, onChanged: (v) { if (v != null) context.read<ProblemsCubit>().setSort(v); }),
                    ]),
                  ])),
                  const SizedBox(height: 18),
                  Row(children: [Text('المسائل', style: Theme.of(context).textTheme.headlineSmall), const Spacer(), Text('${state.visible.length} مسألة', style: TextStyle(color: context.subText))]),
                  const SizedBox(height: 12),
                  if (state.loading) const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
                  else if (state.error != null) _EmptyState(title: 'في مشكلة في التحميل', detail: state.error!, action: 'حاول تاني', onPressed: context.read<ProblemsCubit>().load)
                  else if (state.visible.isEmpty) _EmptyState(title: 'مفيش نتائج دلوقتي', detail: 'جرّب تغيّر البحث أو امسح الفلاتر عشان تظهر مسائل أكتر.', action: 'مسح الفلاتر', onPressed: context.read<ProblemsCubit>().clearFilters)
                  else ...state.visible.map((problem) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _ProblemTile(problem: problem, onTap: () => context.go(AppRoutes.problemStatement))))
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// بطاقات الأرقام تحافظ على شكل Bento وتتكيف إلى عمود واحد على الهاتف.
class _Stats extends StatelessWidget {
  const _Stats({required this.problems, required this.mobile});
  final List<Problem> problems;
  final bool mobile;
  @override
  Widget build(BuildContext context) {
    final solved = problems.where((p) => p.progress == ProblemProgress.solved).length;
    final focused = problems.where((p) => p.progress != ProblemProgress.solved).map((p) => p.topic).toSet().take(2).join(' · ');
    final cards = [
      _StatCard(number: '$solved', label: 'مسألة اتحلت', color: AppColors.lime),
      _StatCard(number: '${problems.isEmpty ? 0 : (solved * 100 / problems.length).round()}%', label: 'نسبة الحل', color: AppColors.lavender),
      _StatCard(number: focused.isEmpty ? '—' : focused, label: 'محتاج تركيز', color: context.card, compact: true),
    ];
    return LayoutBuilder(builder: (context, box) {
      final cols = box.maxWidth < 640 ? 1 : 3;
      if (cols == 1) return Column(children: [for (final card in cards) Padding(padding: const EdgeInsets.only(bottom: 10), child: card)]);
      return Row(children: [for (var i = 0; i < cards.length; i++) ...[Expanded(child: cards[i]), if (i < cards.length - 1) const SizedBox(width: 12)]]);
    });
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.number, required this.label, required this.color, this.compact = false});
  final String number, label;
  final Color color;
  final bool compact;
  @override
  Widget build(BuildContext context) => BentoCard(color: color, padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(number, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: compact ? 28 : 42, fontWeight: FontWeight.w800, color: color == context.card ? context.text : AppColors.ink)),
    Text(label, style: TextStyle(color: color == context.card ? context.subText : AppColors.ink, fontWeight: FontWeight.w600)),
  ]));
}

class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({required this.label, required this.value, required this.items, required this.names, required this.onChanged});
  final String label;
  final T value;
  final List<T> items;
  final Map<T, String> names;
  final ValueChanged<T?> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: context.bg, borderRadius: BorderRadius.circular(99)),
    child: DropdownButton<T>(value: value, underline: const SizedBox.shrink(), borderRadius: BorderRadius.circular(18), hint: Text(label), items: items.map((item) => DropdownMenuItem<T>(value: item, child: Text(names[item] ?? label))).toList(), onChanged: onChanged),
  );
}

class _ProblemTile extends StatelessWidget {
  const _ProblemTile({required this.problem, required this.onTap});
  final Problem problem;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final difficulty = switch (problem.difficulty) { ProblemDifficulty.easy => 'سهل', ProblemDifficulty.medium => 'متوسط', ProblemDifficulty.hard => 'صعب' };
    final status = switch (problem.progress) { ProblemProgress.solved => 'اتحلت', ProblemProgress.attempted => 'اتحاولت', ProblemProgress.newProblem => 'جديدة' };
    return Material(color: Colors.transparent, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(24), child: BentoCard(padding: const EdgeInsets.all(20), child: Wrap(alignment: WrapAlignment.spaceBetween, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
      SizedBox(width: MediaQuery.sizeOf(context).width < 640 ? 260 : 430, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(problem.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)), const SizedBox(height: 7), Text('${problem.topic}  ·  ${problem.acceptance}% قبول', textDirection: TextDirection.ltr, style: TextStyle(color: context.subText))]),
      Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [PillBadge(label: difficulty, color: problem.difficulty == ProblemDifficulty.hard ? AppColors.lavender : AppColors.lime), _SoftTag(label: status), _SoftTag(label: '${problem.attempts} محاولات'), const Icon(Icons.arrow_back_rounded, size: 18)]),
    ]))));
  }
}

class _SoftTag extends StatelessWidget {
  const _SoftTag({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6), decoration: BoxDecoration(color: context.bg, borderRadius: BorderRadius.circular(99)), child: Text(label, style: TextStyle(fontSize: 12, color: context.text)));
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.detail, required this.action, required this.onPressed});
  final String title, detail, action;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => BentoCard(child: Column(children: [const Icon(Icons.search_off_rounded, size: 42), const SizedBox(height: 8), Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), Text(detail, textAlign: TextAlign.center, style: TextStyle(color: context.subText)), const SizedBox(height: 12), FilledButton(onPressed: onPressed, child: Text(action))]));
}
