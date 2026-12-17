import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../data/repositories/mock_team_repository.dart';
import '../../domain/entities/team_student.dart';
import '../cubit/team_cubit.dart';

class TeamPage extends StatelessWidget {
  const TeamPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeamCubit(repository: const MockTeamRepository())..load(),
    child: const _TeamView(),
  );
}

class _TeamView extends StatelessWidget {
  const _TeamView();
  @override
  Widget build(BuildContext context) => BlocListener<TeamCubit, TeamState>(
    listenWhen: (before, after) => before.message != after.message && after.message != null,
    listener: (context, state) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message!))),
    child: BlocBuilder<TeamCubit, TeamState>(builder: (context, state) {
      final cubit = context.read<TeamCubit>();
      return AppShell(activeRoute: AppRoutes.team, title: 'الفريق', subtitle: 'تابع تقدم الطلاب واكتشف من يحتاج إلى دعم قبل التسليم.', child: LayoutBuilder(builder: (context, constraints) {
        final roster = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [Text('الطلاب', style: Theme.of(context).textTheme.titleLarge), const Spacer(), _Filter(label: 'الكل', selected: !state.lateOnly, onTap: () => cubit.showLateOnly(false)), const SizedBox(width: 8), _Filter(label: 'المتأخرين', selected: state.lateOnly, onTap: () => cubit.showLateOnly(true))]),
          const SizedBox(height: 16),
          if (state.loading) const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
          else if (state.error != null) Center(child: Text(state.error!))
          else if (state.visibleStudents.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('لا يوجد طلاب متأخرون الآن.')))
          else BentoCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Column(children: [const _StudentRow(header: true), for (final student in state.visibleStudents) _StudentRow(student: student)])),
          const SizedBox(height: 14),
          BentoCard(color: context.limePale, padding: const EdgeInsets.all(20), child: const Text('قاعدة الخصوصية: يرى المدرب التقدم والموضوعات المتأخرة فقط. يبقى الكود مقفولًا حتى يسلّم الطالب، وبعد التسليم يصبح متاحًا للمراجعة.', textAlign: TextAlign.right)),
        ]);
        final actions = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('فريق جديد', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 12),
          _ActionForm(label: 'اسم الفريق', hint: 'مثال: فريق الجامعة أ', button: 'أنشئ الفريق', onSubmit: cubit.createTeam),
          const SizedBox(height: 28), Text('دعوة طالب', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 12),
          _ActionForm(label: 'الهاندل أو الإيميل', hint: 'student_handle', button: 'ابعت الدعوة', onSubmit: cubit.inviteStudent),
        ]);
        if (constraints.maxWidth > 760) return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 2, child: roster), const SizedBox(width: 28), Expanded(child: actions)]);
        return Column(children: [roster, const SizedBox(height: 32), actions]);
      }));
    }),
  );
}

class _Filter extends StatelessWidget {
  const _Filter({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: selected ? AppColors.ink : context.card, borderRadius: BorderRadius.circular(999), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(999), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), child: Text(label, style: TextStyle(color: selected ? Colors.white : context.text, fontWeight: FontWeight.w700)))));
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({this.student, this.header = false});
  final TeamStudent? student;
  final bool header;
  @override
  Widget build(BuildContext context) {
    final s = student;
    final style = TextStyle(color: header ? context.subText : context.text, fontSize: header ? 12 : 13, fontWeight: header ? FontWeight.w700 : FontWeight.normal);
    return Container(padding: const EdgeInsets.symmetric(vertical: 13), decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.borderColor)),), child: Row(children: [
      Expanded(flex: 3, child: Text(header ? 'الطالب' : s!.name, textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
      Expanded(flex: 2, child: Directionality(textDirection: TextDirection.ltr, child: Text(header ? 'هذا الأسبوع' : '${s!.weeklyGoal} / ${s.solved}', textAlign: TextAlign.center, style: style))),
      Expanded(flex: 3, child: header ? Text('التقدم', textAlign: TextAlign.center, style: style) : Column(children: [ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: s!.progress, minHeight: 9, color: s.late ? AppColors.ink : AppColors.lavender, backgroundColor: context.borderColor)), const SizedBox(height: 4), Text('${(s!.progress * 100).round()}%', style: TextStyle(color: context.subText, fontSize: 11))])),
      Expanded(flex: 2, child: Text(header ? 'الموضوع' : s!.topic, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: s?.late == true ? AppColors.ink : const Color(0xFF719900), fontWeight: FontWeight.w700, fontSize: 12))),
      Expanded(flex: 2, child: Text(header ? 'الكود' : s!.late ? 'مقفل 🔒' : 'متاح بعد التسليم', textAlign: TextAlign.center, style: style)),
    ]));
  }
}

class _ActionForm extends StatefulWidget {
  const _ActionForm({required this.label, required this.hint, required this.button, required this.onSubmit});
  final String label, hint, button;
  final ValueChanged<String> onSubmit;
  @override
  State<_ActionForm> createState() => _ActionFormState();
}
class _ActionFormState extends State<_ActionForm> {
  final _controller = TextEditingController();
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Text(widget.label, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 8),
    TextField(controller: _controller, textAlign: TextAlign.right, decoration: InputDecoration(hintText: widget.hint, filled: true, fillColor: context.card, border: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: BorderSide.none))),
    const SizedBox(height: 10), Align(alignment: AlignmentDirectional.centerEnd, child: FilledButton(onPressed: () { widget.onSubmit(_controller.text); _controller.clear(); }, style: FilledButton.styleFrom(backgroundColor: AppColors.lime, foregroundColor: AppColors.onLime), child: Text(widget.button))),
  ]);
}
