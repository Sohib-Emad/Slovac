import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../data/repositories/mock_training_repository.dart';
import '../cubit/training_cubit.dart';

class TrainingPage extends StatelessWidget {
  const TrainingPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => TrainingCubit(repository: const MockTrainingRepository())..load(),
        child: const _TrainingView(),
      );
}

class _TrainingView extends StatelessWidget {
  const _TrainingView();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: BlocBuilder<TrainingCubit, TrainingState>(builder: (context, state) {
            final cubit = context.read<TrainingCubit>();
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      CircleAvatar(backgroundColor: AppColors.lavender, child: Text('S', style: TextStyle(color: context.text))),
                      const SizedBox(width: 12),
                      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('sohib_cf', style: TextStyle(fontWeight: FontWeight.w800)), Text('???????: ????? ? 1485', style: TextStyle(fontSize: 12))])),
                      Text('WEEK 07 / 12
GOAL: EOPC', textAlign: TextAlign.end, style: TextStyle(color: context.subText, fontSize: 12)),
                    ]),
                    const SizedBox(height: 24),
                    Text('??????? ??????', textAlign: TextAlign.right, style: Theme.of(context).textTheme.headlineMedium),
                    Text('??? ??? ??? ?????? ???????? ??????? ??? ???????? ????????.', textAlign: TextAlign.right, style: TextStyle(color: context.subText)),
                    const SizedBox(height: 28),
                    LayoutBuilder(builder: (context, constraints) {
                      final left = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        _SectionTitle('??? ????'),
                        const SizedBox(height: 12),
                        const Text('?????? ??????', textAlign: TextAlign.right),
                        const SizedBox(height: 8),
                        _ChoiceRow(values: const ['?????', '?????', '?????'], selected: state.level, onSelected: cubit.setLevel),
                        const SizedBox(height: 18),
                        Row(children: [Text('${state.weeklyHours}', style: const TextStyle(color: Color(0xFF719900), fontWeight: FontWeight.w800)), const Text(' ????? ??????? ?? ???????', textAlign: TextAlign.right)]),
                        Slider(value: state.weeklyHours.toDouble(), min: 2, max: 20, divisions: 18, onChanged: (v) => cubit.setWeeklyHours(v.round())),
                        const SizedBox(height: 8),
                        const Text('???? ???????', textAlign: TextAlign.right),
                        const SizedBox(height: 8),
                        _ChoiceRow(values: const ['3 ????', '4 ????', '5 ????', '6 ????'], selected: '${state.days} ????', onSelected: (v) => cubit.setDays(int.parse(v.substring(0, 1)))),
                        const SizedBox(height: 16),
                        FilledButton(onPressed: () {}, child: const Text('???? ?????')),
                        const SizedBox(height: 24),
                        _SectionTitle('???? ?????????'),
                        const SizedBox(height: 10),
                        BentoCard(padding: const EdgeInsets.all(16), child: state.loading ? const Center(child: CircularProgressIndicator()) : state.error != null ? Text(state.error!) : Column(children: [const _TableHeader(['?????', '??????', '?????', '?????']), ...state.sessions.map((s) => _TableRow([s.day, s.topic, '${s.minutes ~/ 60}.0 ?', '${s.problems}']))])),
                      ]);
                      final right = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        _SectionTitle('?????? ??????'),
                        const SizedBox(height: 12),
                        Text('??? ??? ???????? ???? ????? 5 ?????? ??? ?????? ??? ????? ????? 20 ?????. ?????? ?? ?????? ?? 25 ????? ???????.', textAlign: TextAlign.right, style: TextStyle(color: context.subText)),
                        const SizedBox(height: 14),
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [OutlinedButton(onPressed: () {}, child: const Text('?????')), const SizedBox(width: 8), FilledButton(onPressed: () {}, child: const Text('???? ????????')), const SizedBox(width: 12), const Text('25:00', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, fontFamily: 'monospace'))]),
                        Text('????????: 0 ?????', textAlign: TextAlign.center, style: TextStyle(color: context.subText)),
                        const SizedBox(height: 18),
                        BentoCard(padding: const EdgeInsets.all(16), child: Column(children: [const _TableHeader(['#', '???????', '???????', '??????']), ...state.problems.map((p) => _TableRow([p.code, p.title, '${p.rating}', '???']))])),
                      ]);
                      return constraints.maxWidth > 780 ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: left), const SizedBox(width: 28), Expanded(child: right)]) : Column(children: [left, const SizedBox(height: 32), right]);
                    }),
                    const SizedBox(height: 16),
                    Text('?????? ${state.weeklyHours} ???? ??? ${state.days} ???? ? ????? ${state.level}.', textAlign: TextAlign.right, style: TextStyle(color: context.subText)),
                  ]),
                ),
              ),
            );
          }),
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, textAlign: TextAlign.right, style: Theme.of(context).textTheme.titleLarge);
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({required this.values, required this.selected, required this.onSelected});
  final List<String> values;
  final String selected;
  final ValueChanged<String> onSelected;
  @override
  Widget build(BuildContext context) => BentoCard(padding: const EdgeInsets.all(4), radius: 999, child: Row(children: values.map((v) => Expanded(child: GestureDetector(onTap: () => onSelected(v), child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: v == selected ? context.text : Colors.transparent, borderRadius: BorderRadius.circular(999)), child: Text(v, textAlign: TextAlign.center, style: TextStyle(color: v == selected ? context.card : context.subText, fontWeight: FontWeight.w700)))))).toList()));
}

class _TableHeader extends StatelessWidget {
  const _TableHeader(this.cells);
  final List<String> cells;
  @override
  Widget build(BuildContext context) => _TableRow(cells, header: true);
}

class _TableRow extends StatelessWidget {
  const _TableRow(this.cells, {this.header = false});
  final List<String> cells;
  final bool header;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4), decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.borderColor))), child: Row(children: cells.map((cell) => Expanded(flex: cell.length > 8 ? 3 : 1, child: Text(cell, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: header ? 12 : 13, fontWeight: header ? FontWeight.w700 : FontWeight.normal, color: header ? context.subText : context.text)))).toList()));
}
