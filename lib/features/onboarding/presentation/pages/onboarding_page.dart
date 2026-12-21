// Account-setup screen, implemented from the Figma frame "07 Onboarding — Haneen".
//
// Layout as in the frame: the shared app scaffold with the "Training" item active
// in the sidebar, then a four-step indicator, and a row with the handle-and-hours card
// on the right and the wider level card on the left, and below, a wide black card with the first
// plan and a "Start the plan" button. On narrow screens the cards stack vertically.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../data/repositories/supabase_onboarding_repository.dart';
import '../cubit/onboarding_cubit.dart';

/// Setup screen entry point: creates the Cubit with the Supabase repository.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        // Prefill the handle from the profile right away.
        create: (_) => OnboardingCubit(const SupabaseOnboardingRepository())
          ..loadSavedHandle(),
        child: const _OnboardingView(),
      );
}

/// Screen body: on successful plan creation it moves to the dashboard,
/// and rebuilds the cards with every change in the choices.
class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  /// Handle-field controller; prefilled from the profile when a
  /// handle is already saved, otherwise typed by the trainee.
  final _handleController = TextEditingController();

  @override
  void dispose() {
    _handleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingCubit, OnboardingState>(
      // Navigation happens once, at the moment plan creation succeeds;
      // the listener also mirrors a prefilled handle into the field.
      listenWhen: (previous, current) =>
          (previous.status != current.status &&
              current.status == OnboardingStatus.success) ||
          previous.handle != current.handle,
      listener: (context, state) {
        if (_handleController.text != state.handle) {
          _handleController.value = TextEditingValue(
            text: state.handle,
            selection: TextSelection.collapsed(offset: state.handle.length),
          );
        }
        if (state.status == OnboardingStatus.success) {
          context.go(AppRoutes.dashboard);
        }
      },
      builder: (context, state) {
        return AppShell(
          // The frame highlights the "Training" item in the sidebar during setup.
          activeRoute: AppRoutes.training,
          title: 'إعداد حسابك',
          subtitle: 'ثلاث خطوات صغيرة، وبعدها أول خطة تدريب على مقاسك.',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 900;
              final handleCard = _HandleAndHoursCard(
                state: state,
                controller: _handleController,
              );
              final levelCard = _LevelCard(state: state);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _StartChoiceCard(),
                  const SizedBox(height: 24),
                  const _StepsIndicator(),
                  const SizedBox(height: 24),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: handleCard),
                        const SizedBox(width: 24),
                        Expanded(flex: 7, child: levelCard),
                      ],
                    )
                  else ...[
                    handleCard,
                    const SizedBox(height: 20),
                    levelCard,
                  ],
                  const SizedBox(height: 24),
                  const _FirstPlanCard(),
                  if (state.message != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      state.message!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// Four-step indicator at the top of the screen: the first active in lime
/// and the rest gray pills, from right to left as in the frame.
class _StepsIndicator extends StatelessWidget {
  const _StepsIndicator();

  static const _steps = ['١ مستواك', '٢ الهاندل', '٣ ساعاتك', '٤ أول خطة'];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < _steps.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            decoration: BoxDecoration(
              color: i == 0 ? AppColors.lime : context.card,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              _steps[i],
              style: TextStyle(
                color: i == 0 ? AppColors.onLime : context.subText,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }
}

/// Handle-and-training-hours card: a Codeforces username field
/// and a violet slider for weekly hours between 2 and 20.
class _HandleAndHoursCard extends StatelessWidget {
  const _HandleAndHoursCard({required this.state, required this.controller});

  final OnboardingState state;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'الهاندل على Codeforces',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          // The handle is always English text, so it is typed and displayed in LTR direction.
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: controller,
              onChanged: cubit.setHandle,
              decoration: InputDecoration(
                hintText: 'your_handle',
                filled: true,
                fillColor: context.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'ساعات التدريب أسبوعيًا',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '${state.weeklyHours}h',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.lavenderDeep,
              thumbColor: AppColors.lavenderDeep,
              inactiveTrackColor: context.borderColor,
            ),
            child: Slider(
              value: state.weeklyHours.toDouble(),
              min: 2,
              max: 20,
              divisions: 18,
              onChanged: (value) => cubit.setWeeklyHours(value.round()),
            ),
          ),
          // Slider ends as in the frame: 2h on the right and 20h on the left.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('2h', style: TextStyle(color: context.subText)),
              Text('20h', style: TextStyle(color: context.subText)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Level-selection card: three options, with the chosen one highlighted in lime.
class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.state});

  final OnboardingState state;

  /// Level options and the description of each, exactly as in the frame.
  static const _levels = [
    ('مبتدئ', 'لسه بتعلم الأساسيات'),
    ('متوسط', 'بحل مسائل 1200-1600'),
    ('متقدم', 'بنافس في ICPC فعليًا'),
  ];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'مستواك الحالي؟',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final options = [
                for (final (level, description) in _levels)
                  _LevelOption(
                    level: level,
                    description: description,
                    selected: state.level == level,
                    onTap: () => cubit.setLevel(level),
                  ),
              ];
              if (constraints.maxWidth <= 560) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < options.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      options[i],
                    ],
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < options.length; i++) ...[
                    if (i > 0) const SizedBox(width: 14),
                    Expanded(child: options[i]),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// One tappable level option: the name and its description, lime when selected.
class _LevelOption extends StatelessWidget {
  const _LevelOption({
    required this.level,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final String level;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.lime : context.bg,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                level,
                style: TextStyle(
                  color: selected ? AppColors.onLime : context.text,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: TextStyle(
                  color: selected
                      ? AppColors.onLime.withValues(alpha: 0.75)
                      : context.subText,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The wide black card with the first plan: three weeks and the lime "Start the plan" button
/// at the opposite end as in the frame.
class _FirstPlanCard extends StatelessWidget {
  const _FirstPlanCard();

  /// Plan-week lines exactly as they appear in the frame.
  static const _weeks = [
    'أسبوع 1: أساسيات DP بالشرح البصري — 6 مسائل',
    'أسبوع 2: Graphs و BFS — 5 مسائل + سباق شبح',
    'أسبوع 3: محاكاة مسابقة كاملة وتقرير أداء',
  ];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    final isLoading = context.select(
      (OnboardingCubit c) => c.state.isLoading,
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'أول خطة لك',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 14),
        for (final week in _weeks) ...[
          Text(
            week,
            style: const TextStyle(color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
    final button = FilledButton(
      // While the plan is being created the button is disabled so the request is not sent twice.
      onPressed: isLoading ? null : cubit.createPlan,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.onLime,
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
      child: Text(isLoading ? 'جارٍ إنشاء الخطة...' : 'ابدأ الخطة'),
    );
    return BentoCard(
      color: AppColors.ink,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth <= 640) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [text, const SizedBox(height: 18), button],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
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

/// Choosing the path start according to the student's level before plan setup:
/// beginner from the basics, or choosing a topic from the map, or advanced
/// solving directly or reviewing quickly.
class _StartChoiceCard extends StatelessWidget {
  const _StartChoiceCard();

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      color: AppColors.ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'من أين تبدأ مسارك؟',
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'مسار بصري متدرج من أساسيات البرمجة إلى مسائل ICPC. '
            'اختر مستواك، وتخطَّ ما أتقنته.',
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white70,
              fontSize: 14.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(
                onPressed: () =>
                    context.go('${AppRoutes.lesson}?slug=variables'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.lime,
                  foregroundColor: AppColors.ink,
                ),
                child: const Text('أنا مبتدئ: ابدأ من الأساسيات'),
              ),
              OutlinedButton(
                onPressed: () => context.go(AppRoutes.learning),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
                child: const Text('أعرف الأساسيات: اختر موضوعًا'),
              ),
              OutlinedButton(
                onPressed: () => context.go(AppRoutes.problems),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
                child: const Text('أنا متقدم: حل مباشرة أو مراجعة سريعة'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
