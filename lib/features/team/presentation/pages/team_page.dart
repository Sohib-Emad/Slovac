// Team and coach screen, implemented from the Figma frame "09 Team — Haneen".
//
// Layout as in the frame: the shared app scaffold, then a row with a black card
// for inviting students on the right and a white card with the members table on the left, and below, a wide
// lime bar with a coach alert and a button to schedule the review session. On narrow
// screens the cards stack vertically in the same order.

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

/// Team screen entry point: creates the Cubit with the mock repository
/// and starts loading members as soon as the screen opens.
class TeamPage extends StatelessWidget {
  const TeamPage({super.key, this.repository});

  /// Data source; null means the real Supabase repository,
  /// and tests pass their mock repository here.
  final TeamRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => TeamCubit(
          repository: repository ?? const SupabaseTeamRepository(),
        )..load(),
        child: const _TeamView(),
      );
}

/// Screen body inside the shared app scaffold, with a bottom message bar
/// to confirm link copying and session scheduling.
class _TeamView extends StatelessWidget {
  const _TeamView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<TeamCubit, TeamState>(
      // The message appears once when it changes, not with every rebuild.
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
                // In RTL the first element appears on the right: the black invite card on the right
                // as in the frame, and the wider members table on the left.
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

/// Black student-invite card: the invite link, its copy button, and the privacy rule.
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
          // Dark field showing the invite link in lime and LTR direction.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF23241F),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                cubit.inviteLink ?? 'بنجهّز رابط الدعوة…',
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
            // The actual clipboard copy is here in the UI, and the Cubit confirms with a message.
            // Disabled until the real link (with the team code) is
            // known, so a codeless link is never copied or shared.
            onPressed: cubit.inviteLink == null
                ? null
                : () async {
                    await Clipboard.setData(
                      ClipboardData(text: cubit.inviteLink!),
                    );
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

/// White card with the team members table: student, plan, lagging in, last activity.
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

/// Row of the table's four column headings as in the frame.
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

/// One member row: avatar, name, and progress bar, then the percentage, the lagging-topic
/// pill, and last activity.
class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.student});

  final TeamStudent student;

  /// Progress-bar color according to the member's state as defined by the data.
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
          // Student column: avatar with the first letter, with the name and progress bar beside it.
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
          // Plan column: completion percentage as a clear number.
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
          // "Lagging in" column: a pill with the topic, or a dash when not lagging.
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
          // Last-activity column in short Arabic form.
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

/// The wide lime bar at the bottom of the screen: a coach alert and the session-scheduling button.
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
          // The black button at the opposite end from the text as in the frame.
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
