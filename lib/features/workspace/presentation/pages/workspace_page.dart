// شاشة مساحة الكود (Code workspace) كما في فريم Figma رقم 03.
//
// التخطيط على الشاشات الواسعة بطاقة بيضاء واحدة بثلاثة أعمدة:
// عمود الچاج والتلميحات والإدخال المخصص على اليمين، والمحرر الأسود
// في المنتصف، وعمود نص المسألة وأمثلتها على اليسار، وكل عمود
// داخليًّا باتجاه RTL عدا الكود والإدخال فباتجاه LTR. على الشاشات
// الأضيق تتكدّس الأعمدة عموديًّا والمحرر أولًا لأنه موضع العمل.
//
// كل منطق اللغة والتلميحات والتشغيل والإرسال في WorkspaceCubit؛
// هذه الشاشة تعرض الحالة وترسل أفعال المستخدم، ومتحكّما نص المحرر
// والإدخال المخصص وحدهما يعيشان هنا لمزامنة النص المعروض.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../cubit/workspace_cubit.dart';

/// شاشة مساحة الكود؛ تنشئ الـ Cubit الخاص بها وتسلّمه للعرض.
class WorkspacePage extends StatelessWidget {
  /// منشئ ثابت؛ الشاشة لا تستقبل أي بيانات من الخارج.
  const WorkspacePage({super.key});

  @override
  Widget build(BuildContext context) {
    // الـ Cubit يُنشأ هنا ويُغلق تلقائيًّا عند مغادرة الشاشة.
    return BlocProvider(
      create: (_) => WorkspaceCubit(),
      child: const _WorkspaceView(),
    );
  }
}

/// عرض الشاشة الفعلي داخل هيكل التطبيق، مرتبطًا بحالة الـ Cubit.
class _WorkspaceView extends StatelessWidget {
  const _WorkspaceView();

  @override
  Widget build(BuildContext context) {
    return AppShell(
      activeRoute: AppRoutes.workspace,
      title: 'مساحة الكود',
      subtitle: 'أقل وقت للوصول — المسألة شمال، المحرر في النص، '
          'التلميحات وحالة الچاج يمين.',
      meta: const MetaPill(lines: ['CF 20C · 1500', '2s / 256MB']),
      child: BlocBuilder<WorkspaceCubit, WorkspaceState>(
        builder: (context, state) {
          final cubit = context.read<WorkspaceCubit>();
          final width = MediaQuery.sizeOf(context).width;
          // الأعمدة الثلاثة تحتاج عرضًا واسعًا؛ دون ذلك تتكدّس عموديًّا.
          if (width < 1100) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _EditorCard(state: state, cubit: cubit),
                const SizedBox(height: 16),
                _JudgeColumn(state: state, cubit: cubit),
                const SizedBox(height: 16),
                _ProblemColumn(),
              ],
            );
          }
          // بطاقة واحدة مقسّمة لثلاثة أعمدة بفواصل رفيعة كما في Figma.
          // في RTL أول عمود يظهر يمينًا: الچاج، ثم المحرر، ثم المسألة.
          return Container(
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(28),
            ),
            clipBehavior: Clip.antiAlias,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 292,
                    child: _JudgeColumn(state: state, cubit: cubit),
                  ),
                  VerticalDivider(width: 1, color: context.borderColor),
                  Expanded(
                    child:
                        _EditorCard(state: state, cubit: cubit, framed: false),
                  ),
                  VerticalDivider(width: 1, color: context.borderColor),
                  const SizedBox(width: 300, child: _ProblemColumn()),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// عمود نص المسألة: العنوان والنص والقيود والمثالان وزر الرجوع للشرح.
class _ProblemColumn extends StatelessWidget {
  const _ProblemColumn();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.card,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'أقل وقت للوصول',
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'مدينة فيها n محطة وm طريق رايح جاي، كل طريق بياخد وقت w. '
            'اطبع أقل وقت من s لـ t، أو -1 لو مفيش طريق.',
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 13.5,
              height: 1.75,
            ),
          ),
          const SizedBox(height: 12),
          // القيود بصيغة رياضية مختصرة كما في Figma.
          Text(
            'القيود: 2 ≤ n ≤ 10⁵ ، 1 ≤ w ≤ 10⁶',
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.text,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          // المثال الأول: نفس رسم الشرح، وأقصر وقت فيه 7.
          const _Example(
            title: 'مثال ١',
            input:
                '5 8\n1 2 2\n1 3 5\n2 3 1\n2 4 4\n3 4 1\n3 5 6\n4 5 3\n2 5 7\n1 5',
            output: '7',
          ),
          const SizedBox(height: 20),
          // المثال الثاني: الطريق 1 ← 3 ← 4 بمجموع 2 أسرع من المباشر.
          const _Example(
            title: 'مثال ٢',
            input: '4 4\n1 2 10\n2 4 10\n1 3 1\n3 4 1\n1 4',
            output: '2',
          ),
          const SizedBox(height: 20),
          GhostPillButton(
            label: 'ارجع للشرح البصري',
            icon: Icons.route_outlined,
            onPressed: () => context.go(AppRoutes.problemStatement),
          ),
        ],
      ),
    );
  }
}

/// مثال واحد من أمثلة المسألة: عنوانه وإدخاله وناتجه في بطاقتين سوداوين.
class _Example extends StatelessWidget {
  const _Example({
    required this.title,
    required this.input,
    required this.output,
  });

  /// عنوان المثال، مثل «مثال ١».
  final String title;

  /// نص إدخال المثال كاملًا بأسطره.
  final String input;

  /// نص الناتج المتوقع من المثال.
  final String output;

  @override
  Widget build(BuildContext context) {
    // بطاقة سوداء صغيرة لنص أحادي المسافة باتجاه LTR.
    Widget codeBox(String text) => Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.codeBg,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(
              text,
              style: const TextStyle(
                color: Color(0xFFF2F2EC),
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
        );

    // عنوان فرعي صغير فوق كل بطاقة، مثل Input وOutput بالإنجليزية.
    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            text,
            textDirection: TextDirection.ltr,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: GoogleFonts.cairo(
            color: context.text,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        label('Input'),
        codeBox(input),
        const SizedBox(height: 14),
        label('Output'),
        codeBox(output),
      ],
    );
  }
}

/// بطاقة المحرر: شريط اللغة والملف والتصفير، وجسم الكود، وأزرار التنفيذ.
class _EditorCard extends StatefulWidget {
  const _EditorCard({
    required this.state,
    required this.cubit,
    this.framed = true,
  });

  /// حالة مساحة الكود الحالية لعرض اللغة والكود وحالة الأزرار.
  final WorkspaceState state;

  /// الـ Cubit لإرسال أفعال المستخدم إليه.
  final WorkspaceCubit cubit;

  /// هل المحرر بطاقة مستقلة بإطارها، أم عمود داخل بطاقة الأعمدة؟
  final bool framed;

  @override
  State<_EditorCard> createState() => _EditorCardState();
}

/// حالة بطاقة المحرر المحلية: متحكّم نص الكود ومزامنته مع الحالة.
class _EditorCardState extends State<_EditorCard> {
  /// متحكّم حقل الكود، يبدأ بنص الحالة الحالي.
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.state.code);
  }

  @override
  void didUpdateWidget(covariant _EditorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // إذا استُبدل الكود من الخارج (تصفير أو لغة أو حل التلميح الرابع)
    // نحدّث نص الحقل ونضع المؤشر في النهاية. الكتابة العادية لا تغيّر
    // عدّاد المراجعة فلا يُمسّ موضع المؤشر أثناء الكتابة.
    if (oldWidget.state.codeRevision != widget.state.codeRevision &&
        _controller.text != widget.state.code) {
      _controller.value = TextEditingValue(
        text: widget.state.code,
        selection: TextSelection.collapsed(offset: widget.state.code.length),
      );
    }
  }

  @override
  void dispose() {
    // تحرير متحكّم الحقل عند إغلاق الشاشة منعًا لتسرّب الذاكرة.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final cubit = widget.cubit;
    final busy = state.action != WorkspaceAction.idle;
    // عدد أسطر الكود الحالي لعرضه بجانب اسم الملف كما في Figma.
    final lineCount = state.code.split('\n').length;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // شريط المحرر العلوي: اختيار اللغة واسم الملف وزر التصفير.
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'اللغة',
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: context.subText,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // قائمة اختيار اللغة على شكل كبسولة بحدود رفيعة.
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: context.card,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: DropdownButton<CodeLanguage>(
                      value: state.language,
                      underline: const SizedBox.shrink(),
                      borderRadius: BorderRadius.circular(18),
                      style: GoogleFonts.ibmPlexSansArabic(
                        color: context.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      items: [
                        for (final language in CodeLanguage.values)
                          DropdownMenuItem(
                            value: language,
                            child: Text(language.label),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) cubit.setLanguage(value);
                      },
                    ),
                  ),
                  if (MediaQuery.sizeOf(context).width >= 760) ...[
                    const SizedBox(width: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 130),
                      child: Text(
                        '${state.language.fileName} · $lineCount lines',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: context.subText,
                          fontFamily: 'monospace',
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              GhostPillButton(label: 'تصفير', onPressed: cubit.reset),
            ],
          ),
        ),
        // جسم المحرر الأسود بأرقام الأسطر على يساره.
        Expanded(child: _CodeEditor(controller: _controller, cubit: cubit)),
        // فوتر المحرر: تشغيل الأمثلة شبحي والإرسال ليموني.
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              GhostPillButton(
                label: state.action == WorkspaceAction.running
                    ? 'جارٍ التشغيل…'
                    : 'تشغيل على الأمثلة',
                icon: Icons.play_arrow_rounded,
                onPressed: busy ? null : cubit.runSamples,
              ),
              LimePillButton(
                label: state.action == WorkspaceAction.submitting
                    ? 'جارٍ الإرسال…'
                    : 'Submit',
                icon: Icons.send_rounded,
                onPressed: busy ? null : cubit.submit,
              ),
            ],
          ),
        ),
      ],
    );

    // داخل بطاقة الأعمدة لا إطار إضافيًا، وخارجها بطاقة بيضاء مستقلة.
    if (!widget.framed) {
      return Container(color: context.card, child: content);
    }
    return Container(
      height: 720,
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}

/// جسم محرر الكود الأسود مع عمود أرقام الأسطر، باتجاه LTR دائمًا.
class _CodeEditor extends StatelessWidget {
  const _CodeEditor({required this.controller, required this.cubit});

  /// متحكّم نص الكود المملوك لبطاقة المحرر.
  final TextEditingController controller;

  /// الـ Cubit لتحديث نص الحل مع كل كتابة.
  final WorkspaceCubit cubit;

  @override
  Widget build(BuildContext context) {
    // أرقام الأسطر تُبنى من نص الحقل نفسه فتتزامن مع الكتابة مباشرة.
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final lines = value.text.split('\n').length;
        return Container(
          color: AppColors.codeBg,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // عمود أرقام الأسطر رماديًا ومحاذى لليمين بجانب الكود.
                  SizedBox(
                    width: 48,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 1; i <= lines; i++)
                          Text(
                            '$i',
                            style: const TextStyle(
                              color: Color(0xFF6E7069),
                              fontFamily: 'monospace',
                              fontSize: 13,
                              height: 1.55,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // حقل الكود نفسه بلا حدود، بخط أحادي المسافة فاتح.
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: cubit.setCode,
                      maxLines: null,
                      minLines: 22,
                      keyboardType: TextInputType.multiline,
                      style: const TextStyle(
                        color: Color(0xFFF2F2EC),
                        fontFamily: 'monospace',
                        fontSize: 13,
                        height: 1.55,
                      ),
                      decoration: const InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.only(right: 16),
                      ),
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

/// عمود الچاج والتلميحات والإدخال المخصص على سطح ثانوي.
class _JudgeColumn extends StatefulWidget {
  const _JudgeColumn({required this.state, required this.cubit});

  /// حالة مساحة الكود لعرض حالة الچاج والتلميحات والنتيجة.
  final WorkspaceState state;

  /// الـ Cubit لإرسال كشف التلميحات والتشغيل المخصص إليه.
  final WorkspaceCubit cubit;

  @override
  State<_JudgeColumn> createState() => _JudgeColumnState();
}

/// حالة عمود الچاج المحلية: متحكّم حقل الإدخال المخصص فقط.
class _JudgeColumnState extends State<_JudgeColumn> {
  /// متحكّم الإدخال المخصص، يبدأ بالمثال الجاهز من الحالة.
  late final TextEditingController _inputController;

  /// نصوص التلميحات الأربعة بالترتيب، من الأعم إلى الأخص.
  static const _hints = [
    'مثّل كل محطة عقدة وكل طريق حافة وزنها الوقت، والطرق رايحة جاية.',
    'الأوزان موجبة، فاستخدم Dijkstra وخزّن أفضل وقت معروف في dist.',
    'قائمة أولوية تطلع المحطة الأقرب أولًا، وتجاهل النسخ القديمة منها.',
    'اطبع dist[t] أو -1 لو ما اتوصلش، وخلي المسافات long long.',
  ];

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController(text: widget.state.customInput);
  }

  @override
  void dispose() {
    // تحرير متحكّم الحقل عند إغلاق الشاشة منعًا لتسرّب الذاكرة.
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final cubit = widget.cubit;
    final busy = state.action != WorkspaceAction.idle;

    return Container(
      color: context.surfaceAlt,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // بطاقة حالة الچاج السوداء في أعلى العمود.
          _JudgeCard(state: state),
          const SizedBox(height: 20),
          // عنوان التلميحات وعدّاد المكشوف منها.
          Row(
            children: [
              Expanded(
                child: Text(
                  'التلميحات',
                  style: GoogleFonts.cairo(
                    color: context.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${state.hints}/4',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: context.subText,
                  fontFamily: 'monospace',
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // بطاقات التلميحات: المقفولة بحدود متقطعة والمكشوفة بنصها.
          for (var i = 0; i < _hints.length; i++) ...[
            _HintCard(
              index: i,
              revealed: i < state.hints,
              text: _hints[i],
            ),
            const SizedBox(height: 10),
          ],
          GhostPillButton(
            label: state.hints >= 4
                ? 'ظهرت كل التلميحات'
                : 'اكشف التلميح اللي بعده',
            onPressed: state.hints >= 4 ? null : cubit.revealHint,
          ),
          const SizedBox(height: 10),
          Text(
            'التلميح الرابع بينزّل الحل الكامل في المحرر.',
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 12.5,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          // قسم الإدخال المخصص: حقل أحادي المسافة وزر تشغيله.
          Text(
            'إدخال مخصص',
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _inputController,
            onChanged: cubit.setInput,
            minLines: 4,
            maxLines: 6,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: context.text,
              fontFamily: 'monospace',
              fontSize: 13,
              height: 1.6,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: context.card,
              contentPadding: const EdgeInsets.all(16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: context.borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: context.borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: AppColors.lime, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GhostPillButton(
              label: 'شغّل الإدخال المخصص',
              icon: Icons.play_arrow_rounded,
              onPressed: busy ? null : cubit.runCustom,
            ),
          ),
          // آخر نتيجة محكّم تظهر أسفل العمود متى وصلت.
          if (state.result != null) ...[
            const SizedBox(height: 18),
            _ResultCard(state: state),
          ],
        ],
      ),
    );
  }
}

/// بطاقة حالة الچاج السوداء: العنوان والحالة الحالية وبيانات الانتظار.
class _JudgeCard extends StatelessWidget {
  const _JudgeCard({required this.state});

  /// حالة مساحة الكود لاشتقاق نص الحالة من العملية والنتيجة.
  final WorkspaceState state;

  @override
  Widget build(BuildContext context) {
    // نص الحالة بحسب ما يجري الآن أو آخر نتيجة وصلت.
    final status = switch (state.action) {
      WorkspaceAction.running => 'جارٍ التشغيل…',
      WorkspaceAction.submitting => 'جارٍ فحص الحل…',
      WorkspaceAction.idle => state.result == null
          ? 'جاهز'
          : state.result!.accepted
              ? 'Accepted'
              : 'Wrong Answer',
    };
    // سطر البيانات أسفل الحالة: الانتظار قبل أي نتيجة، والوقت والذاكرة بعدها.
    final detail = state.result == null
        ? 'queue: 0 · avg 0.4s'
        : '${state.result!.time} · ${state.result!.memory}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'حالة الچاج',
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white54,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            status,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            detail,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              color: Colors.white54,
              fontFamily: 'monospace',
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// بطاقة تلميح واحد: مقفولة بحدود متقطعة، أو مكشوفة بنص التلميح.
class _HintCard extends StatelessWidget {
  const _HintCard({
    required this.index,
    required this.revealed,
    required this.text,
  });

  /// رقم التلميح بدءًا من صفر، ويظهر للمستخدم بدءًا من واحد.
  final int index;

  /// هل كُشف هذا التلميح فيظهر نصه بدل «مقفول»؟
  final bool revealed;

  /// نص التلميح نفسه عند كشفه.
  final String text;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Text(
        revealed ? text : 'تلميح ${index + 1} — مقفول',
        style: GoogleFonts.ibmPlexSansArabic(
          color: revealed ? context.text : context.subText,
          fontSize: 13.5,
          height: 1.65,
        ),
      ),
    );
    // المقفولة بحدود متقطعة كما في Figma، والمكشوفة بحدود عادية.
    if (revealed) {
      return Container(
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.borderColor),
        ),
        child: content,
      );
    }
    return CustomPaint(
      painter: _DashedBorderPainter(color: context.borderColor),
      child: Container(
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(18),
        ),
        child: content,
      ),
    );
  }
}

/// رسّام حدود متقطعة مستديرة الزوايا لبطاقات التلميحات المقفولة.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  /// لون الحدود المتقطعة.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // مسار مستطيل بزوايا مستديرة نصف قطرها 18 مثل البطاقة نفسها.
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(18),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    // تقطيع المسار إلى شرطات قصيرة متساوية بينها فراغات.
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = distance + 6;
        canvas.drawPath(
          metric.extractPath(distance, end.clamp(0, metric.length)),
          paint,
        );
        distance = end + 5;
      }
    }
  }

  /// إعادة الرسم عند تغيّر لون الحدود فقط.
  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// بطاقة آخر نتيجة محكّم: أيقونة القبول أو الرفض والناتج والوقت والذاكرة.
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.state});

  /// حالة مساحة الكود الحاملة لآخر نتيجة وصلت.
  final WorkspaceState state;

  @override
  Widget build(BuildContext context) {
    final result = state.result!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            result.accepted ? Icons.check_circle_rounded : Icons.error_rounded,
            color: result.accepted ? const Color(0xFF8FBF2F) : AppColors.danger,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // الناتج قد يكون رقمًا أو رسالة عربية، فيُعرض كما هو.
                SelectableText(
                  result.output,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 14,
                    height: 1.6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'الوقت ${result.time} · الذاكرة ${result.memory}',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.subText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
