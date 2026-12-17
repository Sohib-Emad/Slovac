// مساحة كود تدريبية: محرر، عينات، تلميحات، وتشغيل وإرسال محليان تجريبيان.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/bento_card.dart';
import 'package:slovac/core/widgets/buttons.dart';
import 'package:slovac/core/widgets/pill_badge.dart';

import '../cubit/workspace_cubit.dart';

class WorkspacePage extends StatelessWidget {
  const WorkspacePage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(create: (_) => WorkspaceCubit(), child: const _WorkspaceView());
}

class _WorkspaceView extends StatelessWidget {
  const _WorkspaceView();
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 900;
    return Scaffold(backgroundColor: context.bg, body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1440), child: BlocBuilder<WorkspaceCubit, WorkspaceState>(builder: (context, state) {
      final cubit = context.read<WorkspaceCubit>();
      return ListView(padding: EdgeInsets.all(mobile ? 12 : 24), children: [
        Row(children: [IconButton(onPressed: () => context.go(AppRoutes.problemStatement), icon: const Icon(Icons.arrow_forward_rounded)), const Expanded(child: Text('مساحة الكود', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800))), const PillBadge(label: 'Problem 1024')]),
        const SizedBox(height: 12),
        BentoCard(padding: const EdgeInsets.all(16), child: Row(children: [const Icon(Icons.route_rounded), const SizedBox(width: 10), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('أقصر طريق للروبوت', style: TextStyle(fontWeight: FontWeight.w800)), Text('Graphs · BFS  •  متوسط') ])), TextButton(onPressed: () => context.go(AppRoutes.problemStatement), child: const Text('نص المسألة'))])),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, box) {
          final editor = _Editor(state: state, cubit: cubit);
          final tools = _Tools(state: state, cubit: cubit);
          if (box.maxWidth < 900) return Column(children: [editor, const SizedBox(height: 12), tools]);
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 7, child: editor), const SizedBox(width: 14), Expanded(flex: 4, child: tools)]);
        }),
      ]);
    })))));
  }
}

class _Editor extends StatefulWidget {
  const _Editor({required this.state, required this.cubit});
  final WorkspaceState state;
  final WorkspaceCubit cubit;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.state.code);
  }

  @override
  void didUpdateWidget(covariant _Editor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.language != widget.state.language && _controller.text != widget.state.code) {
      _controller.value = TextEditingValue(text: widget.state.code, selection: TextSelection.collapsed(offset: widget.state.code.length));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    BentoCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 10, children: [
        const Text('الحل', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      DropdownButton<CodeLanguage>(value: widget.state.language, underline: const SizedBox.shrink(), borderRadius: BorderRadius.circular(18), items: const [
          DropdownMenuItem(value: CodeLanguage.cpp17, child: Text('C++17')),
          DropdownMenuItem(value: CodeLanguage.cpp20, child: Text('C++20')),
          DropdownMenuItem(value: CodeLanguage.python, child: Text('Python 3')),
          DropdownMenuItem(value: CodeLanguage.java, child: Text('Java')),
        ], onChanged: (value) { if (value != null) widget.cubit.setLanguage(value); }),
      ]),
      const SizedBox(height: 10),
      Container(decoration: BoxDecoration(color: AppColors.codeBg, borderRadius: BorderRadius.circular(20)), padding: const EdgeInsets.all(14), child: Directionality(textDirection: TextDirection.ltr, child: TextField(
        controller: _controller,
        onChanged: widget.cubit.setCode,
        minLines: 18,
        maxLines: 24,
        keyboardType: TextInputType.multiline,
        style: const TextStyle(color: Color(0xFFE5E7EB), fontFamily: 'monospace', fontSize: 13, height: 1.55),
        decoration: const InputDecoration(filled: false, border: InputBorder.none, contentPadding: EdgeInsets.zero),
      ))),
      const SizedBox(height: 14),
      Wrap(spacing: 10, runSpacing: 10, children: [
        PrimaryButton(label: 'شغّل الأمثلة', icon: Icons.play_arrow_rounded, loading: widget.state.action == WorkspaceAction.running, onPressed: widget.state.action == WorkspaceAction.idle ? widget.cubit.run : null),
        SecondaryButton(label: widget.state.action == WorkspaceAction.submitting ? 'جارٍ الإرسال…' : 'إرسال الحل', icon: Icons.send_rounded, onPressed: widget.state.action == WorkspaceAction.idle ? widget.cubit.submit : null),
      ]),
    ])),
    const SizedBox(height: 12),
    _OutputPanel(state: widget.state, cubit: widget.cubit),
  ]);
}

class _OutputPanel extends StatelessWidget {
  const _OutputPanel({required this.state, required this.cubit});
  final WorkspaceState state;
  final WorkspaceCubit cubit;
  @override
  Widget build(BuildContext context) => BentoCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Row(children: [for (var i = 0; i < 3; i++) TextButton(onPressed: () => cubit.setTab(i), child: Text(['الناتج', 'إدخال مخصص', 'العينة'][i], style: TextStyle(fontWeight: state.activeTab == i ? FontWeight.w800 : FontWeight.w400))))]),
    if (state.activeTab == 1) TextField(onChanged: cubit.setInput, minLines: 2, maxLines: 5, textDirection: TextDirection.ltr, decoration: const InputDecoration(hintText: 'اكتب إدخالًا مخصصًا هنا', border: OutlineInputBorder()))
    else if (state.result == null) Text(state.activeTab == 2 ? 'جاهز لتشغيل العينة: 5 × 7، البداية S والهدف T.' : 'شغّل الأمثلة لمقارنة الناتج المتوقع بالناتج الفعلي.', style: TextStyle(color: context.subText))
    else Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(state.result!.accepted ? Icons.check_circle_rounded : Icons.error_rounded, color: state.result!.accepted ? Colors.green : AppColors.danger), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(state.result!.output, textDirection: TextDirection.ltr), Text('الوقت ${state.result!.time}  ·  الذاكرة ${state.result!.memory}', style: TextStyle(color: context.subText, fontSize: 12))]))]),
  ]));
}

class _Tools extends StatelessWidget {
  const _Tools({required this.state, required this.cubit});
  final WorkspaceState state;
  final WorkspaceCubit cubit;
  static const hints = [
    'ابدأ من الخلية S، وسجّل بعدها المسافة صفر.',
    'استخدم طابورًا لتزور أقرب الخلايا أولًا.',
    'احتفظ بأربع اتجاهات: أعلى، أسفل، يمين، شمال.',
    'علّم الخلية قبل إضافتها للطابور لتمنع تكرارها.',
  ];
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('تلميحات تدريجية', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)), const SizedBox(height: 6), Text('افتح تلميحًا واحدًا كل مرة وخليك ماشي بخطتك.', style: TextStyle(color: context.subText)), const SizedBox(height: 14),
      for (var i = 0; i < 4; i++) _HintRow(index: i, visible: i < state.hints, text: hints[i]),
      const SizedBox(height: 12), SecondaryButton(label: state.hints == 4 ? 'ظهرت كل التلميحات' : 'اظهر التلميح التالي', icon: Icons.lightbulb_outline_rounded, expanded: true, onPressed: state.hints < 4 ? cubit.revealHint : null),
    ])),
    const SizedBox(height: 12),
    BentoCard(color: AppColors.codeBg, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('حالة المحكّم', style: TextStyle(color: Color(0xFFECECEA), fontSize: 19, fontWeight: FontWeight.w800)), const SizedBox(height: 12), Row(children: [const Icon(Icons.circle, color: AppColors.lime, size: 12), const SizedBox(width: 8), Expanded(child: Text(state.action == WorkspaceAction.submitting ? 'جارٍ فحص الحل' : state.result == null ? 'جاهز لاستقبال الحل' : state.result!.accepted ? 'Accepted · 42 ms' : 'Wrong Answer', style: const TextStyle(color: Color(0xFFECECEA))))]), const SizedBox(height: 10), const LinearProgressIndicator(value: .72)])),
    const SizedBox(height: 12),
    BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('تذكير سريع', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)), const SizedBox(height: 8), Text('الزمن O(N × M) والذاكرة O(N × M). استخدم BFS لأن تكلفة كل حركة واحدة.', style: TextStyle(color: context.subText))])),
  ]);
}

class _HintRow extends StatelessWidget {
  const _HintRow({required this.index, required this.visible, required this.text});
  final int index;
  final bool visible;
  final String text;
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: context.bg, borderRadius: BorderRadius.circular(15)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(width: 10), Expanded(child: Text(visible ? text : 'افتح التلميح السابق للكشف عن الخطوة التالية', style: TextStyle(color: visible ? context.text : context.subText)))]));
}
