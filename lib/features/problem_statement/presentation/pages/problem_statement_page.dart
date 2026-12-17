// شاشة شرح المسألة كما في فريم Figma الحقيقي.
//
// التخطيط: هيكل التطبيق المشترك (شريط جانبي أسود شمالًا)، ثم عنوان
// «شرح المسألة» ووصفه. الصف الأول: كارت «نص المسألة» على اليمين
// فيه النص وشارات القيود ومثال Input/Output، وكارت «الشرح البصري»
// الأوسع فيه خطوات مرقمة 1-4 (الثالثة نشطة ليمونيًا ابتداءً كما في
// Figma) وشارة «خطوة 3 من 4» وأعمدة بيانية وشرح الخطوة الحالية.
// الصف الثاني: كارت «أخطاء شائعة» الليموني وكارت «الكود المرجعي»
// الأسود. اختيار الخطوات من ProblemStatementCubit كما هو.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/app_shell.dart';

import '../../domain/entities/problem_statement.dart';
import '../cubit/problem_statement_cubit.dart';

/// شاشة نص المسألة وشرحها البصري في أربع خطوات.
class ProblemStatementPage extends StatelessWidget {
  const ProblemStatementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProblemStatementCubit(),
      child: const _StatementView(),
    );
  }
}

/// جسم الشاشة بعد إنشاء الـ Cubit.
class _StatementView extends StatelessWidget {
  const _StatementView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProblemStatementCubit, ProblemStatementState>(
      builder: (context, state) {
        final statement = state.statement;
        return AppShell(
          activeRoute: AppRoutes.problemStatement,
          title: 'شرح المسألة',
          subtitle: 'الشرح البصري في أربع خطوات قبل ما تكتب أي كود — 1730C',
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
              : LayoutBuilder(
                  builder: (context, constraints) {
                    // على الشاشات الواسعة صفّان كما في Figma، وعلى
                    // الضيقة الكروت تحت بعضها حتى لا تنضغط.
                    final wide = constraints.maxWidth >= 900;
                    final textCard = _ProblemTextCard(statement: statement);
                    final visualCard = _VisualCard(
                      statement: statement,
                      step: state.step,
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

/// كارت «نص المسألة»: النص، وشارتا القيود (لافندر ورمادية)، ومثال.
class _ProblemTextCard extends StatelessWidget {
  const _ProblemTextCard({required this.statement});

  final ProblemStatement statement;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardTitle('نص المسألة'),
          const SizedBox(height: 18),
          Text(
            statement.description,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.text,
              fontSize: 16.5,
              height: 1.75,
            ),
          ),
          const SizedBox(height: 24),
          // شارتا القيود كما في Figma: الأولى لافندر والثانية رمادية.
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _ConstraintChip(
                label: 'n ≤ 2·10⁵',
                color: AppColors.lavender,
              ),
              _ConstraintChip(label: 'a[i] ≤ 10⁹', color: context.bg),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            'مثال',
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          // مثال الإدخال والإخراج في صندوق رمادي فاتح، أرقامه LTR.
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.bg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                'Input    5\n'
                '         2 7 9 3 1\n'
                'Output   12',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontFamilyFallback: [
                    'IBMPlexSansArabic_regular',
                    'IBMPlexSansArabic',
                  ],
                  fontSize: 15,
                  height: 1.7,
                ),
              ),
            ),
          ),
        ],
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
/// المرقمة، والأعمدة البيانية، وشرح الخطوة الحالية أسفلها.
class _VisualCard extends StatelessWidget {
  const _VisualCard({
    required this.statement,
    required this.step,
    required this.onSelectStep,
  });

  final ProblemStatement statement;
  final int step;
  final ValueChanged<int> onSelectStep;

  @override
  Widget build(BuildContext context) {
    final current = statement.steps[step];
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Flexible(child: _CardTitle('الشرح البصري')),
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
                  'خطوة ${step + 1} من ${statement.steps.length}',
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
          const SizedBox(height: 36),
          const _Bars(),
          const SizedBox(height: 22),
          // شرح الخطوة الحالية من بياناتها، فيتغيّر مع اختيار الخطوة.
          Text(
            current.frames.first.body,
            textAlign: TextAlign.center,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 15.5,
              height: 1.7,
            ),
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

/// الأعمدة البيانية السبعة كما في Figma: رمادية غامقة، ورابعها
/// ليموني وخامسها لافندر، متراصة على خط أساس واحد.
class _Bars extends StatelessWidget {
  const _Bars();

  @override
  Widget build(BuildContext context) {
    // (الارتفاع، اللون) من الشمال إلى اليمين؛ null يعني الرمادي الغامق.
    const bars = <(double, Color?)>[
      (52, null),
      (88, null),
      (128, null),
      (76, AppColors.lime),
      (104, AppColors.lavender),
      (64, null),
      (96, null),
    ];
    // FittedBox يصغّر الأعمدة على الشاشات الضيقة بدل أن تفيض.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < bars.length; i++) ...[
              Container(
                width: 62,
                height: bars[i].$1,
                decoration: BoxDecoration(
                  color: bars[i].$2 ?? const Color(0xFF3A3B38),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              if (i != bars.length - 1) const SizedBox(width: 16),
            ],
          ],
        ),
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
          const _CardTitle('أخطاء شائعة', color: AppColors.onLime),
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

/// كارت «الكود المرجعي» الأسود: عنوان أبيض وكود C++ بخط ثابت العرض.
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
          const _CardTitle('الكود المرجعي', color: Colors.white),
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
