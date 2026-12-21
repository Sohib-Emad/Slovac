// Problem-explanation screen as in the real Figma frame.
//
// Layout: the shared app shell (a black sidebar on the left), then the
// "Problem explanation" title and its description. First row: the "Problem statement" card on the right
// with the statement, constraint badges, and an Input/Output example, and the wider "Visual explanation" card
// with steps numbered 1-4, a current-step badge, and a graphic scene
// simulating the problem itself (an array, nodes and edges, a grid of cells...) whose
// state changes with each frame, with the current frame's explanation below it.
// Second row: the lime "Common mistakes" card and the black "Reference code" card.
// Step selection comes from ProblemStatementCubit as is.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:go_router/go_router.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/router/last_problem.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/app_shell.dart';
import 'package:slovac/core/widgets/journey_strip.dart';

import '../../domain/entities/problem_statement.dart';
import '../cubit/problem_statement_cubit.dart';
import '../widgets/visual_scene_view.dart';
import '../../data/repositories/supabase_problem_statement_repository.dart';
import '../../domain/repositories/problem_statement_repository.dart';

/// Problem-statement screen with its four-step visual explanation.
class ProblemStatementPage extends StatelessWidget {
  const ProblemStatementPage({
    super.key,
    this.repository,
    this.problemCode = '1730C',
  });

  /// The code of the problem the student chose from the problem list.
  final String problemCode;

  /// The data source; null means the real Supabase repository,
  /// and tests pass their mock repository here.
  final ProblemStatementRepository? repository;

  @override
  Widget build(BuildContext context) {
    // Opening the explanation marks this as the student's current
    // problem, so the workspace opens on it too.
    LastProblem.remember(problemCode);
    return BlocProvider(
      create: (_) => repository == null
          ? ProblemStatementCubit(
              const SupabaseProblemStatementRepository(),
              problemCode,
            )
          : ProblemStatementCubit(repository!, problemCode),
      child: _StatementView(problemCode: problemCode),
    );
  }
}

/// The screen body after creating the Cubit.
class _StatementView extends StatelessWidget {
  const _StatementView({required this.problemCode});

  /// The current problem's code, for the button that moves to the editor.
  final String problemCode;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProblemStatementCubit, ProblemStatementState>(
      builder: (context, state) {
        final statement = state.statement;
        return AppShell(
          activeRoute: AppRoutes.problemStatement,
          title: context.t('شرح المسألة', 'Problem Explanation'),
          subtitle: context.t(
            'أنت في الخطوة ١: افهم المشهد وجرّب المثال، وبعدها اكتب الحل — $problemCode',
            'Step 1: understand the scene and try the example, then code — $problemCode',
          ),
          child: state.loading || statement == null
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 64),
                  child: Center(
                    child: state.error != null
                        ? Text(
                            state.error!,
                            style: GoogleFonts.ibmPlexSansArabic(
                              color: context.text,
                              fontSize: 16,
                            ),
                          )
                        : const CircularProgressIndicator(),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const JourneyStrip(activeStep: 0),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        // On wide screens two rows as in Figma, and on
                        // narrow ones the cards stack so they are not squeezed.
                        final wide = constraints.maxWidth >= 900;
                        final textCard = _ProblemTextCard(statement: statement);
                        final visualCard = _VisualCard(
                          statement: statement,
                          step: state.step,
                          frame: state.frame,
                          onSelectStep:
                              context.read<ProblemStatementCubit>().selectStep,
                        );
                        final mistakesCard =
                            _MistakesCard(mistakes: statement.mistakes);
                        final codeCard =
                            _ReferenceCodeCard(code: statement.referenceCode);
                        if (!wide) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              textCard,
                              const SizedBox(height: 20),
                              visualCard,
                              const SizedBox(height: 20),
                              mistakesCard,
                              const SizedBox(height: 20),
                              codeCard,
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(flex: 38, child: textCard),
                                  const SizedBox(width: 24),
                                  Expanded(flex: 62, child: visualCard),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(flex: 38, child: mistakesCard),
                                  const SizedBox(width: 24),
                                  Expanded(flex: 62, child: codeCard),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    // After understanding the explanation, the student moves to the same problem in the editor.
                    FilledButton.icon(
                      onPressed: () => context.go(
                        '${AppRoutes.workspace}?code=$problemCode',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                        textStyle: GoogleFonts.cairo(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      icon: const Icon(Icons.code_rounded),
                      label: Text(
                        context.t(
                          'فهمت الفكرة — افتح مساحة الكود',
                          'Got it — open the code workspace',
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

/// A basic white card with large rounded corners holding a title and content, to unify the screen's cards.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: color ?? context.card,
        borderRadius: BorderRadius.circular(28),
      ),
      child: child,
    );
  }
}

/// A card title in bold Cairo, as in Figma.
class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text, {this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.cairo(
        color: color ?? context.text,
        fontSize: 22,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

/// The full "Problem statement" card: the task, the input and output formats,
/// the example with its output and why, and the constraints, all from the problem's data.
class _ProblemTextCard extends StatelessWidget {
  const _ProblemTextCard({required this.statement});

  final ProblemStatement statement;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            context.t(
              'نص المسألة ${statement.codeLabel} — ${statement.title}',
              'Problem ${statement.codeLabel} — ${statement.title}',
            ),
          ),
          const SizedBox(height: 14),
          // Badges for the problem's own data: its topic, rating, and limits.
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              for (final tag in statement.tags)
                _ConstraintChip(label: tag, color: AppColors.lavender),
              _ConstraintChip(label: '${statement.rating}', color: context.bg),
              _ConstraintChip(
                label: '${statement.timeLimit} · ${statement.memoryLimit}',
                color: context.bg,
              ),
            ],
          ),
          const SizedBox(height: 20),
          _Section(
            title: context.t('المطلوب', 'Task'),
            body: statement.description,
          ),
          if (statement.inputSpec.isNotEmpty)
            _Section(
              title: context.t('صيغة الإدخال', 'Input format'),
              body: statement.inputSpec,
            ),
          if (statement.outputSpec.isNotEmpty)
            _Section(
              title: context.t('صيغة الإخراج', 'Output format'),
              body: statement.outputSpec,
            ),
          if (statement.sampleInput.isNotEmpty) ...[
            Text(
              context.t('مثال', 'Example'),
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _SampleBox(
                    label: 'Input',
                    content: statement.sampleInput,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SampleBox(
                    label: 'Output',
                    content: statement.sampleOutput,
                    highlight: true,
                  ),
                ),
              ],
            ),
            if (statement.sampleExplanation.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lime.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  '${context.t('ليه الناتج كده؟', 'Why this output?')} '
                  '${statement.sampleExplanation}',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 14.5,
                    height: 1.7,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
          ],
          if (statement.constraints.isNotEmpty)
            _Section(
              title: context.t('القيود', 'Constraints'),
              body: statement.constraints,
              last: true,
            ),
        ],
      ),
    );
  }
}

/// One section of the problem statement: a bold title with its text below it.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body, this.last = false});

  final String title;
  final String body;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.text,
              fontSize: 15.5,
              height: 1.75,
            ),
          ),
        ],
      ),
    );
  }
}

/// An example box (input or output) in a monospace font with Latin direction.
class _SampleBox extends StatelessWidget {
  const _SampleBox({
    required this.label,
    required this.content,
    this.highlight = false,
  });

  final String label;
  final String content;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? AppColors.ink : context.bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: GoogleFonts.ibmPlexSansArabic(
                color: highlight ? AppColors.lime : context.subText,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              content,
              style: TextStyle(
                color: highlight ? Colors.white : context.text,
                fontFamily: 'monospace',
                fontSize: 14.5,
                height: 1.65,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A single constraint badge as a pill with Latin text.
class _ConstraintChip extends StatelessWidget {
  const _ConstraintChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          label,
          style: GoogleFonts.ibmPlexSansArabic(
            color: AppColors.onLime,
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// The "Visual explanation" card: a title and step badge, the four numbered
/// step circles, the graphic scene simulating the problem, and the current frame's explanation.
class _VisualCard extends StatelessWidget {
  const _VisualCard({
    required this.statement,
    required this.step,
    required this.frame,
    required this.onSelectStep,
  });

  final ProblemStatement statement;
  final int step;

  /// The current frame number inside the step; its state is what the scene draws.
  final int frame;
  final ValueChanged<int> onSelectStep;

  @override
  Widget build(BuildContext context) {
    final currentStep = statement.steps[step];
    final current =
        currentStep.frames[frame.clamp(0, currentStep.frames.length - 1)];
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: _CardTitle(
                  context.t('الشرح البصري', 'Visual Explanation'),
                ),
              ),
              const Spacer(),
              // A lime badge with the current step number, as in Figma.
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.lime,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  context.t(
                    'خطوة ${step + 1} من ${statement.steps.length}',
                    'Step ${step + 1} of ${statement.steps.length}',
                  ),
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: AppColors.onLime,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          // The four step circles: the first on the right as in Figma,
          // and the active one lime with a bold black number and its title bold below it.
          Row(
            children: [
              for (var i = 0; i < statement.steps.length; i++)
                Expanded(
                  child: _StepDot(
                    number: i + 1,
                    title: statement.steps[i].title,
                    active: i == step,
                    onTap: () => onSelectStep(i),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          // The graphic scene from the current frame's data in the database:
          // it simulates the problem itself and its state changes with each frame.
          if (current.scene != null)
            VisualSceneView(scene: current.scene!)
          else
            Text(
              context.t(
                'مشهد هذه المسألة غير متاح بعد.',
                'This problem scene is not available yet.',
              ),
              textAlign: TextAlign.center,
              style: GoogleFonts.ibmPlexSansArabic(
                color: context.subText,
                fontSize: 15,
              ),
            ),
          const SizedBox(height: 22),
          // The current frame's title and explanation swap with a slide and fade alongside
          // the scene's own movement, not an abrupt switch.
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.18),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Column(
              key: ValueKey('${current.heading}|${current.body}'),
              children: [
                Text(
                  current.heading,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    color: context.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  current.body,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.subText,
                    fontSize: 15.5,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          // Explanation controls: previous, autoplay, next — like a short video.
          BlocBuilder<ProblemStatementCubit, ProblemStatementState>(
            builder: (context, state) {
              final cubit = context.read<ProblemStatementCubit>();
              return Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: state.isFirst ? null : cubit.previous,
                    icon: const Icon(Icons.skip_previous_rounded),
                    label: Text(context.t('السابق', 'Previous')),
                  ),
                  FilledButton.icon(
                    onPressed: cubit.togglePlay,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.lime,
                      foregroundColor: AppColors.onLime,
                    ),
                    icon: Icon(
                      state.playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      state.playing
                          ? context.t('إيقاف', 'Pause')
                          : context.t('شغّل الشرح', 'Play explanation'),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: state.isLast ? null : cubit.next,
                    icon: const Icon(Icons.skip_next_rounded),
                    label: Text(context.t('التالي', 'Next')),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// A numbered step circle with its title below it; tapping it selects the step.
class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.number,
    required this.title,
    required this.active,
    required this.onTap,
  });

  final int number;
  final String title;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? AppColors.lime : context.bg,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: GoogleFonts.cairo(
                color: AppColors.onLime,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.ibmPlexSansArabic(
              color: active ? context.text : context.subText,
              fontSize: 14.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// The lime "Common mistakes" card: a bulleted list of the three mistakes.
class _MistakesCard extends StatelessWidget {
  const _MistakesCard({required this.mistakes});

  final List<CommonMistake> mistakes;

  @override
  Widget build(BuildContext context) {
    return _Card(
      color: AppColors.lime,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            context.t('أخطاء شائعة', 'Common Mistakes'),
            color: AppColors.onLime,
          ),
          const SizedBox(height: 20),
          for (final mistake in mistakes) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '•  ',
                  style: TextStyle(
                    color: AppColors.onLime,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Expanded(
                  child: Text(
                    mistake.text,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: AppColors.onLime,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// The black starter-template card: the problem's own solution skeleton reading its input.
class _ReferenceCodeCard extends StatelessWidget {
  const _ReferenceCodeCard({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return _Card(
      color: AppColors.ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            context.t(
                'قالب البداية الخاص بالمسألة', 'Problem starter template'),
            color: Colors.white,
          ),
          const SizedBox(height: 20),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(
              code,
              style: const TextStyle(
                color: Color(0xFFF2F2EC),
                fontFamily: 'monospace',
                fontFamilyFallback: [
                  'IBMPlexSansArabic_regular',
                  'IBMPlexSansArabic',
                ],
                fontSize: 15.5,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
