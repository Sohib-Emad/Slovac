// شاشة مساحة الكود كما في فريم Figma الحقيقي، دون شريط جانبي.
//
// التخطيط: شريط علوي أسود فيه Slovac وعنوان المسألة وأزرار اللغات
// (C++17 أبيض نشط وPython) وRun أبيض وSubmit ليموني. أسفله ثلاثة
// أعمدة: «التلميحات» على اليمين (2 من 4، تلميحان مفتوحان واثنان
// مقفولان، وكارت أسود «حالة الجاج Accepted» وشريط Expected/Output)،
// والمحرر الأسود solution.cpp في النص، و«المسألة» والأمثلة والشرح
// البصري بأعمدة صغيرة على الشمال. المنطق كله في WorkspaceCubit:
// تبديل اللغة وكشف التلميحات والتشغيل والإرسال.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:go_router/go_router.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';

import '../../data/repositories/supabase_workspace_repository.dart';
import '../cubit/workspace_cubit.dart';

/// شاشة مساحة الكود: محرر وتلميحات وحالة محكّم لمسألة 1730C.
class WorkspacePage extends StatelessWidget {
  const WorkspacePage({super.key, this.problemCode = '1730C'});

  /// كود المسألة الحالية في المحرر.
  final String problemCode;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkspaceCubit(
        const SupabaseWorkspaceRepository(),
        problemCode,
      ),
      child: _WorkspaceView(problemCode: problemCode),
    );
  }
}

/// جسم الشاشة بعد إنشاء الـ Cubit؛ يحتفظ بمتحكم نص المحرر ويزامنه
/// مع كود الحالة عند استبداله من الخارج (تبديل لغة أو تلميح رابع).
class _WorkspaceView extends StatefulWidget {
  const _WorkspaceView({required this.problemCode});

  /// كود المسألة الحالية.
  final String problemCode;

  @override
  State<_WorkspaceView> createState() => _WorkspaceViewState();
}

class _WorkspaceViewState extends State<_WorkspaceView> {
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    _codeController =
        TextEditingController(text: context.read<WorkspaceCubit>().state.code);
  }

  @override
  void dispose() {
    _codeController.dispose();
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
                  _EditorGuide(problemCode: widget.problemCode),
                  const SizedBox(height: 14),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final hints = _HintsColumn(state: state, cubit: cubit);
                        final editor = _Editor(
                          state: state,
                          controller: _codeController,
                          onChanged: cubit.setCode,
                        );
                        final problem =
                            _ProblemColumn(problemCode: widget.problemCode);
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
  const _HintsColumn({required this.state, required this.cubit});

  final WorkspaceState state;
  final WorkspaceCubit cubit;

  /// نصوص التلميحات الأربعة كما في Figma؛ الرابع هو الحل الكامل.
  static const _hints = [
    'فكّر في قرار كل عنصر: تاخده ولا تتخطاه؟',
    'عرّف dp[i] كأفضل نتيجة لأول i عنصر.',
    'التلميح التالت مقفول',
    'الحل الكامل مقفول',
  ];

  @override
  Widget build(BuildContext context) {
    final result = state.result;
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
                  child: Text(
                    context.t('${state.hints} من 4', '${state.hints} of 4'),
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: AppColors.onLime,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            // التلميحات: المفتوح رمادي فاتح برقم لافندر ونصه،
            // والمقفول أفتح برقم رمادي ونص «مقفول»، والضغط على
            // المقفول التالي يكشفه عبر الـ Cubit.
            for (var i = 0; i < _hints.length; i++) ...[
              _HintCard(
                number: i + 1,
                text: _hints[i],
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
              controller: TextEditingController(text: state.customInput),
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
                      'حالة الحكم (محاكاة محلية)',
                      'Judge Status (local simulation)',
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
                          : result.accepted
                              ? 'Accepted'
                              : 'Not accepted',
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
                      'Tests   ${result == null ? '—' : result.accepted ? '24 / 24' : '—'}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontFamily: 'monospace',
                        fontSize: 14,
                        height: 1.7,
                      ),
                    ),
                  ),
                  if (result != null && !result.accepted) ...[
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
                  'Expected 12   ·   Output ${result?.output ?? '—'}   ·   '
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

/// عمود المسألة الأيسر: نصها وشارتا القيود والأمثلة والشرح البصري
/// بأعمدة صغيرة كما في Figma.
class _ProblemColumn extends StatelessWidget {
  const _ProblemColumn({required this.problemCode});

  /// كود المسألة الحالية.
  final String problemCode;

  @override
  Widget build(BuildContext context) {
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
            Text(
              context.t('المسألة $problemCode', 'Problem $problemCode'),
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              problemCode == '1730C'
                  ? context.t(
                      'عندك مصفوفة من n عنصر، وممنوع تاخد عنصرين متجاورين. هات أكبر مجموع ممكن.',
                      'Given an array, pick non-adjacent elements with maximum sum.',
                    )
                  : context.t(
                      'ارجع للشرح البصري لو نسيت الفكرة، واكتب الحل خطوة خطوة زي ما اتشرحت.',
                      'Revisit the visual explanation if you forget the idea, then implement it step by step.',
                    ),
              style: GoogleFonts.ibmPlexSansArabic(
                color: context.text,
                fontSize: 15.5,
                height: 1.75,
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.lavender,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      'DP',
                      style: GoogleFonts.ibmPlexSansArabic(
                        color: AppColors.onLime,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  decoration: BoxDecoration(
                    color: context.bg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      'n ≤ 2·10⁵',
                      style: GoogleFonts.ibmPlexSansArabic(
                        color: AppColors.onLime,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              context.t('الأمثلة', 'Examples'),
              style: GoogleFonts.ibmPlexSansArabic(
                color: context.text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.bg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  'Input\n5\n2 7 9 3 1\n\nExpected\n12',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14.5,
                    height: 1.7,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              context.t('الشرح البصري', 'Visual Explanation'),
              style: GoogleFonts.ibmPlexSansArabic(
                color: context.text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            const _MiniBars(),
          ],
        ),
      ),
    );
  }
}

/// أعمدة الشرح البصري الصغيرة: رمادية، ورابعها ليموني وخامسها لافندر.
class _MiniBars extends StatelessWidget {
  const _MiniBars();

  @override
  Widget build(BuildContext context) {
    const bars = <(double, Color?)>[
      (42, null),
      (68, null),
      (98, null),
      (58, AppColors.lime),
      (80, AppColors.lavender),
    ];
    // FittedBox يصغّر الأعمدة على الشاشات الضيقة بدل أن تفيض.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < bars.length; i++) ...[
              Container(
                width: 44,
                height: bars[i].$1,
                decoration: BoxDecoration(
                  color: bars[i].$2 ?? const Color(0xFF3A3B38),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              if (i != bars.length - 1) const SizedBox(width: 12),
            ],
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
        context.t('الحكم محاكاة محلية حاليًا', 'Judge is a local simulation'),
        context.t(
          'النتيجة والتسليم حقيقيان في حسابك',
          'Result is saved for real',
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
