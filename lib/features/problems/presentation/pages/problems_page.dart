// شاشة قائمة مسائل التدريب (Problems) كما في فريم Figma رقم 01.
//
// ترتيب الشاشة من الأعلى إلى الأسفل داخل هيكل التطبيق المشترك:
// عنوان «المسائل» ووصفه وبطاقة «PROBLEMS 128»، ثم صف فيه فلتر
// الموضوعات على شكل كبسولة مقسّمة وحقل بحث بالاسم، ثم بطاقة بيضاء
// فيها جدول المسائل (المسألة، الموضوع، الصعوبة، نسبة القبول، حالتك،
// وزرا «الشرح» و«الكود» لكل صف)، وأخيرًا سطر بعدد المسائل الظاهرة.
// على الهاتف يتحوّل كل صف جدول إلى بطاقة مكدّسة حتى لا ينضغط المحتوى.
//
// كل منطق البحث والفلترة والتحميل في ProblemsCubit؛ هذه الشاشة تعرض
// الحالة فقط وترسل أفعال المستخدم إلى الـ Cubit.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../domain/entities/problem.dart';
import '../cubit/problems_cubit.dart';

/// شاشة قائمة المسائل؛ تنشئ الـ Cubit الخاص بها وتسلّمه للعرض.
class ProblemsPage extends StatelessWidget {
  /// منشئ ثابت؛ الشاشة لا تستقبل أي بيانات من الخارج.
  const ProblemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // الـ Cubit يُنشأ هنا ويُغلق تلقائيًّا عند مغادرة الشاشة،
    // ويبدأ تحميل المسائل فور إنشائه.
    return BlocProvider(
      create: (_) => ProblemsCubit(),
      child: const _ProblemsView(),
    );
  }
}

/// عرض الشاشة الفعلي داخل هيكل التطبيق، مرتبطًا بحالة الـ Cubit.
class _ProblemsView extends StatefulWidget {
  const _ProblemsView();

  @override
  State<_ProblemsView> createState() => _ProblemsViewState();
}

/// حالة العرض المحلية: متحكّم حقل البحث فقط، وباقي الحالة في الـ Cubit.
class _ProblemsViewState extends State<_ProblemsView> {
  /// متحكّم حقل البحث، لازم لمسح النص عند الضغط على «مسح الفلاتر».
  final _searchController = TextEditingController();

  @override
  void dispose() {
    // تحرير متحكّم الحقل عند إغلاق الشاشة منعًا لتسرّب الذاكرة.
    _searchController.dispose();
    super.dispose();
  }

  /// يمسح نص البحث والفلتر معًا من الحقل ومن حالة الـ Cubit.
  void _clearAll(BuildContext context) {
    _searchController.clear();
    context.read<ProblemsCubit>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 700;
    return AppShell(
      activeRoute: AppRoutes.problems,
      title: 'المسائل',
      subtitle: 'اختار مسألة وادخل على شرحها البصري أو مساحة الكود على طول.',
      meta: const MetaPill(lines: ['PROBLEMS 128']),
      child: BlocBuilder<ProblemsCubit, ProblemsState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // صف الفلاتر: كبسولة الموضوعات وحقل البحث بجانبها،
              // ويتكدّسان عموديًّا على الهاتف.
              _FilterRow(
                state: state,
                controller: _searchController,
                mobile: mobile,
              ),
              const SizedBox(height: 18),
              // بطاقة الجدول البيضاء، أو حالة التحميل/الخطأ/الفراغ داخلها.
              _ProblemsTable(
                state: state,
                mobile: mobile,
                onClearFilters: () => _clearAll(context),
              ),
              const SizedBox(height: 14),
              // سطر ختامي بعدد المسائل الظاهرة من إجمالي العيّنة.
              Text(
                'ظاهر ${state.visible.length} من ${state.problems.length} '
                'مسألة في العينة دي.',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: context.subText,
                  fontSize: 13,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// صف الفلاتر: كبسولة موضوعات مقسّمة وحقل بحث باسم المسألة.
class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.state,
    required this.controller,
    required this.mobile,
  });

  /// حالة الشاشة الحالية لمعرفة الموضوع المختار ونص البحث.
  final ProblemsState state;

  /// متحكّم حقل البحث المملوك للعرض الأب.
  final TextEditingController controller;

  /// هل العرض ضيق فيتكدّس الفلتر والبحث عموديًّا؟
  final bool mobile;

  /// موضوعات الفلتر كما في Figma، وnull يعني «الكل» دون فلترة.
  static const _topics = <String?>[null, 'Graphs', 'DP', 'Greedy', 'Math'];

  @override
  Widget build(BuildContext context) {
    // كبسولة بيضاء واحدة مقسّمة إلى أزرار موضوعات، النشط منها أسود.
    final segmented = Container(
      height: 52,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (final topic in _topics)
            Expanded(
              child: _TopicSegment(
                label: topic ?? 'الكل',
                active: state.topic == topic,
                onTap: () => context.read<ProblemsCubit>().setTopic(topic),
              ),
            ),
        ],
      ),
    );

    // حقل بحث منفصل على شكل كبسولة بيضاء، يفلتر أثناء الكتابة مباشرة.
    final search = TextField(
      controller: controller,
      onChanged: context.read<ProblemsCubit>().search,
      style: GoogleFonts.ibmPlexSansArabic(
        color: context.text,
        fontSize: 14.5,
      ),
      decoration: InputDecoration(
        hintText: 'دوّر باسم المسألة...',
        hintStyle: GoogleFonts.ibmPlexSansArabic(
          color: context.subText,
          fontSize: 14.5,
        ),
        filled: true,
        fillColor: context.card,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 22, vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.lime, width: 2),
        ),
      ),
    );

    if (mobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [segmented, const SizedBox(height: 12), search],
      );
    }
    return Row(
      children: [
        Expanded(child: segmented),
        const SizedBox(width: 14),
        SizedBox(width: 280, child: search),
      ],
    );
  }
}

/// زر موضوع واحد داخل الكبسولة المقسّمة؛ النشط أسود بنص أبيض.
class _TopicSegment extends StatelessWidget {
  const _TopicSegment({
    required this.label,
    required this.active,
    required this.onTap,
  });

  /// نص الزر: «الكل» أو اسم الموضوع بالإنجليزية.
  final String label;

  /// هل هذا الموضوع هو المختار حاليًّا للفلترة؟
  final bool active;

  /// ما يحدث عند الضغط: اختيار هذا الموضوع في الـ Cubit.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.ink : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.ibmPlexSansArabic(
              color: active ? Colors.white : context.subText,
              fontSize: 14.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// بطاقة جدول المسائل، وتشمل حالات التحميل والخطأ وعدم وجود نتائج.
class _ProblemsTable extends StatelessWidget {
  const _ProblemsTable({
    required this.state,
    required this.mobile,
    required this.onClearFilters,
  });

  /// حالة الشاشة الحالية: البيانات والتحميل والخطأ والفلاتر.
  final ProblemsState state;

  /// هل العرض ضيق فتُعرض الصفوف كبطاقات مكدّسة بدل جدول؟
  final bool mobile;

  /// مسح البحث والفلتر، يُستخدم في حالة عدم وجود نتائج.
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    // محتوى البطاقة يتبدّل بحسب الحالة: تحميل، ثم خطأ، ثم فراغ،
    // ثم الجدول نفسه عند توفّر نتائج.
    final Widget content;
    if (state.loading) {
      content = const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (state.error != null) {
      content = _TableMessage(
        icon: Icons.cloud_off_rounded,
        title: 'في مشكلة في التحميل',
        detail: state.error!,
        actionLabel: 'حاول تاني',
        onAction: context.read<ProblemsCubit>().load,
      );
    } else if (state.visible.isEmpty) {
      content = _TableMessage(
        icon: Icons.search_off_rounded,
        title: 'مفيش نتائج دلوقتي',
        detail: 'جرّب تغيّر البحث أو امسح الفلاتر عشان تظهر مسائل أكتر.',
        actionLabel: 'مسح الفلاتر',
        onAction: onClearFilters,
      );
    } else if (mobile) {
      // على الهاتف: بطاقة مكدّسة لكل مسألة بدل أعمدة الجدول الضيقة.
      content = Column(
        children: [
          for (var i = 0; i < state.visible.length; i++) ...[
            if (i > 0) Divider(height: 1, color: context.borderColor),
            _ProblemCard(problem: state.visible[i]),
          ],
        ],
      );
    } else {
      // على الشاشات الواسعة: ترويسة أعمدة ثم صف لكل مسألة.
      content = Column(
        children: [
          const _TableHeader(),
          for (final problem in state.visible) ...[
            Divider(height: 1, color: context.borderColor),
            _ProblemRow(problem: problem),
          ],
        ],
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 16 : 22,
        vertical: mobile ? 8 : 14,
      ),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: content,
    );
  }
}

/// رسالة وسط بطاقة الجدول لحالتي الخطأ وعدم وجود نتائج، مع زر إجراء.
class _TableMessage extends StatelessWidget {
  const _TableMessage({
    required this.icon,
    required this.title,
    required this.detail,
    required this.actionLabel,
    required this.onAction,
  });

  /// أيقونة توضيحية فوق العنوان.
  final IconData icon;

  /// عنوان الرسالة الرئيسي.
  final String title;

  /// شرح قصير تحت العنوان يوضح ما يمكن فعله.
  final String detail;

  /// نص زر الإجراء (إعادة محاولة أو مسح فلاتر).
  final String actionLabel;

  /// ما يحدث عند ضغط زر الإجراء.
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        children: [
          Icon(icon, size: 42, color: context.subText),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          LimePillButton(label: actionLabel, onPressed: onAction),
        ],
      ),
    );
  }
}

/// ترويسة أعمدة الجدول: المسألة، الموضوع، الصعوبة، نسبة القبول، حالتك.
class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    // نص ترويسة واحد بلون ثانوي ووزن متوسط، يتكرر لكل عمود.
    Widget header(String label, int flex) => Expanded(
          flex: flex,
          child: Text(
            label,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        );

    // نسب مرونة الأعمدة نفسها المستخدمة في صفوف البيانات حتى تصطفّ.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          header('المسألة', 3),
          header('الموضوع', 2),
          header('الصعوبة', 2),
          header('نسبة القبول', 2),
          header('حالتك', 2),
          // عمود زري «الشرح» و«الكود» بلا عنوان في التصميم.
          const Expanded(flex: 3, child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

/// صف مسألة واحدة في الجدول الواسع، بأعمدته وزرّي الشرح والكود.
class _ProblemRow extends StatelessWidget {
  const _ProblemRow({required this.problem});

  /// بيانات المسألة التي يعرضها هذا الصف.
  final Problem problem;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          // اسم المسألة بخط عريض في أول عمود (اليمين في RTL).
          Expanded(
            flex: 3,
            child: Text(
              problem.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.ibmPlexSansArabic(
                color: context.text,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(flex: 2, child: _TopicTag(topic: problem.topic)),
          Expanded(flex: 2, child: _MonoText('${problem.rating}')),
          Expanded(flex: 2, child: _MonoText('${problem.acceptance}%')),
          Expanded(flex: 2, child: _StatusStamp(status: problem.status)),
          // زرا الانتقال: الشرح البصري ليموني، ومساحة الكود أبيض بحدود.
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _RowButton(
                  label: 'الشرح',
                  filled: true,
                  onPressed: () => context.go(AppRoutes.problemStatement),
                ),
                const SizedBox(width: 8),
                _RowButton(
                  label: 'الكود',
                  filled: false,
                  onPressed: () => context.go(AppRoutes.workspace),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// بطاقة مسألة مكدّسة لعرض الهاتف، بالبيانات نفسها وزرّي الانتقال.
class _ProblemCard extends StatelessWidget {
  const _ProblemCard({required this.problem});

  /// بيانات المسألة التي تعرضها هذه البطاقة.
  final Problem problem;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // سطر الاسم وحالة المستخدم في طرفيه.
          Row(
            children: [
              Expanded(
                child: Text(
                  problem.title,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _StatusStamp(status: problem.status),
            ],
          ),
          const SizedBox(height: 10),
          // سطر البيانات الوصفية: الموضوع والصعوبة ونسبة القبول.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _TopicTag(topic: problem.topic),
              _MonoText('${problem.rating}'),
              _MonoText('${problem.acceptance}% قبول'),
            ],
          ),
          const SizedBox(height: 12),
          // زرا الشرح والكود بعرض متساوٍ ليسهل لمسهما على الهاتف.
          Row(
            children: [
              Expanded(
                child: _RowButton(
                  label: 'الشرح',
                  filled: true,
                  onPressed: () => context.go(AppRoutes.problemStatement),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RowButton(
                  label: 'الكود',
                  filled: false,
                  onPressed: () => context.go(AppRoutes.workspace),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// وسم موضوع رمادي صغير على شكل كبسولة داخل صف المسألة.
class _TopicTag extends StatelessWidget {
  const _TopicTag({required this.topic});

  /// اسم الموضوع بالإنجليزية كما يظهر في الوسم.
  final String topic;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: context.surfaceAlt,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          topic,
          textDirection: TextDirection.ltr,
          style: GoogleFonts.ibmPlexSansArabic(
            color: context.subText,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// نص رقمي بخط أحادي المسافة (Mono) وباتجاه LTR، للصعوبة والقبول.
class _MonoText extends StatelessWidget {
  const _MonoText(this.value);

  /// النص الرقمي المراد عرضه كما هو.
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: context.text,
        fontFamily: 'monospace',
        fontSize: 14,
      ),
    );
  }
}

/// شارة حالة المستخدم مع المسألة بألوان Figma لكل حالة.
///
/// المقبولة ليمونية AC، والخاطئة وردية WA، ومتجاوزة الوقت صفراء TLE،
/// وغير المحاوَلة كلمة «لسه» رمادية دون خلفية ملوّنة.
class _StatusStamp extends StatelessWidget {
  const _StatusStamp({required this.status});

  /// حالة المستخدم التي تحدد نص الشارة ولونيها.
  final ProblemStatus status;

  @override
  Widget build(BuildContext context) {
    // غير المحاوَلة لا شارة لها في التصميم، فقط كلمة رمادية.
    if (status == ProblemStatus.notTried) {
      return Text(
        'لسه',
        textAlign: TextAlign.center,
        style: GoogleFonts.ibmPlexSansArabic(
          color: context.subText,
          fontSize: 13.5,
        ),
      );
    }
    // النص ولون الخلفية ولون الخط لكل حالة ملوّنة.
    final (label, background, foreground) = switch (status) {
      ProblemStatus.accepted => (
          'AC',
          AppColors.lime,
          AppColors.onLime,
        ),
      ProblemStatus.wrongAnswer => (
          'WA',
          const Color(0xFFFBE3E0),
          const Color(0xFFB3351F),
        ),
      ProblemStatus.timeLimit => (
          'TLE',
          const Color(0xFFF7EAD0),
          const Color(0xFF8A5F00),
        ),
      ProblemStatus.notTried => ('', Colors.transparent, Colors.transparent),
    };
    return Align(
      alignment: AlignmentDirectional.center,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          textDirection: TextDirection.ltr,
          style: TextStyle(
            color: foreground,
            fontFamily: 'monospace',
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// زر صغير داخل صف المسألة: ليموني ممتلئ للشرح، أو أبيض بحدود للكود.
class _RowButton extends StatelessWidget {
  const _RowButton({
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  /// نص الزر: «الشرح» أو «الكود».
  final String label;

  /// هل الزر ممتلئ بالليموني (الشرح) أم أبيض بحدود (الكود)؟
  final bool filled;

  /// وجهة الانتقال عند الضغط.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // الشكل والحشوة والخط مشتركة، ويختلف اللون بحسب نوع الزر فقط.
    final style = FilledButton.styleFrom(
      backgroundColor: filled ? AppColors.lime : context.card,
      foregroundColor: filled ? AppColors.onLime : context.text,
      shape: StadiumBorder(
        side: filled ? BorderSide.none : BorderSide(color: context.borderColor),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      textStyle: GoogleFonts.ibmPlexSansArabic(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
      ),
    );
    return FilledButton(
      onPressed: onPressed,
      style: style,
      child: Text(label),
    );
  }
}
