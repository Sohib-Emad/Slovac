// شاشة نص المسألة والشرح البصري من أربع مراحل مع روابط الرجوع ومساحة الكود.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/bento_card.dart';
import 'package:slovac/core/widgets/buttons.dart';
import 'package:slovac/core/widgets/pill_badge.dart';

import '../../domain/entities/problem_statement.dart';
import '../cubit/problem_statement_cubit.dart';

class ProblemStatementPage extends StatelessWidget {
  const ProblemStatementPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(create: (_) => ProblemStatementCubit(), child: const _StatementView());
}

class _StatementView extends StatelessWidget {
  const _StatementView();
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 700;
    return Scaffold(backgroundColor: context.bg, body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1240), child: BlocBuilder<ProblemStatementCubit, ProblemStatementState>(builder: (context, state) {
      if (state.loading) return const Center(child: CircularProgressIndicator());
      if (state.error != null || state.statement == null) return Center(child: Text(state.error ?? 'المسألة غير متاحة'));
      final p = state.statement!;
      final step = p.steps[state.step];
      return ListView(padding: EdgeInsets.all(mobile ? 16 : 30), children: [
        Row(children: [IconButton(onPressed: () => context.go(AppRoutes.problems), icon: const Icon(Icons.arrow_forward_rounded)), const Expanded(child: Text('نص المسألة', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800))), const PillBadge(label: 'Problem 1024')]),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 900;
          final statement = _StatementDetails(problem: p);
          final explainer = _Explanation(problem: p, stepIndex: state.step, onNext: context.read<ProblemStatementCubit>().next, onPrevious: context.read<ProblemStatementCubit>().previous);
          if (!wide) return Column(children: [statement, const SizedBox(height: 16), explainer]);
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 5, child: statement), const SizedBox(width: 16), Expanded(flex: 6, child: explainer)]);
        }),
        const SizedBox(height: 16),
        BentoCard(color: AppColors.codeBg, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('حل مرجعي · C++17', style: TextStyle(color: AppColors.lime, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          const Directionality(textDirection: TextDirection.ltr, child: SelectableText('queue<pair<int,int>> q;\ndist[sr][sc] = 0;\nq.push({sr, sc});\nwhile (!q.empty()) {\n  auto [r, c] = q.front(); q.pop();\n  for (auto [dr, dc] : dirs) {\n    int nr = r + dr, nc = c + dc;\n    if (valid(nr, nc) && dist[nr][nc] == -1) {\n      dist[nr][nc] = dist[r][c] + 1;\n      q.push({nr, nc});\n    }\n  }\n}', style: TextStyle(color: Color(0xFFF2F2EC), fontFamily: 'monospace', height: 1.55))),
        ])),
        const SizedBox(height: 16),
        BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('أخطاء شائعة', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), const SizedBox(height: 8), _Mistake(text: 'نسيان تعليم الخلية كمزارة قبل إضافتها للطابور.'), _Mistake(text: 'السماح بالحركة قطريًا رغم أن المطلوب أربع اتجاهات.'), _Mistake(text: 'عدم التحقق من حدود الصف والعمود قبل قراءة الخلية.') ])),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 10, children: [PrimaryButton(label: 'افتح مساحة الكود', icon: Icons.code_rounded, onPressed: () => context.go(AppRoutes.workspace)), SecondaryButton(label: 'ارجع لقائمة المسائل', icon: Icons.arrow_forward_rounded, onPressed: () => context.go(AppRoutes.problems))]),
      ]);
    })))));
  }
}

class _StatementDetails extends StatelessWidget {
  const _StatementDetails({required this.problem});
  final ProblemStatement problem;
  @override
  Widget build(BuildContext context) => BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(problem.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
    const SizedBox(height: 10),
    Wrap(spacing: 8, children: [PillBadge(label: problem.topic), PillBadge(label: problem.difficulty, color: AppColors.lavender)]),
    const SizedBox(height: 14),
    Text('الوقت: ${problem.timeLimit}  ·  الذاكرة: ${problem.memoryLimit}', style: TextStyle(color: context.subText)),
    const Divider(height: 28),
    Text(problem.statement),
    const SizedBox(height: 18),
    const Text('المدخلات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)), Text(problem.input),
    const SizedBox(height: 12), const Text('المخرجات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)), Text(problem.output),
    const SizedBox(height: 16),
    const Text('Sample Input', textDirection: TextDirection.ltr, style: TextStyle(fontWeight: FontWeight.w800)),
    _CodeBox(code: problem.sampleInput),
    const SizedBox(height: 8), const Text('Sample Output', textDirection: TextDirection.ltr, style: TextStyle(fontWeight: FontWeight.w800)),
    _CodeBox(code: problem.sampleOutput),
  ]));
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({required this.code});
  final String code;
  @override
  Widget build(BuildContext context) => Container(width: double.infinity, margin: const EdgeInsets.only(top: 6), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.codeBg, borderRadius: BorderRadius.circular(16)), child: Directionality(textDirection: TextDirection.ltr, child: SelectableText(code, style: const TextStyle(color: Color(0xFFF2F2EC), fontFamily: 'monospace'))));
}

class _Explanation extends StatelessWidget {
  const _Explanation({required this.problem, required this.stepIndex, required this.onNext, required this.onPrevious});
  final ProblemStatement problem;
  final int stepIndex;
  final VoidCallback onNext, onPrevious;
  @override
  Widget build(BuildContext context) {
    final steps = problem.steps;
    final step = steps[stepIndex];
    return BentoCard(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [const Expanded(child: Text('الشرح البصري', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800))), Text('${stepIndex + 1} / ${steps.length}', textDirection: TextDirection.ltr, style: TextStyle(color: context.subText))]),
      const SizedBox(height: 10), ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: (stepIndex + 1) / steps.length, minHeight: 7)),
      const SizedBox(height: 16),
      Container(height: 210, decoration: BoxDecoration(color: context.bg, borderRadius: BorderRadius.circular(22)), child: CustomPaint(painter: _GridPainter(step: stepIndex, dark: context.isDark), child: const SizedBox.expand())),
      const SizedBox(height: 14),
      Text(step.title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
      Text(step.description),
      const SizedBox(height: 8), Text(step.caption, style: TextStyle(color: context.subText)),
      const SizedBox(height: 16),
      Row(children: [OutlinedButton.icon(onPressed: stepIndex == 0 ? null : onPrevious, icon: const Icon(Icons.arrow_forward_rounded), label: const Text('السابق')), const Spacer(), FilledButton.icon(onPressed: stepIndex == steps.length - 1 ? null : onNext, icon: const Icon(Icons.arrow_back_rounded), label: const Text('التالي'))]),
    ]));
  }
}

// رسم الشبكة يتغير بين المراحل: خريطة، رؤوس Graph، مسار BFS ثم المسار النهائي.
class _GridPainter extends CustomPainter {
  const _GridPainter({required this.step, required this.dark});
  final int step;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    const rows = 5, cols = 7;
    final cell = math.min(size.width / (cols + 1), size.height / (rows + 1));
    final left = (size.width - cell * cols) / 2, top = (size.height - cell * rows) / 2;
    final wall = <int>{3, 12, 19, 24, 25};
    final path = <int>{0, 1, 2, 9, 10, 11, 16, 17, 18, 23, 26, 30, 31, 32, 33};
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final index = r * cols + c;
        final rect = RRect.fromRectAndRadius(Rect.fromLTWH(left + c * cell + 3, top + r * cell + 3, cell - 6, cell - 6), const Radius.circular(8));
        final fill = wall.contains(index) ? const Color(0xFF25262C) : (step >= 2 && path.contains(index) ? AppColors.lime : (step == 1 ? AppColors.lavender.withValues(alpha: .55) : (dark ? const Color(0xFF30313A) : Colors.white)));
        canvas.drawRRect(rect, Paint()..color = fill);
        if (index == 0 || index == 26) {
          final tp = TextPainter(text: TextSpan(text: index == 0 ? 'S' : 'T', style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900, fontSize: 13)), textDirection: TextDirection.ltr)..layout();
          tp.paint(canvas, Offset(rect.left + (cell - tp.width) / 2, rect.top + (cell - tp.height) / 2));
        }
      }
    }
  }
  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => oldDelegate.step != step || oldDelegate.dark != dark;
}

class _Mistake extends StatelessWidget {
  const _Mistake({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 20), const SizedBox(width: 8), Expanded(child: Text(text))]));
}
