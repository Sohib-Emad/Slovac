// شاشة تحليل الأداء: تقرير موضوعات، مخطط زمني، سجل المحاولات وتوصيات قابلة للتنفيذ.
// جميع البيانات تأتي من AnalysisCubit خلف عقد المستودع، وتدعم الفلاتر الوضعين الفاتح والداكن.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../data/repositories/mock_analysis_repository.dart';
import '../../domain/entities/analysis_report.dart';
import '../cubit/analysis_cubit.dart';

/// ينشئ حالة التحليل عند فتح المسار، مع إبقاء عقد الراوتر كما هو.
class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) =>
            AnalysisCubit(repository: const MockAnalysisRepository()),
        child: const _AnalysisView(),
      );
}

class _AnalysisView extends StatelessWidget {
  const _AnalysisView();
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AnalysisCubit, AnalysisState>(
        builder: (context, state) => AppShell(
          activeRoute: AppRoutes.analysis,
          title: 'تحليل الأداء',
          subtitle: 'كل محاولة بتكشف نقطة قوة وفرصة جديدة للتطوّر.',
          meta: _PeriodFilter(
            selected: state.period,
            onChanged: context.read<AnalysisCubit>().setPeriod,
          ),
          child: state.loading && state.report == null
              ? const Padding(
                  padding: EdgeInsets.all(60),
                  child: Center(child: CircularProgressIndicator()),
                )
              : state.report == null
                  ? _ErrorPanel(
                      message: state.error ?? 'تعذر تحميل التقرير.',
                      onRetry: context.read<AnalysisCubit>().load,
                    )
                  : _ReportContent(report: state.report!, period: state.period),
        ),
      );
}

class _PeriodFilter extends StatelessWidget {
  const _PeriodFilter({required this.selected, required this.onChanged});
  final AnalysisPeriod selected;
  final ValueChanged<AnalysisPeriod> onChanged;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PeriodChip(
              label: 'أسبوع',
              value: AnalysisPeriod.week,
              selected: selected,
              onChanged: onChanged,
            ),
            _PeriodChip(
              label: 'شهر',
              value: AnalysisPeriod.month,
              selected: selected,
              onChanged: onChanged,
            ),
            _PeriodChip(
              label: 'الكل',
              value: AnalysisPeriod.all,
              selected: selected,
              onChanged: onChanged,
            ),
          ],
        ),
      );
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onChanged,
  });
  final String label;
  final AnalysisPeriod value, selected;
  final ValueChanged<AnalysisPeriod> onChanged;
  @override
  Widget build(BuildContext context) {
    final active = value == selected;
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: GoogleFonts.ibmPlexSansArabic(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : context.subText,
          ),
        ),
      ),
    );
  }
}

class _ReportContent extends StatelessWidget {
  const _ReportContent({required this.report, required this.period});
  final AnalysisReport report;
  final AnalysisPeriod period;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final narrow = box.maxWidth < 560;
          final medium = box.maxWidth < 920;
          final gap = narrow ? 9.0 : 14.0;
          final columns = narrow ? 2 : 4;
          final statWidth = (box.maxWidth - gap * (columns - 1)) / columns;
          final stats = <(String, String, Color)>[
            ('${report.problems}', 'مسألة في الفترة', AppColors.ink),
            ('${report.accuracy}٪', 'قبول من أول محاولة', AppColors.lime),
            (
              '${report.averageMinutes} د',
              'متوسط وقت الحل',
              AppColors.lavender
            ),
            (report.weakestTopic, 'أضعف موضوع', AppColors.ink),
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var i = 0; i < stats.length; i++)
                    SizedBox(
                      width: statWidth,
                      child: _StatCard(
                        value: stats[i].$1,
                        label: stats[i].$2,
                        accent: stats[i].$3,
                        compact: narrow,
                      ),
                    ),
                ],
              ),
              SizedBox(height: gap),
              if (medium) ...[
                _TrendCard(points: report.trend),
                SizedBox(height: gap),
                _TopicReport(
                  strengths: report.strengths,
                  weaknesses: report.weaknesses,
                ),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: _TrendCard(points: report.trend)),
                    SizedBox(width: gap),
                    Expanded(
                      flex: 4,
                      child: _TopicReport(
                        strengths: report.strengths,
                        weaknesses: report.weaknesses,
                      ),
                    ),
                  ],
                ),
              SizedBox(height: gap),
              if (medium) ...[
                _VerdictCard(counts: report.verdictCounts),
                SizedBox(height: gap),
                _RecommendationCard(),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: _VerdictCard(counts: report.verdictCounts),
                    ),
                    SizedBox(width: gap),
                    const Expanded(flex: 7, child: _RecommendationCard()),
                  ],
                ),
              SizedBox(height: gap),
              _AttemptsCard(attempts: report.attempts),
            ],
          );
        },
      );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.accent,
    required this.compact,
  });
  final String value, label;
  final Color accent;
  final bool compact;
  @override
  Widget build(BuildContext context) => BentoCard(
        padding: EdgeInsets.all(compact ? 13 : 19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(height: 7),
            FittedBox(
              alignment: AlignmentDirectional.centerStart,
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: GoogleFonts.cairo(
                  fontSize: compact ? 23 : 32,
                  height: 1.15,
                  fontWeight: FontWeight.w900,
                  color: context.text,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: compact ? 10 : 11,
                color: context.subText,
              ),
            ),
          ],
        ),
      );
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.points});
  final List<AnalysisPoint> points;
  @override
  Widget build(BuildContext context) => BentoCard(
        color: AppColors.ink,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تطور الأداء',
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'الدقة ترتفع ووقت الحل بالدقائق يتحسن',
              style: GoogleFonts.ibmPlexSansArabic(
                color: Colors.white60,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 170,
              child: CustomPaint(
                painter: _TrendPainter(points, context.isDark),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: const [
                _Legend(color: AppColors.lime, label: 'الدقة ٪'),
                _Legend(color: AppColors.lavender, label: 'وقت الحل بالدقائق'),
              ],
            ),
          ],
        ),
      );
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.points, this.dark);
  final List<AnalysisPoint> points;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    const left = 26.0, top = 12.0, bottom = 25.0, right = 8.0;
    final chart =
        Rect.fromLTRB(left, top, size.width - right, size.height - bottom);
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: .12)
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = chart.top + chart.height * i / 3;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), grid);
    }
    final accuracy = <Offset>[];
    final speed = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? chart.center.dx
          : chart.left + chart.width * i / (points.length - 1);
      accuracy.add(
        Offset(
          x,
          chart.bottom -
              chart.height * ((points[i].accuracy - 35) / 55).clamp(0, 1),
        ),
      );
      speed.add(
        Offset(
          x,
          chart.bottom -
              chart.height * ((60 - points[i].minutes) / 50).clamp(0, 1),
        ),
      );
    }
    _drawLine(canvas, accuracy, AppColors.lime);
    _drawLine(canvas, speed, AppColors.lavender);
    for (final p in accuracy) {
      canvas.drawCircle(p, 3.3, Paint()..color = AppColors.lime);
    }
    for (final p in speed) {
      canvas.drawCircle(p, 3.3, Paint()..color = AppColors.lavender);
    }
    final labels = points.length <= 5
        ? points
        : [points.first, points[points.length ~/ 2], points.last];
    for (var i = 0; i < labels.length; i++) {
      final x = labels.length == 1
          ? chart.center.dx
          : chart.left + chart.width * i / (labels.length - 1);
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i].label.replaceAll('أسبوع ', 'أ'),
          style: const TextStyle(color: Colors.white60, fontSize: 9),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, chart.bottom + 7));
    }
  }

  void _drawLine(Canvas canvas, List<Offset> points, Color color) {
    if (points.isEmpty) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) =>
      old.points != points || old.dark != dark;
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
        ],
      );
}

class _TopicReport extends StatelessWidget {
  const _TopicReport({required this.strengths, required this.weaknesses});
  final List<AnalysisTopic> strengths, weaknesses;
  @override
  Widget build(BuildContext context) => BentoCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'التقرير حسب الموضوع',
              style: GoogleFonts.cairo(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: context.text,
              ),
            ),
            const SizedBox(height: 10),
            _TopicGroup(
              title: 'قوي في',
              items: strengths,
              color: AppColors.lavenderDeep,
            ),
            const SizedBox(height: 8),
            _TopicGroup(
              title: 'محتاج شغل',
              items: weaknesses,
              color: AppColors.ink,
            ),
          ],
        ),
      );
}

class _TopicGroup extends StatelessWidget {
  const _TopicGroup({
    required this.title,
    required this.items,
    required this.color,
  });
  final String title;
  final List<AnalysisTopic> items;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: color == AppColors.ink
                  ? (context.isDark ? AppColors.limeDark : AppColors.ink)
                  : color,
            ),
          ),
          const SizedBox(height: 5),
          for (var i = 0; i < items.length; i++) ...[
            Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text(
                    '${items[i].score}',
                    textDirection: TextDirection.ltr,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: context.text,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: items[i].score / 100,
                      minHeight: 9,
                      color: color == AppColors.ink && context.isDark
                          ? AppColors.limeDark
                          : color,
                      backgroundColor: context.surfaceAlt,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 91,
                  child: Text(
                    items[i].name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    textDirection: TextDirection.ltr,
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontSize: 10,
                      color: context.text,
                    ),
                  ),
                ),
              ],
            ),
            if (i < items.length - 1) const SizedBox(height: 7),
          ],
        ],
      );
}

class _VerdictCard extends StatelessWidget {
  const _VerdictCard({required this.counts});
  final Map<String, int> counts;
  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    return BentoCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'توزيع النتائج',
            style: GoogleFonts.cairo(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: context.text,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 92,
                height: 92,
                child: CustomPaint(
                  painter: _VerdictPainter(counts, total),
                  child: Center(
                    child: Text(
                      '$total',
                      textDirection: TextDirection.ltr,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w900,
                        fontSize: 19,
                        color: context.text,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _VerdictRow(
                      label: 'مقبول AC',
                      count: counts['AC'] ?? 0,
                      color: AppColors.lime,
                    ),
                    const SizedBox(height: 8),
                    _VerdictRow(
                      label: 'خطأ WA',
                      count: counts['WA'] ?? 0,
                      color: AppColors.lavender,
                    ),
                    const SizedBox(height: 8),
                    _VerdictRow(
                      label: 'وقت TLE',
                      count: counts['TLE'] ?? 0,
                      color: AppColors.danger,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerdictPainter extends CustomPainter {
  _VerdictPainter(this.counts, this.total);
  final Map<String, int> counts;
  final int total;
  @override
  void paint(Canvas canvas, Size size) {
    final colors = {
      'AC': AppColors.lime,
      'WA': AppColors.lavender,
      'TLE': AppColors.danger,
    };
    final rect = Offset.zero & size;
    var start = -math.pi / 2;
    for (final key in ['AC', 'WA', 'TLE']) {
      final sweep = total == 0 ? 0.0 : 2 * math.pi * (counts[key] ?? 0) / total;
      canvas.drawArc(
        rect.deflate(5),
        start,
        sweep,
        false,
        Paint()
          ..color = colors[key]!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _VerdictPainter old) =>
      old.counts != counts || old.total != total;
}

class _VerdictRow extends StatelessWidget {
  const _VerdictRow({
    required this.label,
    required this.count,
    required this.color,
  });
  final String label;
  final int count;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 10,
                color: context.subText,
              ),
            ),
          ),
          Text(
            '$count',
            textDirection: TextDirection.ltr,
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: context.text,
            ),
          ),
        ],
      );
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard();
  @override
  Widget build(BuildContext context) => BentoCard(
        color: context.limePale,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_rounded, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'خطوة عملية جاية',
                    style: GoogleFonts.cairo(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: context.text,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'ابدأ بـ DP على الحالات الأساسية، وبعدها جرّب حالة الانتقال قبل كتابة الكود.',
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 11,
                color: context.text,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'مسائل مقترحة: لعبة الأرقام · أطول سلسلة · تقسيم الأوزان',
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: context.subText,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => context.go(AppRoutes.training),
                  icon: const Icon(Icons.calendar_month_rounded, size: 16),
                  label: const Text('ابدأ التدريب'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: Colors.white,
                    textStyle: GoogleFonts.ibmPlexSansArabic(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go(AppRoutes.problems),
                  icon: const Icon(Icons.code_rounded, size: 16),
                  label: const Text('كل المسائل'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.text,
                    side: BorderSide(color: context.borderColor),
                    textStyle: GoogleFonts.ibmPlexSansArabic(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}

class _AttemptsCard extends StatelessWidget {
  const _AttemptsCard({required this.attempts});
  final List<AnalysisAttempt> attempts;
  @override
  Widget build(BuildContext context) => BentoCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'آخر المحاولات',
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: context.text,
                    ),
                  ),
                ),
                Text(
                  '${attempts.length} محاولات',
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 10,
                    color: context.subText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (attempts.isEmpty)
              Text(
                'لا توجد محاولات في هذه الفترة.',
                style: GoogleFonts.ibmPlexSansArabic(color: context.subText),
              )
            else
              for (var i = 0; i < attempts.length; i++) ...[
                _AttemptRow(attempt: attempts[i]),
                if (i < attempts.length - 1)
                  Divider(height: 1, color: context.borderColor),
              ],
          ],
        ),
      );
}

class _AttemptRow extends StatelessWidget {
  const _AttemptRow({required this.attempt});
  final AnalysisAttempt attempt;
  @override
  Widget build(BuildContext context) {
    final color = attempt.verdict == 'AC'
        ? const Color(0xFF728E17)
        : attempt.verdict == 'WA'
            ? AppColors.danger
            : const Color(0xFF9B6A00);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 31,
            height: 31,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              attempt.verdict == 'AC'
                  ? Icons.check_rounded
                  : Icons.close_rounded,
              color: color,
              size: 17,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attempt.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: context.text,
                  ),
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      attempt.code,
                      textDirection: TextDirection.ltr,
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 9,
                        color: context.subText,
                      ),
                    ),
                    ...attempt.topics.map((topic) => _TopicPill(topic: topic)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  attempt.verdict,
                  textDirection: TextDirection.ltr,
                  style: GoogleFonts.cairo(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${attempt.minutes} د · ${attempt.submissions} محاولات',
                textAlign: TextAlign.end,
                style: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 9,
                  color: context.subText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopicPill extends StatelessWidget {
  const _TopicPill({required this.topic});
  final String topic;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: context.surfaceAlt,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          topic,
          textDirection: TextDirection.ltr,
          style: GoogleFonts.ibmPlexSansArabic(
            fontSize: 8,
            color: context.subText,
          ),
        ),
      );
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => BentoCard(
        child: Column(
          children: [
            Text(message),
            TextButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
          ],
        ),
      );
}
