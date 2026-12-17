// شاشة نص المسألة والشرح البصري (Problem statement) كما في فريم Figma 02.
//
// ترتيب الشاشة داخل هيكل التطبيق المشترك: عنوان المسألة ووصفها وبطاقة
// حدودها، ثم وسوم الموضوعات ووصف المدخلات، ثم عنوان «الشرح في أربع
// خطوات» وبطاقات الخطوات الأربع، ثم بطاقة المسرح البيضاء وفيها الرسم
// البياني يمينًا وبانل شرح الإطار الحالي يسارًا وشريط تحكّم بالتشغيل
// والتنقّل والتقدّم، ثم الكود المرجعي وجدول الأخطاء الشائعة جنبًا إلى
// جنب، وزر مساحة الكود، وبطاقة «قاعدة سريعة» ختامية.
//
// الرسم البياني مرسوم بـ CustomPainter من بيانات الإطار الحالي:
// عقد مثبّتة سوداء، وعقدة بداية ليمونية، وعقدة هدف بحلقة لافندر،
// وحواف لافندر بأوزانها، وحواف مضيئة أو مسار نهائي بالأخضر.
// كل منطق التنقّل والتشغيل في ProblemStatementCubit.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../domain/entities/problem_statement.dart';
import '../cubit/problem_statement_cubit.dart';

/// شاشة نص المسألة؛ تنشئ الـ Cubit الخاص بها وتسلّمه للعرض.
class ProblemStatementPage extends StatelessWidget {
  /// منشئ ثابت؛ الشاشة لا تستقبل أي بيانات من الخارج.
  const ProblemStatementPage({super.key});

  @override
  Widget build(BuildContext context) {
    // الـ Cubit يُنشأ هنا ويُغلق عند مغادرة الشاشة فيُلغى مؤقّت التشغيل.
    return BlocProvider(
      create: (_) => ProblemStatementCubit(),
      child: const _StatementView(),
    );
  }
}

/// عرض الشاشة الفعلي، يبدّل بين التحميل والخطأ والمحتوى الكامل.
class _StatementView extends StatelessWidget {
  const _StatementView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProblemStatementCubit, ProblemStatementState>(
      builder: (context, state) {
        // قبل وصول المحتوى نعرض الهيكل بعنوان عام وحالة الانتظار أو الخطأ.
        if (state.loading || state.statement == null) {
          return AppShell(
            activeRoute: AppRoutes.problemStatement,
            title: 'نص المسألة',
            subtitle: 'الشرح البصري للمسألة في أربع خطوات.',
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 64),
              child: Center(
                child: state.loading
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.error ?? 'المسألة غير متاحة دلوقتي.',
                            style: GoogleFonts.ibmPlexSansArabic(
                              color: context.text,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 16),
                          LimePillButton(
                            label: 'حاول تاني',
                            onPressed:
                                context.read<ProblemStatementCubit>().load,
                          ),
                        ],
                      ),
              ),
            ),
          );
        }

        final problem = state.statement!;
        final mobile = MediaQuery.sizeOf(context).width < 760;
        return AppShell(
          activeRoute: AppRoutes.problemStatement,
          title: problem.title,
          subtitle: problem.description,
          meta: MetaPill(
            lines: [
              '${problem.codeLabel} · RATING ${problem.rating}',
              'TIME ${problem.timeLimit} · MEM ${problem.memoryLimit}',
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // وسوم الموضوعات ووصف صيغة المدخلات والمطلوب.
              _TagsRow(problem: problem, mobile: mobile),
              const SizedBox(height: 26),
              Text(
                'الشرح في أربع خطوات',
                style: GoogleFonts.cairo(
                  color: context.text,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              // بطاقات الخطوات الأربع، النشطة منها سوداء.
              _StepCards(problem: problem, state: state, mobile: mobile),
              const SizedBox(height: 14),
              // مسرح الشرح: الرسم البياني وبانل الإطار وشريط التحكّم.
              _Stage(problem: problem, state: state, mobile: mobile),
              const SizedBox(height: 28),
              // الكود المرجعي وجدول الأخطاء الشائعة.
              _ReferenceAndMistakes(problem: problem, mobile: mobile),
              const SizedBox(height: 18),
              // بطاقة القاعدة السريعة الختامية بالليموني الباهت.
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.limePale,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  problem.quickRule,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 14.5,
                    height: 1.7,
                    fontWeight: FontWeight.w600,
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

/// صف وسوم الموضوعات ووصف المدخلات بجانبها، يتكدّس على الهاتف.
class _TagsRow extends StatelessWidget {
  const _TagsRow({required this.problem, required this.mobile});

  /// محتوى المسألة لقراءة الوسوم ووصف المدخلات منه.
  final ProblemStatement problem;

  /// هل العرض ضيق فيتكدّس الوصف تحت الوسوم؟
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    // وسوم رمادية صغيرة على شكل كبسولات بنص إنجليزي.
    final tags = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tag in problem.tags)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: context.surfaceAlt,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              tag,
              textDirection: TextDirection.ltr,
              style: GoogleFonts.ibmPlexSansArabic(
                color: context.subText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
    final spec = Text(
      problem.inputSpec,
      style: GoogleFonts.ibmPlexSansArabic(
        color: context.subText,
        fontSize: 13.5,
        height: 1.7,
      ),
    );
    if (mobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [tags, const SizedBox(height: 12), spec],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        tags,
        const SizedBox(width: 18),
        Expanded(child: spec),
      ],
    );
  }
}

/// بطاقات الخطوات الأربع؛ الضغط على أي بطاقة ينتقل لخطوتها مباشرة.
class _StepCards extends StatelessWidget {
  const _StepCards({
    required this.problem,
    required this.state,
    required this.mobile,
  });

  /// محتوى المسألة لقراءة عناوين الخطوات.
  final ProblemStatement problem;

  /// حالة الشاشة لمعرفة الخطوة النشطة.
  final ProblemStatementState state;

  /// هل العرض ضيق فتتوزّع البطاقات اثنتين في كل صف؟
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    // بطاقة خطوة واحدة برقمها وعنوانها، سوداء عند النشاط وبيضاء في غير ذلك.
    Widget card(int index) {
      final active = state.step == index;
      return Material(
        color: active ? AppColors.ink : context.card,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => context.read<ProblemStatementCubit>().selectStep(index),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STEP 0${index + 1}',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: active ? AppColors.lime : context.subText,
                    fontFamily: 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  problem.steps[index].title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: active ? Colors.white : context.subText,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (mobile) {
      // صفان في كل منهما بطاقتان على الهاتف.
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: card(0)),
              const SizedBox(width: 10),
              Expanded(child: card(1)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: card(2)),
              const SizedBox(width: 10),
              Expanded(child: card(3)),
            ],
          ),
        ],
      );
    }
    // أربع بطاقات متساوية في صف واحد على الشاشات الواسعة.
    return Row(
      children: [
        for (var i = 0; i < problem.steps.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: card(i)),
        ],
      ],
    );
  }
}

/// مسرح الشرح: الرسم البياني وبانل نص الإطار وشريط التحكّم أسفلهما.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.problem,
    required this.state,
    required this.mobile,
  });

  /// محتوى المسألة لقراءة خطوات الشرح وإطاراتها.
  final ProblemStatement problem;

  /// حالة الشاشة: الخطوة والإطار الحاليان وحالة التشغيل.
  final ProblemStatementState state;

  /// هل العرض ضيق فيتكدّس بانل الشرح تحت الرسم؟
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final frame = problem.steps[state.step].frames[state.frame];

    // منطقة الرسم البياني على خلفية بيضاء، بارتفاع ثابت يناسب العرض.
    final graph = SizedBox(
      height: mobile ? 300 : 380,
      child: CustomPaint(
        painter: _GraphPainter(frame: frame, dark: context.isDark),
        child: const SizedBox.expand(),
      ),
    );

    // بانل شرح الإطار الحالي على سطح ثانوي، بعنوانه ونصه.
    final panel = Container(
      color: context.surfaceAlt,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            frame.heading,
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            frame.body,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.text,
              fontSize: 14.5,
              height: 1.8,
            ),
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // في RTL الرسم أولًا فيظهر يمينًا كما في Figma، والبانل يسارًا.
          if (mobile)
            Column(children: [graph, panel])
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 57, child: graph),
                  Expanded(flex: 43, child: panel),
                ],
              ),
            ),
          Divider(height: 1, color: context.borderColor),
          _StageControls(state: state),
        ],
      ),
    );
  }
}

/// شريط تحكّم المسرح: زر التشغيل وأسهم التنقّل وشريط التقدّم والعدّاد.
class _StageControls extends StatelessWidget {
  const _StageControls({required this.state});

  /// حالة الشاشة لمعرفة موضع الإطار وحالة التشغيل وحدود التنقّل.
  final ProblemStatementState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProblemStatementCubit>();
    // نسبة التقدّم داخل إطارات الخطوة الحالية لشريط التقدّم.
    final progress =
        state.frameCount == 0 ? 0.0 : (state.frame + 1) / state.frameCount;

    // زر سهم دائري أبيض بحدود، يُعطَّل عند أول أو آخر إطار.
    Widget arrow(IconData icon, VoidCallback? onPressed, String tooltip) {
      return Material(
        color: context.card,
        shape: CircleBorder(side: BorderSide(color: context.borderColor)),
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon, color: context.text, size: 20),
        ),
      );
    }

    // على العرض الضيق تقلّ المسافات ويختفي العدّاد حتى لا يفيض الشريط.
    final narrow = MediaQuery.sizeOf(context).width < 560;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: narrow ? 12 : 20, vertical: 14),
      child: Row(
        children: [
          // زر التشغيل الليموني يتحوّل إلى إيقاف أثناء التشغيل التلقائي.
          LimePillButton(
            label: state.playing ? 'إيقاف' : 'شغّل',
            icon:
                state.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            onPressed: cubit.togglePlay,
          ),
          SizedBox(width: narrow ? 8 : 12),
          // السابق سهم لليمين والتالي سهم لليسار بما يناسب اتجاه RTL.
          arrow(
            Icons.arrow_forward_rounded,
            state.isFirst ? null : cubit.previous,
            'الإطار السابق',
          ),
          const SizedBox(width: 8),
          arrow(
            Icons.arrow_back_rounded,
            state.isLast ? null : cubit.next,
            'الإطار التالي',
          ),
          SizedBox(width: narrow ? 10 : 16),
          // شريط تقدّم رفيع جزؤه المنجز ليموني كما في التصميم.
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: context.borderColor,
                color: AppColors.lime,
              ),
            ),
          ),
          if (!narrow) const SizedBox(width: 16),
          // عدّاد الإطار الحالي من إطارات الخطوة، بصيغة 1/3، ويختفي
          // على الهاتف توفيرًا للمساحة لشريط التقدّم.
          if (!narrow)
            Text(
              '${state.frame + 1}/${state.frameCount}',
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: context.subText,
                fontFamily: 'monospace',
                fontSize: 13,
              ),
            ),
        ],
      ),
    );
  }
}

/// رسّام الرسم البياني للمحطات الخمس وطرقها الموزونة في كل إطار.
///
/// مواضع العقد نسب من حجم منطقة الرسم فتعمل بأي مقاس: البداية يسارًا
/// والهدف أقصى اليمين كما في Figma. الحواف لافندر بأوزانها، والمضيئة
/// منها أو حواف المسار النهائي خضراء أسمك. العقدة المثبّتة سوداء،
/// والبداية ليمونية، والهدف بيضاء بحلقة لافندر سميكة، وتظهر المسافة
/// المعروفة تحت العقدة متى توفّرت في بيانات الإطار.
class _GraphPainter extends CustomPainter {
  const _GraphPainter({required this.frame, required this.dark});

  /// إطار الشرح الحالي الذي يحدّد حالة العقد والحواف والمسافات.
  final ExplanationFrame frame;

  /// هل الوضع داكن فتتغيّر ألوان العقد العادية ونصوص الأوزان؟
  final bool dark;

  /// مواضع العقد الخمس كنسب (x, y) من حجم الرسم، مفهرسة برقم العقدة.
  static const _positions = <int, Offset>{
    1: Offset(0.14, 0.52),
    2: Offset(0.40, 0.18),
    3: Offset(0.40, 0.84),
    4: Offset(0.67, 0.50),
    5: Offset(0.90, 0.52),
  };

  /// الطرق الثمانية بأوزانها: (من، إلى، الوقت) كما في بيانات المسألة.
  static const _edges = <(int, int, int)>[
    (1, 2, 2),
    (1, 3, 5),
    (2, 3, 1),
    (2, 4, 4),
    (2, 5, 7),
    (3, 4, 1),
    (3, 5, 6),
    (4, 5, 3),
  ];

  /// حواف المسار النهائي الأقصر 1 ← 2 ← 3 ← 4 ← 5 بصيغة «من-إلى».
  static const _finalPath = {'1-2', '2-3', '3-4', '4-5'};

  @override
  void paint(Canvas canvas, Size size) {
    // نصف قطر العقدة يتناسب مع أصغر بُعد حتى لا تتداخل على الهاتف.
    final radius = math.min(size.width, size.height) * 0.085;
    Offset at(int node) => Offset(
          _positions[node]!.dx * size.width,
          _positions[node]!.dy * size.height,
        );

    // رسم الحواف أولًا حتى تقع العقد فوقها، مع وزن كل حافة في منتصفها.
    for (final (from, to, weight) in _edges) {
      final key = '$from-$to';
      final highlighted = frame.highlightedEdges.contains(key) ||
          (frame.showFinalPath && _finalPath.contains(key));
      canvas.drawLine(
        at(from),
        at(to),
        Paint()
          ..color =
              highlighted ? const Color(0xFF8FBF2F) : AppColors.lavenderDeep
          ..strokeWidth = highlighted ? 5 : 3
          ..strokeCap = StrokeCap.round,
      );
      // وزن الحافة بخط أحادي المسافة رمادي فوق منتصف الخط بقليل.
      final mid = Offset(
        (at(from).dx + at(to).dx) / 2,
        (at(from).dy + at(to).dy) / 2 - 14,
      );
      _drawText(
        canvas,
        '$weight',
        mid,
        TextStyle(
          color: dark ? AppColors.ink2Dark : AppColors.ink2,
          fontFamily: 'monospace',
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      );
    }

    // رسم العقد فوق الحواف: التعبئة والحلقة والرقم والمسافة إن وُجدت.
    for (var node = 1; node <= 5; node++) {
      final center = at(node);
      final settled = frame.settled.contains(node);
      final isStart = node == 1;
      final isTarget = node == 5;
      // لون تعبئة العقدة بحسب حالتها في الإطار الحالي.
      final fill = settled
          ? AppColors.ink
          : isStart
              ? AppColors.lime
              : dark
                  ? AppColors.panelDark
                  : Colors.white;
      canvas.drawCircle(center, radius, Paint()..color = fill);
      // حلقة العقدة: لافندر سميكة للهدف، ورفيعة رمادية لغير المثبّتة.
      if (!settled) {
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..color = isTarget
                ? AppColors.lavenderDeep
                : dark
                    ? AppColors.borderDark
                    : AppColors.border
            ..style = PaintingStyle.stroke
            ..strokeWidth = isTarget ? 5 : 2,
        );
      }
      // رقم العقدة في مركزها، أبيض فوق الأسود وأسود فوق الفاتح.
      _drawText(
        canvas,
        '$node',
        center,
        TextStyle(
          color: settled ? Colors.white : AppColors.ink,
          fontFamily: 'monospace',
          fontSize: radius * 0.62,
          fontWeight: FontWeight.w800,
        ),
      );
      // المسافة المعروفة تحت العقدة متى حملها الإطار وكانت معروفة.
      if (frame.distances.length > node && frame.distances[node] >= 0) {
        _drawText(
          canvas,
          'dist = ${frame.distances[node]}',
          Offset(center.dx, center.dy + radius + 14),
          TextStyle(
            color: dark ? AppColors.ink2Dark : AppColors.ink2,
            fontFamily: 'monospace',
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        );
      }
    }
  }

  /// يرسم نصًّا متمركزًا حول نقطة معيّنة باتجاه LTR للأرقام والرموز.
  void _drawText(Canvas canvas, String text, Offset center, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  /// إعادة الرسم عند تغيّر الإطار أو الوضع الليلي فقط.
  @override
  bool shouldRepaint(covariant _GraphPainter oldDelegate) =>
      oldDelegate.frame != frame || oldDelegate.dark != dark;
}

/// قسما أسفل المسرح: الكود المرجعي يمينًا والأخطاء الشائعة يسارًا.
class _ReferenceAndMistakes extends StatelessWidget {
  const _ReferenceAndMistakes({required this.problem, required this.mobile});

  /// محتوى المسألة لقراءة الكود المرجعي والأخطاء منه.
  final ProblemStatement problem;

  /// هل العرض ضيق فيتكدّس القسمان عموديًّا؟
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    // قسم الكود المرجعي: عنوان وبطاقة سوداء بالكود وزر مساحة الكود.
    final code = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'الكود المرجعي',
          style: GoogleFonts.cairo(
            color: context.text,
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.codeBg,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SelectableText(
                problem.referenceCode,
                style: const TextStyle(
                  color: Color(0xFFF2F2EC),
                  fontFamily: 'monospace',
                  fontSize: 13,
                  height: 1.55,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: LimePillButton(
            label: 'جرّب بنفسك في مساحة الكود',
            icon: Icons.code_rounded,
            onPressed: () => context.go(AppRoutes.workspace),
          ),
        ),
      ],
    );

    // قسم الأخطاء الشائعة: عنوان وبطاقة بيضاء بجدول الخطأ ونتيجته.
    final mistakes = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'أخطاء بيقع فيها معظم الناس',
          style: GoogleFonts.cairo(
            color: context.text,
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: context.card,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              // ترويسة الجدول: الخطأ ونتيجته.
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'الخطأ',
                        style: GoogleFonts.ibmPlexSansArabic(
                          color: context.subText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      'النتيجة',
                      style: GoogleFonts.ibmPlexSansArabic(
                        color: context.subText,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              for (final mistake in problem.mistakes) ...[
                Divider(height: 1, color: context.borderColor),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          mistake.text,
                          style: GoogleFonts.ibmPlexSansArabic(
                            color: context.text,
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      _ResultStamp(result: mistake.result),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    if (mobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [code, const SizedBox(height: 26), mistakes],
      );
    }
    // في RTL الكود أولًا فيظهر يمينًا والأخطاء يسارًا كما في Figma.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: code),
        const SizedBox(width: 22),
        Expanded(child: mistakes),
      ],
    );
  }
}

/// شارة نتيجة خطأ شائع: WA وردية أو TLE صفراء كما في جدول Figma.
class _ResultStamp extends StatelessWidget {
  const _ResultStamp({required this.result});

  /// نص النتيجة المختصر، WA أو TLE.
  final String result;

  @override
  Widget build(BuildContext context) {
    // ألوان الشارة بحسب النتيجة، مطابقة لشارات حالات جدول المسائل.
    final (background, foreground) = result == 'TLE'
        ? (const Color(0xFFF7EAD0), const Color(0xFF8A5F00))
        : (const Color(0xFFFBE3E0), const Color(0xFFB3351F));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        result,
        textDirection: TextDirection.ltr,
        style: TextStyle(
          color: foreground,
          fontFamily: 'monospace',
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
