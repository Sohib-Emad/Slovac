// شاشة إعداد الحساب والخطة الأولى، متوافقة مع الهوية العربية RTL في Slovac.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/pill_badge.dart';
import '../../data/repositories/mock_onboarding_repository.dart';
import '../cubit/onboarding_cubit.dart';

/// تنشئ الـ Cubit مع تنفيذ المستودع التجريبي بنفس نمط شاشات المصادقة.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingCubit(const MockOnboardingRepository()),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final _handleController = TextEditingController();

  @override
  void dispose() {
    _handleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;
    final horizontalPadding = width < 640 ? 16.0 : 28.0;

    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == OnboardingStatus.success,
      listener: (context, state) => context.go(AppRoutes.dashboard),
      builder: (context, state) {
        final cubit = context.read<OnboardingCubit>();
        return Scaffold(
          backgroundColor: context.bg,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: width < 640 ? 20 : 32,
                  ),
                  children: [
                    _OnboardingHeader(step: state.step),
                    const SizedBox(height: 28),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: _stepContent(context, state, cubit),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 5,
                            child: _PlanPreview(state: state),
                          ),
                        ],
                      )
                    else ...[
                      _stepContent(context, state, cubit),
                      const SizedBox(height: 18),
                      _PlanPreview(state: state),
                    ],
                    if (state.message != null) ...[
                      const SizedBox(height: 16),
                      _InlineMessage(message: state.message!),
                    ],
                    const SizedBox(height: 24),
                    _StepActions(state: state, cubit: cubit),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'تقدر ترجع وتعدّل اختياراتك في أي وقت',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: context.subText,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // محتوى كل خطوة؛ تبقى خيارات المستخدم محفوظة في Cubit عند الرجوع.
  Widget _stepContent(
    BuildContext context,
    OnboardingState state,
    OnboardingCubit cubit,
  ) {
    switch (state.step) {
      case 0:
        return _LevelAndHandleStep(
          state: state,
          controller: _handleController,
          onLevelChanged: cubit.setLevel,
          onHandleChanged: cubit.setHandle,
        );
      case 1:
        return _TopicsAndHoursStep(state: state, cubit: cubit);
      default:
        return _ReviewStep(state: state);
    }
  }
}

// رأس الشاشة يعرض الهوية والعنوان ورقم الخطوة وشريط التقدم.
class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({required this.step});

  final int step;

  static const _stepNames = ['مستواك', 'خطة التدريب', 'مراجعة'];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.track_changes_rounded, size: 28),
            const SizedBox(width: 10),
            Text(
              'Slovac',
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const Spacer(),
            PillBadge(label: 'الخطوة ${step + 1} من 3'),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          'جهّز حسابك',
          textAlign: TextAlign.start,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: width < 640 ? 30 : 38,
                fontWeight: FontWeight.w900,
                color: context.text,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          'خطوة بسيطة وبعدها نرتّب لك أول خطة تدريب على مقاسك.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.subText,
              ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            for (var index = 0; index < 3; index++) ...[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: index <= step ? 1 : 0,
                    minHeight: 7,
                    backgroundColor:
                        context.isDark ? AppColors.codeBgDark : AppColors.panel,
                  ),
                ),
              ),
              if (index != 2) const SizedBox(width: 8),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var index = 0; index < 3; index++)
              Expanded(
                child: Text(
                  '0${index + 1}  ${_stepNames[index]}',
                  textAlign: TextAlign.start,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: index == step ? context.text : context.subText,
                        fontWeight:
                            index == step ? FontWeight.w800 : FontWeight.w500,
                      ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// الخطوة الأولى: مستوى المتدرّب واسم المستخدم.
class _LevelAndHandleStep extends StatelessWidget {
  const _LevelAndHandleStep({
    required this.state,
    required this.controller,
    required this.onLevelChanged,
    required this.onHandleChanged,
  });

  final OnboardingState state;
  final TextEditingController controller;
  final ValueChanged<String> onLevelChanged;
  final ValueChanged<String> onHandleChanged;

  static const _levels = [
    ('مبتدئ', 'لسه ببدأ', Icons.rocket_launch_outlined),
    ('متوسط', 'بحل مسائل بانتظام', Icons.bolt_rounded),
    ('متقدم', 'جاهز لتحديات أصعب', Icons.trending_up_rounded),
    ('جاهز للمسابقات', 'بتدرّب للمنافسة', Icons.emoji_events_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 420;
    return BentoCard(
      padding: EdgeInsets.all(compact ? 18 : 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(
            eyebrow: '١ — البداية',
            title: 'مستواك دلوقتي إيه؟',
            subtitle: 'اختار المستوى الأقرب ليك، ونظبط التحدي على أساسه.',
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final gap = 10.0;
              final cardWidth = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final level in _levels)
                    SizedBox(
                      width: cardWidth,
                      child: _LevelCard(
                        label: level.$1,
                        description: level.$2,
                        icon: level.$3,
                        selected: state.level == level.$1,
                        compact: compact,
                        onTap: () => onLevelChanged(level.$1),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            'اسم المستخدم على Codeforces',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextFormField(
              controller: controller,
              onChanged: onHandleChanged,
              textAlign: TextAlign.left,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                hintText: 'your_handle',
                prefixText: '@ ',
              ),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'اكتب الاسم من غير @ — هنستخدمه عشان نضبط مستوى المسائل.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.subText,
                ),
          ),
        ],
      ),
    );
  }
}

// بطاقة اختيار مستوى؛ لون التحديد مأخوذ من رموز الثيم.
class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.label,
    required this.description,
    required this.icon,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final String label;
  final String description;
  final IconData icon;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selectedColor = context.isDark ? AppColors.limeDark : AppColors.lime;
    return Material(
      color: selected
          ? selectedColor.withValues(alpha: context.isDark ? 0.18 : 0.27)
          : context.bg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(minHeight: 105),
          padding: EdgeInsets.all(compact ? 11 : 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? selectedColor : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? context.text : context.subText,
              ),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: context.subText,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// الخطوة الثانية: عدد ساعات التدريب واختيار الموضوعات.
class _TopicsAndHoursStep extends StatelessWidget {
  const _TopicsAndHoursStep({required this.state, required this.cubit});

  final OnboardingState state;
  final OnboardingCubit cubit;

  static const _topics = [
    'DP',
    'Graphs',
    'Greedy',
    'Math',
    'Strings',
    'Data Structures',
    'Binary Search',
    'Number Theory',
  ];

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionTitle(
            eyebrow: '٢ — وقتك واهتماماتك',
            title: 'خطة تناسب أسبوعك',
            subtitle: 'حدد وقتك والموضوعات اللي حابب تتمرن عليها.',
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  'ساعات التدريب في الأسبوع',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              PillBadge(label: '${state.weeklyHours} ساعات'),
            ],
          ),
          Slider(
            value: state.weeklyHours.toDouble(),
            min: 2,
            max: 20,
            divisions: 18,
            label: '${state.weeklyHours} ساعات',
            onChanged: (value) => cubit.setWeeklyHours(value.round()),
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text('ساعتين', style: Theme.of(context).textTheme.bodySmall),
              Text('٢٠ ساعة', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'اختار الموضوعات',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'ممكن تختار أكتر من موضوع.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.subText,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final topic in _topics)
                _TopicChip(
                  label: topic,
                  selected: state.topics.contains(topic),
                  onTap: () => cubit.toggleTopic(topic),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// شريحة الموضوع تُبقي أسماء الخوارزميات واضحة باتجاه LTR.
class _TopicChip extends StatelessWidget {
  const _TopicChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label, textDirection: TextDirection.ltr),
      selected: selected,
      onSelected: (_) => onTap(),
      checkmarkColor: AppColors.onLime,
      selectedColor: context.isDark ? AppColors.limeDark : AppColors.lime,
      backgroundColor: context.bg,
      side: BorderSide(
        color: selected
            ? Colors.transparent
            : context.subText.withValues(alpha: 0.2),
      ),
      labelStyle: TextStyle(
        color: selected ? AppColors.onLime : context.text,
        fontWeight: FontWeight.w700,
      ),
      shape: const StadiumBorder(),
    );
  }
}

// الخطوة الثالثة: مراجعة بيانات الحساب والخطة قبل إنشائها.
class _ReviewStep extends StatelessWidget {
  const _ReviewStep({required this.state});

  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionTitle(
            eyebrow: '٣ — جاهزين؟',
            title: 'دي خطتك الأولى',
            subtitle: 'راجع اختياراتك، وبعدها نبدأ أول أسبوع تدريب.',
          ),
          const SizedBox(height: 20),
          _ReviewLine(label: 'المستوى', value: state.level),
          _ReviewLine(
            label: 'الحساب',
            value: '@${state.handle.trim().replaceFirst(RegExp(r'^@'), '')}',
            ltr: true,
          ),
          _ReviewLine(
            label: 'الوقت الأسبوعي',
            value: '${state.weeklyHours} ساعات',
          ),
          const SizedBox(height: 12),
          Text(
            'الموضوعات',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: context.subText,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final topic in state.topics)
                PillBadge(label: topic, color: AppColors.lavender),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:
                  AppColors.lime.withValues(alpha: context.isDark ? 0.12 : 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'هنوز تقدر تعدّل أي اختيار من زر السابق.',
              textAlign: TextAlign.start,
            ),
          ),
        ],
      ),
    );
  }
}

// معاينة أولية للجدول الأسبوعي وتتحدث مباشرة مع اختيارات المستخدم.
class _PlanPreview extends StatelessWidget {
  const _PlanPreview({required this.state});

  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    final topics = state.topics.isEmpty
        ? ['DP', 'Graphs', 'Greedy', 'Math']
        : state.topics;
    const days = ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء'];
    return BentoCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'أول خطة ليك',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              const Icon(Icons.auto_awesome_rounded, color: AppColors.lavender),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '${state.weeklyHours} ساعات أسبوعيًا • ${state.level}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.subText,
                ),
          ),
          const SizedBox(height: 16),
          for (var index = 0; index < days.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                color: context.subText.withValues(alpha: 0.16),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 78,
                    child: Text(
                      days[index],
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: context.subText,
                          ),
                    ),
                  ),
                  Expanded(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        topics[index % topics.length],
                        textAlign: TextAlign.start,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ),
                  Text('${(state.weeklyHours / 4).ceil()} س'),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'جلسات قصيرة ومسائل متدرجة حسب مستواك.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.subText,
                ),
          ),
        ],
      ),
    );
  }
}

// أزرار التنقل السابقة والتالية، والبدء الذي ينشئ الخطة عبر المستودع.
class _StepActions extends StatelessWidget {
  const _StepActions({required this.state, required this.cubit});

  final OnboardingState state;
  final OnboardingCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (state.step > 0) ...[
          SecondaryButton(
            label: 'السابق',
            icon: Icons.arrow_forward_rounded,
            onPressed: state.isLoading ? null : cubit.previousStep,
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: state.step < 2
              ? PrimaryButton(
                  label: 'التالي',
                  icon: Icons.arrow_back_rounded,
                  expanded: true,
                  onPressed: cubit.nextStep,
                )
              : PrimaryButton(
                  label: 'ابدأ التدريب',
                  icon: Icons.rocket_launch_rounded,
                  expanded: true,
                  loading: state.isLoading,
                  onPressed: cubit.createPlan,
                ),
        ),
      ],
    );
  }
}

// عنوان فرعي يستخدمه محتوى الخطوات الثلاث.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: context.subText,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.subText,
              ),
        ),
      ],
    );
  }
}

// سطر تفاصيل واحد في ملخص المراجعة.
class _ReviewLine extends StatelessWidget {
  const _ReviewLine({
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.subText,
                  ),
            ),
          ),
          if (ltr)
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          else
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

// رسالة تحقق أو خطأ من المستودع بلون متوافق مع الوضعين.
class _InlineMessage extends StatelessWidget {
  const _InlineMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: TextStyle(color: color))),
        ],
      ),
    );
  }
}
