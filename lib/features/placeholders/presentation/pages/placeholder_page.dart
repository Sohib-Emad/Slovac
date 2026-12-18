// لوحة التدريب تحافظ على واجهة الصفحة ومسار الراوتر الحاليين.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/slo_mascot.dart';
import '../../../dashboard/domain/entities/dashboard_snapshot.dart';
import '../../../dashboard/presentation/cubit/dashboard_cubit.dart';

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title, required this.owner});
  final String title, owner;
  @override
  Widget build(BuildContext context) {
    if (title != 'Dashboard') {
      return Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: BentoCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SloMascot(size: 100),
                    const SizedBox(height: 16),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'الشاشة دي لسه تحت البناء — مسؤول عنها $owner.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.subText),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'ارجع للرئيسية',
                      onPressed: () => context.go(AppRoutes.landing),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return BlocProvider(
      create: (_) => DashboardCubit(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) => AppShell(
          activeRoute: AppRoutes.dashboard,
          title: 'لوحة التدريب',
          subtitle: 'خطوة صغيرة كل يوم تصنع فرقًا كبيرًا.',
          child: state.loading
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(50),
                    child: CircularProgressIndicator(),
                  ),
                )
              : state.error != null
                  ? Column(
                      children: [
                        Text(state.error!),
                        TextButton(
                          onPressed: context.read<DashboardCubit>().load,
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    )
                  : _Content(data: state.snapshot!),
        ),
      );
}

class _Content extends StatelessWidget {
  const _Content({required this.data});
  final DashboardSnapshot data;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final narrow = c.maxWidth < 620, stack = c.maxWidth < 1000;
          final stats = <(String, String, IconData)>[
            ('${data.solved}', 'مسألة محلولة', Icons.task_alt_rounded),
            ('${data.accuracy}%', 'الدقة', Icons.gps_fixed_rounded),
            ('${data.fastestSeconds} ث', 'أسرع حل', Icons.bolt_rounded),
            ('${data.weeklyHours}', 'ساعة هذا الأسبوع', Icons.schedule_rounded),
          ];
          final cols = c.maxWidth < 460 ? 2 : 4,
              gap = 10.0,
              w = (c.maxWidth - gap * (cols - 1)) / cols;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final s in stats)
                    SizedBox(
                      width: w,
                      child: BentoCard(
                        padding: EdgeInsets.all(narrow ? 14 : 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(s.$3, color: context.subText, size: 18),
                            const SizedBox(height: 6),
                            FittedBox(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                s.$1,
                                textDirection: TextDirection.ltr,
                                style: GoogleFonts.cairo(
                                  fontSize: narrow ? 29 : 36,
                                  fontWeight: FontWeight.w900,
                                  color: context.text,
                                ),
                              ),
                            ),
                            Text(
                              s.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.ibmPlexSansArabic(
                                fontSize: 12,
                                color: context.subText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (stack) ...[
                _Progress(data: data),
                const SizedBox(height: 14),
                _Topics(items: data.topics),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _Progress(data: data)),
                    const SizedBox(width: 14),
                    Expanded(flex: 4, child: _Topics(items: data.topics)),
                  ],
                ),
              const SizedBox(height: 22),
              Text(
                'آخر المحاولات',
                style: GoogleFonts.cairo(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: context.text,
                ),
              ),
              const SizedBox(height: 10),
              BentoCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(
                  children: [
                    for (var i = 0; i < data.attempts.length; i++) ...[
                      _Attempt(item: data.attempts[i]),
                      if (i < data.attempts.length - 1)
                        Divider(height: 1, color: context.borderColor),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              BentoCard(
                color: context.isDark
                    ? AppColors.surfaceAltDark
                    : AppColors.limePale,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: context.text),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'مسألة مقترحة لك',
                            style: GoogleFonts.ibmPlexSansArabic(
                              fontSize: 12,
                              color: context.subText,
                            ),
                          ),
                          Text(
                            'مسارات في شبكة المدينة',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w800,
                              color: context.text,
                            ),
                          ),
                          Text(
                            'Graphs · متوسط · 25 دقيقة',
                            textDirection: TextDirection.ltr,
                            style: GoogleFonts.ibmPlexSansArabic(
                              fontSize: 11,
                              color: context.subText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filled(
                      onPressed: () => context.go(AppRoutes.problems),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.lime,
                        foregroundColor: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final x in <(String, IconData, String)>[
                    ('Problems', Icons.code, AppRoutes.problems),
                    ('Analysis', Icons.insights, AppRoutes.analysis),
                    ('Race', Icons.sports_motorsports, AppRoutes.race),
                    ('Training', Icons.calendar_month, AppRoutes.training),
                    ('Team', Icons.groups, AppRoutes.team),
                  ])
                    ActionChip(
                      avatar: Icon(x.$2, size: 16),
                      label: Text(x.$1),
                      onPressed: () => context.go(x.$3),
                      backgroundColor: context.card,
                      side: BorderSide.none,
                    ),
                  ActionChip(
                    avatar:
                        const Icon(Icons.bolt, size: 16, color: AppColors.ink),
                    label: const Text('سباق شبح جديد'),
                    onPressed: () => context.go(AppRoutes.race),
                    backgroundColor: AppColors.lime,
                    side: BorderSide.none,
                  ),
                ],
              ),
            ],
          );
        },
      );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.data});
  final DashboardSnapshot data;
  @override
  Widget build(BuildContext context) => BentoCard(
        color: AppColors.ink,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'رحلتك هذا الأسبوع',
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            Text(
              'تقدّم ثابت.. كمّل بنفس الإيقاع',
              style: GoogleFonts.ibmPlexSansArabic(
                color: Colors.white60,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 130,
              child: CustomPaint(painter: _Chart(data.activity)),
            ),
            const SizedBox(height: 7),
            const Row(
              children: [
                _Day('س'),
                _Day('ح'),
                _Day('ن'),
                _Day('ث'),
                _Day('ر'),
                _Day('خ'),
                _Day('ج'),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 104,
              child: Stack(
                children: [
                  Positioned(
                    right: 18,
                    top: 0,
                    child: _Bubble(
                      '${data.solved}',
                      'محلولة',
                      AppColors.lavender,
                      94,
                    ),
                  ),
                  Positioned(
                    left: 26,
                    top: 10,
                    child: _Bubble(
                      '${data.accuracy}%',
                      'قبول',
                      AppColors.lime,
                      78,
                    ),
                  ),
                  Positioned(
                    right: 90,
                    bottom: 0,
                    child: _Bubble(
                      '${data.weeklyHours}',
                      'ساعات',
                      AppColors.ink,
                      68,
                      border: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _Chart extends CustomPainter {
  _Chart(this.values);
  final List<double> values;
  @override
  void paint(Canvas c, Size s) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: .12)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = s.height * i / 4;
      c.drawLine(Offset(0, y), Offset(s.width, y), grid);
    }
    final dx = s.width / values.length, pts = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final h = values[i] * s.height * .75;
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(dx * i + dx * .22, s.height - h, dx * .56, h),
          const Radius.circular(12),
        ),
        Paint()..color = i == 2 ? AppColors.lime : AppColors.lavender,
      );
      pts.add(Offset(dx * i + dx / 2, s.height - h - 5));
    }
    final p = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final q in pts.skip(1)) {
      p.lineTo(q.dx, q.dy);
    }
    c.drawPath(
      p,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    for (var i = 0; i < pts.length; i++) {
      c.drawCircle(
        pts[i],
        3,
        Paint()..color = i == 2 ? AppColors.lime : Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Chart old) => old.values != values;
}

class _Day extends StatelessWidget {
  const _Day(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.ibmPlexSansArabic(
            color: Colors.white60,
            fontSize: 10,
          ),
        ),
      );
}

class _Bubble extends StatelessWidget {
  const _Bubble(
    this.value,
    this.label,
    this.color,
    this.size, {
    this.border = false,
  });
  final String value, label;
  final Color color;
  final double size;
  final bool border;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: border ? AppColors.ink : color,
          border:
              border ? Border.all(color: AppColors.lavender, width: 3) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              textDirection: TextDirection.ltr,
              style: GoogleFonts.cairo(
                color: border ? Colors.white : AppColors.ink,
                fontWeight: FontWeight.w900,
                fontSize: 17,
                height: 1,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.ibmPlexSansArabic(
                color: border ? Colors.white70 : AppColors.ink,
                fontSize: 8,
              ),
            ),
          ],
        ),
      );
}

class _Topics extends StatelessWidget {
  const _Topics({required this.items});
  final List<TopicProgress> items;
  @override
  Widget build(BuildContext context) => BentoCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تقدمك في الموضوعات',
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: context.text,
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < items.length; i++) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      items[i].name,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: context.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    ' ${items[i].percent}%',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: context.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: items[i].percent / 100,
                  minHeight: 11,
                  color: i.isEven ? AppColors.lavender : AppColors.lime,
                  backgroundColor: context.surfaceAlt,
                ),
              ),
              if (i < items.length - 1) const SizedBox(height: 14),
            ],
          ],
        ),
      );
}

class _Attempt extends StatelessWidget {
  const _Attempt({required this.item});
  final RecentAttempt item;
  @override
  Widget build(BuildContext context) {
    final ok = item.verdict == 'AC';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle : Icons.cancel,
            color: ok ? AppColors.lime : AppColors.danger,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${item.code} Â· ${item.topic}',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: 10, color: context.subText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.verdict,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: ok ? AppColors.lime : AppColors.danger,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                item.when,
                style: TextStyle(fontSize: 10, color: context.subText),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
