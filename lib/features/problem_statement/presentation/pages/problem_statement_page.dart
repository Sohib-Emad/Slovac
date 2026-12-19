// شاشة شرح المسألة كما في فريم Figma الحقيقي.
//
// التخطيط: هيكل التطبيق المشترك (شريط جانبي أسود شمالًا)، ثم عنوان
// «شرح المسألة» ووصفه. الصف الأول: كارت «نص المسألة» على اليمين
// فيه النص وشارات القيود ومثال Input/Output، وكارت «الشرح البصري»
// الأوسع فيه خطوات مرقمة 1-4 وشارة الخطوة الحالية ومشهد جرافيك
// يحاكي المسألة نفسها (مصفوفة أو عقد وحواف أو شبكة خلايا...) يتغير
// حالته مع كل إطار، وشرح الإطار الحالي أسفله.
// الصف الثاني: كارت «أخطاء شائعة» الليموني وكارت «الكود المرجعي»
// الأسود. اختيار الخطوات من ProblemStatementCubit كما هو.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:go_router/go_router.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/app_shell.dart';
import 'package:slovac/core/widgets/journey_strip.dart';

import '../../domain/entities/problem_statement.dart';
import '../cubit/problem_statement_cubit.dart';
import '../widgets/visual_scene_view.dart';
import '../../data/repositories/supabase_problem_statement_repository.dart';
import '../../domain/repositories/problem_statement_repository.dart';

/// شاشة نص المسألة وشرحها البصري في أربع خطوات.
class ProblemStatementPage extends StatelessWidget {
  const ProblemStatementPage({
    super.key,
    this.repository,
    this.problemCode = '1730C',
  });

  /// كود المسألة التي اختارها الطالب من قائمة المسائل.
  final String problemCode;

  /// مصدر البيانات؛ null يعني مستودع Supabase الحقيقي،
  /// والتيستات تمرّر مستودعها التجريبي هنا.
  final ProblemStatementRepository? repository;

  @override
  Widget build(BuildContext context) {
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

/// جسم الشاشة بعد إنشاء الـ Cubit.
class _StatementView extends StatelessWidget {
  const _StatementView({required this.problemCode});

  /// كود المسألة الحالية لزر الانتقال للمحرر.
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
                        // على الشاشات الواسعة صفّان كما في Figma، وعلى
                        // الضيقة الكروت تحت بعضها حتى لا تنضغط.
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
                    // بعد فهم الشرح ينتقل الطالب لنفس المسألة في المحرر.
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

/// كارت أبيض أساسي بحواف كبيرة يضم عنوانًا ومحتوى، لتوحيد كروت الشاشة.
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

/// عنوان كارت بخط Cairo عريض كما في Figma.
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

/// كارت «نص المسألة» الكامل: المطلوب وصيغتا الإدخال والإخراج
/// والمثال بناتجه وشرح سبب الناتج والقيود، كلها من بيانات المسألة.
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
          // شارات بيانات المسألة نفسها: موضوعها وتقييمها وحدودها.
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

/// قسم واحد في نص المسألة: عنوان عريض ونصه أسفله.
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

/// صندوق مثال (مدخلات أو ناتج) بخط ثابت العرض واتجاه لاتيني.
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

/// شارة قيد واحدة على شكل كبسولة بنص لاتيني.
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

/// كارت «الشرح البصري»: عنوان وشارة خطوة، ودوائر الخطوات الأربع
/// المرقمة، ومشهد الجرافيك الذي يحاكي المسألة، وشرح الإطار الحالي.
class _VisualCard extends StatelessWidget {
  const _VisualCard({
    required this.statement,
    required this.step,
    required this.frame,
    required this.onSelectStep,
  });

  final ProblemStatement statement;
  final int step;

  /// رقم الإطار الحالي داخل الخطوة، وحالته هي ما يرسمه المشهد.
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
              // شارة ليموني بعدد الخطوة الحالية كما في Figma.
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
          // دوائر الخطوات الأربع: الأولى على اليمين كما في Figma،
          // والنشطة ليمونية برقم أسود عريض وتحتها عنوانها عريضًا.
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
          // مشهد الجرافيك من بيانات الإطار الحالي في قاعدة البيانات:
          // يحاكي المسألة نفسها وتتغير حالته مع كل إطار.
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
          // عنوان الإطار الحالي وشرحه يتبدلان بانزلاق وتلاشٍ مع
          // حركة المشهد نفسه، لا بتبديل فجائي.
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
          // تحكم الشرح: سابق، تشغيل تلقائي، تالي — كأنه فيديو قصير.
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

/// دائرة خطوة مرقمة وتحتها عنوانها؛ الضغط عليها يختار الخطوة.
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

/// كارت «أخطاء شائعة» الليموني: قائمة نقطية بالأخطاء الثلاثة.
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

/// كارت قالب البداية الأسود: هيكل الحل الخاص بالمسألة بقراءة مدخلاتها.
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
