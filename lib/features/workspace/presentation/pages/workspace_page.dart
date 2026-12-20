// شاشة مساحة الكود كما في فريم Figma الحقيقي، دون شريط جانبي.
//
// التخطيط: شريط علوي أسود فيه Slovac وعنوان المسألة وأزرار اللغات
// (C++17 أبيض نشط وPython) وRun أبيض وSubmit ليموني. أسفله ثلاثة
// أعمدة: «التلميحات» على اليمين (2 من 4، تلميحان مفتوحان واثنان
// مقفولان، وكارت أسود «حالة الجاج Accepted» وشريط Expected/Output)،
// والمحرر الأسود solution.cpp في النص، وعمود «المسألة» على الشمال
// فيه نصها ومثالها وقيودها ومشهدها الجرافيكي المصغر المتحرك.
// بيانات المسألة تأتي من قاعدة البيانات، والمنطق في WorkspaceCubit:
// تبديل اللغة وكشف التلميحات والتشغيل والإرسال.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:go_router/go_router.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/journey_strip.dart';

import '../../../learning/data/repositories/supabase_learning_repository.dart';
import '../../../learning/domain/entities/learning_lesson.dart';
import '../../../problem_statement/data/repositories/supabase_problem_statement_repository.dart';
import '../../../problem_statement/domain/entities/problem_statement.dart';
import '../../../problem_statement/domain/repositories/problem_statement_repository.dart';
import '../../../problem_statement/presentation/widgets/visual_scene_view.dart';
import '../../data/repositories/supabase_workspace_repository.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../cubit/workspace_cubit.dart';

/// شاشة مساحة الكود: محرر وتلميحات ونص المسألة ومشهدها المصغر،
/// وكلها من بيانات المسألة الحالية في قاعدة البيانات.
class WorkspacePage extends StatelessWidget {
  const WorkspacePage({
    super.key,
    this.problemCode = '1730C',
    this.statementRepository,
    this.workspaceRepository,
  });

  /// كود المسألة الحالية في المحرر.
  final String problemCode;

  /// مصدر بيانات المسألة؛ null يعني مستودع Supabase الحقيقي،
  /// والتيستات تمرّر مستودعها التجريبي هنا.
  final ProblemStatementRepository? statementRepository;

  /// مصدر الحكم؛ null يعني الحكم الحقيقي، والتيستات تمرّر وهميًا.
  final WorkspaceRepository? workspaceRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkspaceCubit(
        workspaceRepository ?? SupabaseWorkspaceRepository(),
        problemCode,
      ),
      child: _WorkspaceView(
        problemCode: problemCode,
        statementRepository: statementRepository,
      ),
    );
  }
}

/// جسم الشاشة بعد إنشاء الـ Cubit؛ يحتفظ بمتحكم نص المحرر ويزامنه
/// مع كود الحالة عند استبداله من الخارج (تبديل لغة أو تلميح رابع).
class _WorkspaceView extends StatefulWidget {
  const _WorkspaceView({
    required this.problemCode,
    this.statementRepository,
  });

  /// كود المسألة الحالية.
  final String problemCode;

  /// مصدر بيانات المسألة أو null للمستودع الحقيقي.
  final ProblemStatementRepository? statementRepository;

  @override
  State<_WorkspaceView> createState() => _WorkspaceViewState();
}

class _WorkspaceViewState extends State<_WorkspaceView> {
  late final TextEditingController _codeController;
  late final TextEditingController _inputController;

  /// بيانات المسألة المحملة من قاعدة البيانات، أو null أثناء التحميل.
  ProblemStatement? _statement;

  /// خطأ تحميل بيانات المسألة إن حدث، لعرضه مع إعادة محاولة.
  String? _statementError;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<WorkspaceCubit>();
    _codeController = TextEditingController(text: cubit.state.code);
    _inputController = TextEditingController(text: cubit.state.customInput);
    _loadPreferredLanguage();
    _loadStatement();
  }

  /// فتح المحرر بلغة البرمجة التي اختارها الطالب في مسار التعلم
  /// وحفظها في بروفايله، قبل أن يبدّلها يدويًا إن أراد.
  Future<void> _loadPreferredLanguage() async {
    try {
      final language =
          await const SupabaseLearningRepository().getPreferredLanguage();
      if (!mounted) return;
      context.read<WorkspaceCubit>().setLanguage(switch (language) {
            ProgrammingLanguage.cpp => CodeLanguage.cpp17,
            ProgrammingLanguage.java => CodeLanguage.java,
            ProgrammingLanguage.python => CodeLanguage.python,
          });
    } catch (_) {
      // فشل قراءة اللغة يبقي الافتراضي C++ ولا يوقف المساحة.
    }
  }

  /// تحميل نص المسألة ومشهدها وتلميحاتها وقالبها من قاعدة البيانات،
  /// وتمريرها للـ Cubit حتى يفتح المحرر بقالبها الخاص لا قالب عام.
  Future<void> _loadStatement() async {
    final repository = widget.statementRepository ??
        const SupabaseProblemStatementRepository();
    try {
      final statement = await repository.getStatement(widget.problemCode);
      if (!mounted) return;
      final cubit = context.read<WorkspaceCubit>();
      cubit.loadProblem(
        hintTexts: statement.hints,
        starterCpp: statement.starterCpp,
        starterPython: statement.starterPython,
        solutionCpp: statement.solutionCpp,
        solutionPython: statement.solutionPython,
        sampleInput: statement.sampleInput,
        expectedOutput: statement.sampleOutput,
      );
      _inputController.text = cubit.state.customInput;
      setState(() {
        _statement = statement;
        _statementError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _statementError =
            'تعذر تحميل بيانات المسألة. تحقق من الاتصال وحاول تاني.';
      });
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WorkspaceCubit, WorkspaceState>(
      // مزامنة المحرر فقط عندما يُستبدل الكود من الخارج، حتى لا
      // يقفز مؤشر الكتابة أثناء كتابة المستخدم نفسه.
      listenWhen: (previous, current) =>
          previous.codeRevision != current.codeRevision,
      listener: (context, state) {
        _codeController.text = state.code;
      },
      builder: (context, state) {
        final cubit = context.read<WorkspaceCubit>();
        final busy = state.action != WorkspaceAction.idle;
        return Scaffold(
          backgroundColor: context.bg,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopBar(
                    problemCode: widget.problemCode,
                    language: state.language,
                    busy: busy,
                    onLanguage: cubit.setLanguage,
                    onRun: cubit.runSamples,
                    onSubmit: cubit.submit,
                  ),
                  const SizedBox(height: 14),
                  const JourneyStrip(activeStep: 2),
                  const SizedBox(height: 12),
                  _EditorGuide(problemCode: widget.problemCode),
                  const SizedBox(height: 14),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final hints = _HintsColumn(
                          state: state,
                          cubit: cubit,
                          inputController: _inputController,
                        );
                        final editor = _Editor(
                          state: state,
                          controller: _codeController,
                          onChanged: cubit.setCode,
                        );
                        final problem = _ProblemColumn(
                          problemCode: widget.problemCode,
                          statement: _statement,
                          error: _statementError,
                          onRetry: _loadStatement,
                        );
                        // على الشاشات الضيقة الأعمدة تحت بعضها قابلة
                        // للتمرير، وعلى الواسعة ثلاثة أعمدة كما في Figma:
                        // التلميحات يمينًا والمحرر نصًّا والمسألة شمالًا
                        // (أول عنصر في RTL هو الأيمن).
                        if (constraints.maxWidth < 980) {
                          return SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(height: 520, child: editor),
                                const SizedBox(height: 18),
                                hints,
                                const SizedBox(height: 18),
                                problem,
                              ],
                            ),
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 30, child: hints),
                            const SizedBox(width: 18),
                            Expanded(flex: 42, child: editor),
                            const SizedBox(width: 18),
                            Expanded(flex: 28, child: problem),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// الشريط العلوي الأسود: Slovac وعنوان المسألة يمينًا، وأزرار
/// اللغات وRun وSubmit شمالًا كما في Figma.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.problemCode,
    required this.language,
    required this.busy,
    required this.onLanguage,
    required this.onRun,
    required this.onSubmit,
  });

  final String problemCode;
  final CodeLanguage language;
  final bool busy;
  final ValueChanged<CodeLanguage> onLanguage;
  final VoidCallback onRun;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    // على الشاشات الضيقة يختفي الاسم والعنوان وتبقى الأزرار.
    final narrow = MediaQuery.sizeOf(context).width < 760;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: narrow ? 12 : 26, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          // علامة دائرية ليمونية واسم Slovac وعنوان المسألة يمينًا.
          if (!narrow)
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AppColors.lime,
                shape: BoxShape.circle,
              ),
            ),
          if (!narrow) ...[
            const SizedBox(width: 16),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                'Slovac',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(width: 28),
            Flexible(
              child: Text(
                context.t(
                  'مساحة الكود — $problemCode',
                  'Code Workspace — $problemCode',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const Spacer(),
          if (!narrow) ...[
            const LanguageToggle(dark: true),
            const SizedBox(width: 12),
          ],
          // أزرار اللغات: النشطة بيضاء بنص أسود، وغيرها داكنة.
          _PillButton(
            label: 'C++17',
            active: language == CodeLanguage.cpp17,
            onTap: () => onLanguage(CodeLanguage.cpp17),
          ),
          const SizedBox(width: 10),
          _PillButton(
            label: 'Java',
            active: language == CodeLanguage.java,
            onTap: () => onLanguage(CodeLanguage.java),
          ),
          const SizedBox(width: 10),
          _PillButton(
            label: 'Python',
            active: language == CodeLanguage.python,
            onTap: () => onLanguage(CodeLanguage.python),
          ),
          const SizedBox(width: 18),
          _PillButton(label: 'Run', active: true, onTap: busy ? null : onRun),
          const SizedBox(width: 10),
          // Submit ليموني كما في Figma، في أقصى الشمال.
          SizedBox(
            height: 46,
            child: FilledButton(
              onPressed: busy ? null : onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.lime,
                foregroundColor: AppColors.onLime,
                shape: const StadiumBorder(),
                padding: EdgeInsets.symmetric(horizontal: narrow ? 8 : 34),
                minimumSize: const Size(0, 46),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: GoogleFonts.ibmPlexSansArabic(
                  fontSize: narrow ? 11.5 : 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Submit'),
            ),
          ),
        ],
      ),
    );
  }
}

/// زر كبسولة في الشريط العلوي: أبيض عند النشاط أو الإتاحة، وداكن لغيره.
class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // حشوة أضيق على الشاشات الضيقة حتى تتسع الأزرار الأربعة.
    final narrow = MediaQuery.sizeOf(context).width < 760;
    return SizedBox(
      height: 46,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor:
              active ? Colors.white : Colors.white.withValues(alpha: 0.14),
          foregroundColor: active ? AppColors.ink : Colors.white,
          shape: const StadiumBorder(),
          padding: EdgeInsets.symmetric(horizontal: narrow ? 6 : 30),
          minimumSize: const Size(0, 46),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: GoogleFonts.ibmPlexSansArabic(
            fontSize: narrow ? 11.5 : 15.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(label),
        ),
      ),
    );
  }
}

/// عمود التلميحات الأيمن: عنوان وشارة عدد، وأربعة تلميحات، وكارت
/// حالة الجاج الأسود، وشريط Expected/Output أسفله.
class _HintsColumn extends StatelessWidget {
  const _HintsColumn({
    required this.state,
    required this.cubit,
    required this.inputController,
  });

  final WorkspaceState state;
  final WorkspaceCubit cubit;

  /// متحكم حقل الإدخال المخصص، يملكه جسم الشاشة حتى لا يُعاد إنشاؤه.
  final TextEditingController inputController;

  /// تلميحات احتياطية قبل تحميل بيانات المسألة من قاعدة البيانات.
  static const _fallbackHints = [
    'فكّر في قرار كل عنصر: تاخده ولا تتخطاه؟',
    'عرّف dp[i] كأفضل نتيجة لأول i عنصر.',
    'قارن أخذ العنصر مع تركه عند كل موضع.',
    'الحل الكامل: املأ dp بمعادلة القرارين واطبع dp[n].',
  ];

  @override
  Widget build(BuildContext context) {
    final result = state.result;
    final hints =
        state.hintTexts.length == 4 ? state.hintTexts : _fallbackHints;
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(28),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    context.t('التلميحات', 'Hints'),
                    style: GoogleFonts.cairo(
                      color: context.text,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Directionality(
                    // اتجاه لاتيني حتى لا تنعكس الأرقام حول «من» في RTL
                    // ويظهر العدّاد «0 من 4» كما يُقرأ.
                    textDirection: TextDirection.ltr,
                    child: Text(
                      context.t('${state.hints} من 4', '${state.hints} of 4'),
                      style: GoogleFonts.ibmPlexSansArabic(
                        color: AppColors.onLime,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            // التلميحات: المفتوح رمادي فاتح برقم لافندر ونصه،
            // والمقفول أفتح برقم رمادي ونص «مقفول»، والضغط على
            // المقفول التالي يكشفه عبر الـ Cubit.
            for (var i = 0; i < hints.length; i++) ...[
              _HintCard(
                number: i + 1,
                // المقفول لا يكشف نصه؛ يظهر فقط أنه مقفول وقابل للكشف.
                text: i < state.hints
                    ? hints[i]
                    : (i == 3
                        ? context.t(
                            'الحل الكامل مقفول — دوس للكشف وتنزيله في المحرر',
                            'Full solution locked — tap to reveal',
                          )
                        : context.t(
                            'التلميح مقفول — دوس للكشف',
                            'Hint locked — tap to reveal',
                          )),
                open: i < state.hints,
                onTap: i == state.hints ? cubit.revealHint : null,
              ),
              const SizedBox(height: 14),
            ],
            // إدخال مخصص: الطالب يجرب حله على بيانات من عنده.
            Text(
              context.t('إدخال مخصص للتجربة', 'Custom test input'),
              style: GoogleFonts.ibmPlexSansArabic(
                color: context.text,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: inputController,
              onChanged: cubit.setInput,
              maxLines: 3,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                hintText: context.t(
                  'اكتب الإدخال هنا وبعدين دوس تشغيل مخصص',
                  'Type input here, then run custom test',
                ),
                filled: true,
                fillColor: context.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed:
                  state.action == WorkspaceAction.idle ? cubit.runCustom : null,
              icon: const Icon(Icons.play_circle_outline_rounded),
              label: Text(context.t('تشغيل مخصص', 'Run custom')),
            ),
            const SizedBox(height: 16),
            // كارت حالة الجاج الأسود: Accepted ليموني ووقت وذاكرة واختبارات.
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.t(
                      'حالة الحكم الحقيقي',
                      'Judge Status (real execution)',
                    ),
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      result == null
                          ? 'Ready'
                          : switch (result.verdict) {
                              'AC' => 'Accepted',
                              'WA' => 'Wrong Answer',
                              'CE' => 'Compilation Error',
                              'TLE' => 'Time Limit Exceeded',
                              'RE' => 'Runtime Error',
                              _ =>
                                result.accepted ? 'Finished' : 'Not accepted',
                            },
                      style: GoogleFonts.cairo(
                        color: AppColors.lime,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      'Time    ${result?.time ?? '—'}\n'
                      'Memory  ${result?.memory ?? '—'}\n'
                      'Tests   ${result?.passedTests == null ? '—' : '${result!.passedTests} / ${result.totalTests}'}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontFamily: 'monospace',
                        fontSize: 14,
                        height: 1.7,
                      ),
                    ),
                  ),
                  if (result != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      result.output,
                      style: GoogleFonts.ibmPlexSansArabic(
                        color: Colors.white70,
                        fontSize: 13.5,
                        height: 1.6,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            // شريط مقارنة المتوقع بالناتج كما في Figma.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: BoxDecoration(
                color: context.bg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  'Expected ${state.expectedOutput.isEmpty ? '—' : state.expectedOutput.replaceAll('\n', ' ')}   ·   Output ${result?.output ?? '—'}   ·   '
                  '${result != null && result.accepted ? 'PASS' : '—'}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// كارت تلميح واحد: رقم داخل دائرة ونص التلميح بجانبه.
class _HintCard extends StatelessWidget {
  const _HintCard({
    required this.number,
    required this.text,
    required this.open,
    required this.onTap,
  });

  final int number;
  final String text;
  final bool open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.bg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: open
                      ? AppColors.lavender
                      : context.subText.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: GoogleFonts.cairo(
                    color: AppColors.onLime,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  text,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: open ? context.text : context.subText,
                    fontSize: 15,
                    fontWeight: open ? FontWeight.w600 : FontWeight.w500,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// المحرر الأسود: اسم الملف وشارة اللغة الليموني فوق، وأرقام أسطر
/// وحقل كود قابل للتحرير بخط ثابت العرض.
class _Editor extends StatelessWidget {
  const _Editor({
    required this.state,
    required this.controller,
    required this.onChanged,
  });

  final WorkspaceState state;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final lines = state.code.split('\n').length;
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // شارة اللغة الليموني على اليمين كما في Figma.
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 26, vertical: 9),
                decoration: BoxDecoration(
                  color: AppColors.lime,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    state.language.label,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: AppColors.onLime,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  state.language.fileName,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontFamily: 'monospace',
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Expanded(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // أرقام الأسطر رمادية بجانب الكود.
                  Text(
                    [for (var i = 1; i <= lines; i++) '$i'].join('\n'),
                    style: const TextStyle(
                      color: Color(0xFF6E7069),
                      fontFamily: 'monospace',
                      fontSize: 14.5,
                      height: 1.65,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: onChanged,
                      maxLines: null,
                      expands: true,
                      keyboardType: TextInputType.multiline,
                      style: const TextStyle(
                        color: Color(0xFFF2F2EC),
                        fontFamily: 'monospace',
                        // خط احتياطي عربي لتعليقات الكود العربية حتى
                        // لا تظهر مربعات.
                        fontFamilyFallback: [
                          'IBMPlexSansArabic_regular',
                          'IBMPlexSansArabic',
                        ],
                        fontSize: 14.5,
                        height: 1.65,
                      ),
                      // بلا تعبئة ولا حدود: المحرر نفسه هو الخلفية السوداء.
                      decoration: const InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// عمود المسألة في مساحة الكود: نصها الكافي والمثال والقيود،
/// والمشهد الجرافيكي الحقيقي مصغرًا ومتحركًا بين إطاراته داخل
/// المساحة نفسها، مع زر فتح الشرح الكامل. كل المحتوى من بيانات
/// المسألة في قاعدة البيانات، لا نصوص عامة ولا وصف للمشهد.
class _ProblemColumn extends StatefulWidget {
  const _ProblemColumn({
    required this.problemCode,
    required this.statement,
    required this.error,
    required this.onRetry,
  });

  /// كود المسألة الحالية.
  final String problemCode;

  /// بيانات المسألة المحملة، أو null أثناء التحميل.
  final ProblemStatement? statement;

  /// خطأ التحميل إن حدث.
  final String? error;

  /// إعادة محاولة تحميل بيانات المسألة.
  final VoidCallback onRetry;

  @override
  State<_ProblemColumn> createState() => _ProblemColumnState();
}

class _ProblemColumnState extends State<_ProblemColumn> {
  /// رقم الإطار الحالي في المشهد المصغر، عبر كل خطوات الشرح.
  int _frameIndex = 0;

  /// هل المشهد المصغر يعمل تلقائيًا الآن؟
  bool _playing = false;

  /// مؤقت تشغيل إطارات المشهد المصغر.
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// كل إطارات الشرح مسطحة بترتيبها، للتنقل داخل المشهد المصغر.
  List<ExplanationFrame> get _frames => [
        for (final step in widget.statement?.steps ?? const <ExplanationStep>[])
          ...step.frames,
      ];

  /// تشغيل أو إيقاف تقدم المشهد المصغر إطارًا كل ثانية ونصف.
  void _togglePlay() {
    if (_playing) {
      _timer?.cancel();
      setState(() => _playing = false);
      return;
    }
    setState(() => _playing = true);
    _timer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      if (!mounted) return;
      final frames = _frames;
      if (frames.isEmpty) return;
      setState(() {
        _frameIndex = (_frameIndex + 1) % frames.length;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final statement = widget.statement;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(28),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              statement == null
                  ? context.t(
                      'المسألة ${widget.problemCode}',
                      'Problem ${widget.problemCode}',
                    )
                  : context.t(
                      'المسألة ${statement.codeLabel} — ${statement.title}',
                      'Problem ${statement.codeLabel} — ${statement.title}',
                    ),
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 21,
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
            if (statement == null && widget.error == null) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              Text(
                context.t(
                  'بنحمّل نص المسألة ومشهدها…',
                  'Loading the problem and its scene…',
                ),
                textAlign: TextAlign.center,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: context.subText,
                  fontSize: 14,
                ),
              ),
            ] else if (statement == null) ...[
              Text(
                widget.error!,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: context.text,
                  fontSize: 15,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: widget.onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(context.t('حاول تاني', 'Retry')),
              ),
            ] else ...[
              // نص المسألة نفسه: المطلوب كاملًا من قاعدة البيانات.
              Text(
                statement.description,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: context.text,
                  fontSize: 15,
                  height: 1.75,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  for (final tag in statement.tags)
                    _MiniChip(label: tag, color: AppColors.lavender),
                  _MiniChip(label: '${statement.rating}', color: context.bg),
                ],
              ),
              if (statement.inputSpec.isNotEmpty) ...[
                const SizedBox(height: 16),
                _MiniSection(
                  title: context.t('صيغة الإدخال', 'Input format'),
                  body: statement.inputSpec,
                ),
              ],
              if (statement.outputSpec.isNotEmpty)
                _MiniSection(
                  title: context.t('صيغة الإخراج', 'Output format'),
                  body: statement.outputSpec,
                ),
              if (statement.sampleInput.isNotEmpty) ...[
                Text(
                  context.t('مثال', 'Example'),
                  style: GoogleFonts.cairo(
                    color: context.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _MiniSample(
                        label: 'Input',
                        content: statement.sampleInput,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MiniSample(
                        label: 'Output',
                        content: statement.sampleOutput,
                        highlight: true,
                      ),
                    ),
                  ],
                ),
                if (statement.sampleExplanation.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    '${context.t('ليه الناتج كده؟', 'Why this output?')} '
                    '${statement.sampleExplanation}',
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: context.subText,
                      fontSize: 13.5,
                      height: 1.65,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
              if (statement.constraints.isNotEmpty)
                _MiniSection(
                  title: context.t('القيود', 'Constraints'),
                  body: statement.constraints,
                ),
              // المشهد الجرافيكي الحقيقي مصغرًا داخل المساحة،
              // يتنقل الطالب بين إطاراته أو يشغّله وهو بيكتب.
              Row(
                children: [
                  Flexible(
                    child: Text(
                      context.t('الشرح البصري', 'Visual Explanation'),
                      style: GoogleFonts.cairo(
                        color: context.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (_frames.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lime,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          context.t(
                            '${_frameIndex + 1} من ${_frames.length}',
                            '${_frameIndex + 1} of ${_frames.length}',
                          ),
                          style: GoogleFonts.ibmPlexSansArabic(
                            color: AppColors.onLime,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_frames.isNotEmpty &&
                  _frames[_frameIndex.clamp(0, _frames.length - 1)].scene !=
                      null) ...[
                VisualSceneView(
                  scene:
                      _frames[_frameIndex.clamp(0, _frames.length - 1)].scene!,
                  compact: true,
                ),
                const SizedBox(height: 10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                  child: Text(
                    _frames[_frameIndex.clamp(0, _frames.length - 1)].body,
                    key: ValueKey(_frameIndex),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: context.subText,
                      fontSize: 13.5,
                      height: 1.65,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      onPressed: _frameIndex == 0
                          ? null
                          : () => setState(() => _frameIndex--),
                      icon: const Icon(Icons.skip_previous_rounded),
                      tooltip: context.t('الإطار السابق', 'Previous frame'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _togglePlay,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.lime,
                        foregroundColor: AppColors.onLime,
                      ),
                      icon: Icon(
                        _playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        _playing
                            ? context.t('إيقاف', 'Pause')
                            : context.t('شغّل المشهد', 'Play scene'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      onPressed: _frameIndex >= _frames.length - 1
                          ? null
                          : () => setState(() => _frameIndex++),
                      icon: const Icon(Icons.skip_next_rounded),
                      tooltip: context.t('الإطار التالي', 'Next frame'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => context.go(
                  '${AppRoutes.problemStatement}?code=${widget.problemCode}',
                ),
                icon: const Icon(Icons.visibility_rounded),
                label: Text(
                  context.t('افتح الشرح الكامل', 'Open full explanation'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// شارة صغيرة في عمود المسألة: موضوعها أو تقييمها.
class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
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
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// قسم صغير في عمود المسألة: عنوان ونصه.
class _MiniSection extends StatelessWidget {
  const _MiniSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.text,
              fontSize: 14,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }
}

/// صندوق مثال صغير في عمود المسألة.
class _MiniSample extends StatelessWidget {
  const _MiniSample({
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight ? AppColors.ink : context.bg,
        borderRadius: BorderRadius.circular(16),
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
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            SelectableText(
              content,
              style: TextStyle(
                color: highlight ? Colors.white : context.text,
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// دليل سريع مشروح لكل حاجة في مساحة الكود: الأزرار والتلميحات
/// والتيستات والحكم، حتى لا يتوه الطالب أول مرة.
class _EditorGuide extends StatelessWidget {
  const _EditorGuide({required this.problemCode});

  /// كود المسألة الحالية لزر الرجوع لشرحها.
  final String problemCode;

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, String)>[
      (
        Icons.play_arrow_rounded,
        context.t('Run: جرّب على الأمثلة', 'Run: test on samples'),
        context.t('من غير ما يتسجل تسليم', 'No submission recorded'),
      ),
      (
        Icons.send_rounded,
        context.t('Submit: سلّم للحكم', 'Submit for judging'),
        context.t('بيتسجل في حسابك وتحليلك', 'Saved to your account'),
      ),
      (
        Icons.lightbulb_outline_rounded,
        context.t('التلميحات بالتدريج', 'Gradual hints'),
        context.t('افتح واحد واحد عند الحاجة', 'Reveal only when stuck'),
      ),
      (
        Icons.gavel_rounded,
        context.t('الحكم تنفيذ حقيقي', 'Real code execution'),
        context.t(
          'كودك بيتنفذ فعليًا والحكم بيتسجل في حسابك',
          'Your code really runs and is judged',
        ),
      ),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.lavender.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Wrap(
        spacing: 18,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final item in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.$1, size: 20, color: AppColors.ink),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.$2,
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      item.$3,
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 12,
                        color: context.subText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          TextButton.icon(
            onPressed: () => context.go(
              '${AppRoutes.problemStatement}?code=$problemCode',
            ),
            icon: const Icon(Icons.visibility_rounded),
            label: Text(context.t('ارجع للشرح البصري', 'Back to explanation')),
          ),
        ],
      ),
    );
  }
}
