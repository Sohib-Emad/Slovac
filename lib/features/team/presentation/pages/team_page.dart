// شاشة الفريق والكوتش، منفَّذة على فريم Figma «09 Team — Haneen».
//
// التخطيط كما في الفريم: هيكل التطبيق المشترك، ثم صف فيه كارت أسود
// لدعوة الطلاب يمينًا وكارت أبيض بجدول الأعضاء يسارًا، وأسفلًا شريط
// ليموني عريض بتنبيه للكوتش وزر جدولة جلسة المراجعة. على الشاشات
// الضيقة تترتب الكروت عموديًا بنفس الترتيب.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../data/repositories/supabase_team_repository.dart';
import '../../domain/entities/team_student.dart';
import '../cubit/team_cubit.dart';
import '../../domain/repositories/team_repository.dart';

/// نقطة دخول شاشة الفريق: تنشئ الـ Cubit بالمستودع التجريبي
/// وتبدأ تحميل الأعضاء فور فتح الشاشة.
class TeamPage extends StatelessWidget {
  const TeamPage({super.key, this.repository});

  /// مصدر البيانات؛ null يعني مستودع Supabase الحقيقي،
  /// والتيستات تمرّر مستودعها التجريبي هنا.
  final TeamRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => TeamCubit(
          repository: repository ?? const SupabaseTeamRepository(),
        )..load(),
        child: const _TeamView(),
      );
}

/// جسم الشاشة داخل هيكل التطبيق المشترك، مع شريط رسائل سفلي
/// لتأكيد نسخ الرابط وجدولة الجلسة.
class _TeamView extends StatelessWidget {
  const _TeamView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<TeamCubit, TeamState>(
      // الرسالة تظهر مرة واحدة عند تغيّرها، لا مع كل إعادة بناء.
      listenWhen: (before, after) =>
          before.message != after.message && after.message != null,
      listener: (context, state) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message!)),
      ),
      child: AppShell(
        activeRoute: AppRoutes.team,
        title: 'أنت هنا: فريقك والكوتش',
        subtitle:
            'الكوتش بيشوف مين متأخر في إيه وخطوته التالية في الأسفل — من غير ما يشوف الكود قبل التسليم.',
        child: BlocBuilder<TeamCubit, TeamState>(
          builder: (context, state) {
            if (state.loading && state.students.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(64),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (state.error != null && state.students.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(48),
                child: Center(child: Text(state.error!)),
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                final invite = const _InviteCard();
                final table = _MembersTable(students: state.students);
                final alert = const _CoachAlert();
                if (constraints.maxWidth <= 900) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      invite,
                      const SizedBox(height: 20),
                      table,
                      const SizedBox(height: 20),
                      alert,
                    ],
                  );
                }
                // في RTL أول عنصر يظهر يمينًا: كارت الدعوة الأسود يمينًا
                // كما في الفريم، وجدول الأعضاء الأوسع يسارًا.
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: invite),
                        const SizedBox(width: 24),
                        Expanded(flex: 7, child: table),
                      ],
                    ),
                    const SizedBox(height: 24),
                    alert,
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// الكارت الأسود لدعوة الطلاب: رابط الدعوة وزر نسخه وقاعدة الخصوصية.
class _InviteCard extends StatelessWidget {
  const _InviteCard();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TeamCubit>();
    return BentoCard(
      color: AppColors.ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'ادعُ طلابك',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'رابط دعوة واحد للفريق كله، وكل طالب يبدأ بإعداد مستواه وساعاته.',
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 20),
          // حقل داكن يعرض رابط الدعوة بالليموني واتجاه LTR.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF23241F),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                cubit.inviteLink,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.lime,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            // النسخ الفعلي للحافظة هنا في الواجهة، والـ Cubit يؤكد برسالة.
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: cubit.inviteLink));
              cubit.inviteLinkCopied();
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.lime,
              foregroundColor: AppColors.onLime,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              textStyle: GoogleFonts.ibmPlexSansArabic(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: const Text('انسخ الرابط'),
          ),
          const SizedBox(height: 26),
          const Text(
            'خصوصية الكود',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'الكوتش لا يرى كود أي طالب قبل التسليم النهائي.',
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
        ],
      ),
    );
  }
}

/// الكارت الأبيض بجدول أعضاء الفريق: الطالب، الخطة، متأخر في، آخر نشاط.
class _MembersTable extends StatelessWidget {
  const _MembersTable({required this.students});

  final List<TeamStudent> students;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        children: [
          const _HeaderRow(),
          for (final student in students) _StudentRow(student: student),
        ],
      ),
    );
  }
}

/// صف عناوين أعمدة الجدول الأربعة كما في الفريم.
class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: context.subText,
      fontSize: 13,
      fontWeight: FontWeight.w700,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.borderColor)),
      ),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text('الطالب', style: style)),
          Expanded(flex: 2, child: Text('الخطة', style: style)),
          Expanded(
            flex: 2,
            child: Text('متأخر في', textAlign: TextAlign.center, style: style),
          ),
          Expanded(
            flex: 2,
            child: Text('آخر نشاط', textAlign: TextAlign.center, style: style),
          ),
        ],
      ),
    );
  }
}

/// صف عضو واحد: أفاتار واسم وشريط تقدم، ثم النسبة وكبسولة الموضوع
/// المتأخر فيه وآخر نشاط.
class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.student});

  final TeamStudent student;

  /// لون شريط التقدم بحسب حالة العضو كما حددتها البيانات.
  Color get _barColor => switch (student.progressTone) {
        TeamProgressTone.lime => AppColors.lime,
        TeamProgressTone.lavender => AppColors.lavenderDeep,
        TeamProgressTone.amber => const Color(0xFFE8A33D),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.borderColor)),
      ),
      child: Row(
        children: [
          // عمود الطالب: أفاتار بالحرف الأول، والاسم وشريط التقدم بجانبه.
          Expanded(
            flex: 4,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: student.avatarColor,
                  child: Text(
                    student.name.characters.first,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        student.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: student.progress,
                          minHeight: 8,
                          color: _barColor,
                          backgroundColor: context.borderColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // عمود الخطة: نسبة الإنجاز رقمًا واضحًا.
          Expanded(
            flex: 2,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '${(student.progress * 100).round()}%',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          // عمود «متأخر في»: كبسولة بالموضوع أو شرطة عند عدم التأخر.
          Expanded(
            flex: 2,
            child: Center(
              child: student.lateTopic == null
                  ? Text('—', style: TextStyle(color: context.subText))
                  : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: context.bg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          student.lateTopic!,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          // عمود آخر نشاط بصيغة عربية قصيرة.
          Expanded(
            flex: 2,
            child: Text(
              student.lastActivity,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.subText),
            ),
          ),
        ],
      ),
    );
  }
}

/// الشريط الليموني العريض أسفل الشاشة: تنبيه للكوتش وزر جدولة الجلسة.
class _CoachAlert extends StatelessWidget {
  const _CoachAlert();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TeamCubit>();
    final lateCount = cubit.state.lateCount;
    return BentoCard(
      color: AppColors.lime,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final text = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'خطوة الكوتش التالية',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 4),
              Text(
                lateCount == 0
                    ? 'مفيش أعضاء متأخرين لحد دلوقتي — الخطوة الجاية: ادعُ عضوًا جديدًا برابط الدعوة أو ارفع مستوى السباقات.'
                    : '$lateCount من أعضاء الفريق متأخرين في موضوعات محتاجة مراجعة — جلسة مراجعة جماعية مقترحة.',
                style: const TextStyle(color: AppColors.ink, height: 1.5),
              ),
            ],
          );
          final button = FilledButton(
            onPressed: cubit.scheduleReviewSession,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              textStyle: GoogleFonts.ibmPlexSansArabic(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: const Text('جدول الجلسة'),
          );
          if (constraints.maxWidth <= 640) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [text, const SizedBox(height: 16), button],
            );
          }
          // الزر الأسود في الطرف المقابل للنص كما في الفريم.
          return Row(
            children: [
              Expanded(child: text),
              const SizedBox(width: 24),
              button,
            ],
          );
        },
      ),
    );
  }
}
