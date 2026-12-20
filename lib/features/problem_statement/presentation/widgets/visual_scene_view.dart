// Rendering engine for visual-explanation scenes: each scene simulates its own problem.
//
// The data comes from the database inside each explanation frame: the scene kind
// and the state of its elements at this moment (values, cursor, chosen, visited). This file
// only draws the state: a DP array with its cells and decisions, nodes and edges that the visit
// spreads through, a grid of cells filling with numbers with the path moving through it,
// time intervals chosen and rejected, a tree with its distances, letters with their pointers,
// two heaps for the median, a narrowing search range, a knapsack with its capacity table, and points being covered.
// There are no generic graphics or decorative bars here.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:slovac/core/theme/app_colors.dart';

import '../../domain/entities/problem_statement.dart';

/// Shows the current explanation frame's scene by its kind, with a summary bar below it.
class VisualSceneView extends StatelessWidget {
  /// Creates a viewer for one scene from the current frame's data.
  const VisualSceneView({super.key, required this.scene, this.compact = false});

  /// The scene to draw in its current state.
  final VisualScene scene;

  /// Compact mode for the code-workspace column: smaller padding and summary, with the scene itself complete.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final data = scene.data;
    final Widget body = switch (scene.kind) {
      'dp_array' => _DpArray(data: data),
      'graph' => _GraphScene(data: data),
      'intervals' => _Intervals(data: data),
      'grid' => _GridScene(data: data),
      'prefix' => _Prefix(data: data),
      'string' => _StringScene(data: data),
      'heaps' => _Heaps(data: data),
      'binary_search' => _BinarySearch(data: data),
      'knapsack' => _Knapsack(data: data),
      'cover' => _Cover(data: data),
      // Learning-path lesson scenes: cells with a pointer, variable boxes,
      // a stack and a queue, using the same scene engine and its animations.
      'array_cells' => _ArrayCells(data: data),
      'variables' => _Variables(data: data),
      'stack' => _StackScene(data: data),
      'queue' => _QueueScene(data: data),
      _ => const SizedBox(height: 120),
    };
    final note = (data['note'] ?? data['formula'] ?? '') as String;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The scene itself sits on a light surface so its colored elements stand out.
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 18,
            vertical: compact ? 10 : 16,
          ),
          decoration: BoxDecoration(
            color: context.surfaceAlt,
            borderRadius: BorderRadius.circular(22),
          ),
          child: body,
        ),
        if (note.isNotEmpty) ...[
          const SizedBox(height: 12),
          // A summary of the current moment: the equation or the partial result.
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.35),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Container(
              key: ValueKey(note),
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 12 : 18,
                vertical: compact ? 8 : 10,
              ),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                note,
                textAlign: TextAlign.center,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Colors.white,
                  fontSize: compact ? 13.5 : 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// Helpers for reading scene data from JSON safely.
List<dynamic> _list(Map<String, dynamic> d, String key) =>
    (d[key] as List?) ?? const [];
List<int> _ints(Map<String, dynamic> d, String key) =>
    [for (final v in _list(d, key)) (v as num).toInt()];
List<int?> _intsOrNull(Map<String, dynamic> d, String key) =>
    [for (final v in _list(d, key)) v == null ? null : (v as num).toInt()];
int _int(Map<String, dynamic> d, String key, [int fallback = -1]) =>
    (d[key] as num?)?.toInt() ?? fallback;
Map<String, dynamic> _map(Map<String, dynamic> d, String key) =>
    ((d[key] as Map?) ?? const {}).map((k, v) => MapEntry('$k', v));

/// A single value cell with animated color, the basis of most scenes.
class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    this.fill,
    this.textColor,
    this.borderColor,
    this.size = 54,
    this.dimmed = false,
  });

  final String label;
  final Color? fill;
  final Color? textColor;
  final Color? borderColor;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      // The cell highlighted with a thick border (the current one or the source) grows slightly,
      // so the eye's focus moves with the cursor from one frame to the next.
      scale: borderColor == null ? 1 : 1.14,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill ?? context.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor ?? context.borderColor,
            width: borderColor == null ? 1.2 : 3,
          ),
        ),
        child: AnimatedSwitcher(
          // The new value appears with a scale-up and fade inside its cell.
          duration: const Duration(milliseconds: 450),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: Text(
            label,
            key: ValueKey(label),
            style: GoogleFonts.cairo(
              color: dimmed ? context.subText : (textColor ?? context.text),
              fontSize: size * 0.34,
              fontWeight: FontWeight.w800,
              decoration: dimmed ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// A small title above a row of elements, such as "The array" or "The dp table".
class _RowLabel extends StatelessWidget {
  const _RowLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.ibmPlexSansArabic(
        color: context.subText,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// DP scene on an array: the values on top, the dp table below them, the cursor moving,
/// and the decision (take/skip) shown by coloring the cells.
class _DpArray extends StatelessWidget {
  const _DpArray({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final values = _ints(data, 'values');
    final dp = _intsOrNull(data, 'dp');
    final cursor = _int(data, 'cursor');
    final chosen = _ints(data, 'chosen').toSet();
    final rejected = _ints(data, 'rejected').toSet();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          const _RowLabel('a[i] — المصفوفة'),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < values.length; i++)
                Column(
                  children: [
                    // The cursor arrow above the current element only.
                    SizedBox(
                      height: 22,
                      child: i == cursor
                          ? const Icon(Icons.arrow_downward_rounded,
                              color: AppColors.lavenderDeep, size: 22)
                          : null,
                    ),
                    _Cell(
                      label: '${values[i]}',
                      fill: chosen.contains(i)
                          ? AppColors.lime
                          : (i == cursor ? AppColors.lavender : null),
                      borderColor: i == cursor ? AppColors.ink : null,
                      dimmed: rejected.contains(i),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      chosen.contains(i)
                          ? 'آخده ✓'
                          : (rejected.contains(i) ? 'أسيبه ✗' : ''),
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.subText,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 14),
          const _RowLabel('dp[i] — أفضل مجموع حتى هنا'),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < dp.length; i++)
                _Cell(
                  label: dp[i] == null ? '؟' : '${dp[i]}',
                  size: 48,
                  fill: dp[i] == null
                      ? null
                      : (i == cursor + 1 ? AppColors.lime : AppColors.limePale),
                  borderColor: i == cursor + 1 ? AppColors.ink : null,
                  dimmed: dp[i] == null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Graph or tree scene: nodes drawn at their positions with edges between them,
/// coloring spreading with the visit, and distances shown on the nodes.
class _GraphScene extends StatelessWidget {
  const _GraphScene({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final nodes = [
      for (final n in _list(data, 'nodes'))
        (n as Map).map((k, v) => MapEntry('$k', v)),
    ];
    final edges = [
      for (final e in _list(data, 'edges'))
        [for (final v in (e as List)) (v as num).toInt()],
    ];
    final component = _map(data, 'component');
    final distances = _map(data, 'distances');
    final current = _int(data, 'current', 0);
    final queue = _ints(data, 'queue');
    final hot = {
      for (final e in _list(data, 'hot_edges')) '${(e as List)[0]}-${e[1]}',
    };
    bool isHot(int a, int b) => hot.contains('$a-$b') || hot.contains('$b-$a');
    const palette = [
      AppColors.lime,
      AppColors.lavender,
      AppColors.ink,
      AppColors.lavenderDeep,
    ];
    return Column(
      children: [
        SizedBox(
          height: 250,
          child: LayoutBuilder(
            builder: (context, constraints) {
              Offset pos(Map<String, dynamic> n) => Offset(
                    (n['x'] as num).toDouble() * constraints.maxWidth,
                    (n['y'] as num).toDouble() * 250,
                  );
              final byId = {
                for (final n in nodes) (n['id'] as num).toInt(): n,
              };
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // The edges are actually drawn between the node positions.
                  CustomPaint(
                    size: Size(constraints.maxWidth, 250),
                    painter: _EdgePainter(
                      edges: [
                        for (final e in edges)
                          (
                            pos(byId[e[0]]!),
                            pos(byId[e[1]]!),
                            isHot(e[0], e[1]),
                          ),
                      ],
                      normalColor: context.subText.withValues(alpha: 0.55),
                    ),
                  ),
                  for (final n in nodes)
                    Positioned(
                      left: pos(n).dx - 27,
                      top: pos(n).dy - 27,
                      child: Column(
                        children: [
                          AnimatedScale(
                            scale:
                                (n['id'] as num).toInt() == current ? 1.22 : 1,
                            duration: const Duration(milliseconds: 550),
                            curve: Curves.easeOutCubic,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 550),
                              curve: Curves.easeOutCubic,
                              width: 54,
                              height: 54,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: component.containsKey('${n['id']}')
                                    ? palette[(component['${n['id']}'] as num)
                                            .toInt() %
                                        palette.length]
                                    : context.card,
                                border: Border.all(
                                  color: (n['id'] as num).toInt() == current
                                      ? AppColors.danger
                                      : context.borderColor,
                                  width: (n['id'] as num).toInt() == current
                                      ? 4
                                      : 1.5,
                                ),
                              ),
                              child: Text(
                                '${n['id']}',
                                style: GoogleFonts.cairo(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: component['${n['id']}'] == 2
                                      ? Colors.white
                                      : context.text,
                                ),
                              ),
                            ),
                          ),
                          if (distances.containsKey('${n['id']}'))
                            Container(
                              margin: const EdgeInsets.only(top: 2),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppColors.ink,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'd=${distances['${n['id']}']}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        if (queue.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            'طابور البحث: ${queue.join(' ← ')}',
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: context.subText,
            ),
          ),
        ],
      ],
    );
  }
}

/// Edge painter: normal edges gray and highlighted ones thick lime.
class _EdgePainter extends CustomPainter {
  const _EdgePainter({required this.edges, required this.normalColor});

  final List<(Offset, Offset, bool)> edges;
  final Color normalColor;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (a, b, hot) in edges) {
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = hot ? AppColors.lime : normalColor
          ..strokeWidth = hot ? 7 : 2.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.edges.toString() != edges.toString();
}

/// Time-interval scene: each activity is a bar on a time axis, the chosen one lime
/// and the rejected one faded and crossed out, with a vertical line at the end of the last choice.
class _Intervals extends StatelessWidget {
  const _Intervals({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final intervals = [
      for (final n in _list(data, 'intervals'))
        (n as Map).map((k, v) => MapEntry('$k', v)),
    ];
    final status = _map(data, 'status');
    final current = _int(data, 'current');
    final lastEnd = _int(data, 'last_end', 0);
    final maxTime = _int(data, 'max_time', 10);
    // Positioning as fractions of the container width, so no actual measurement is needed.
    double frac(int t) => t / maxTime;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: intervals.length * 38 + 30,
        child: Stack(
          children: [
            // The end line of the last chosen activity.
            if (lastEnd > 0)
              AnimatedAlign(
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                alignment: Alignment(-1 + 2 * frac(lastEnd), -1),
                child: Container(
                  width: 3,
                  height: intervals.length * 38.0,
                  color: AppColors.danger,
                ),
              ),
            for (var i = 0; i < intervals.length; i++)
              Positioned(
                top: i * 38.0,
                left: 0,
                right: 0,
                height: 30,
                child: Align(
                  alignment: Alignment(
                    -1 +
                        2 *
                            frac(((intervals[i]['start'] as num).toInt() +
                                    (intervals[i]['end'] as num).toInt()) ~/
                                2),
                    0,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: ((intervals[i]['end'] as num).toInt() -
                            (intervals[i]['start'] as num).toInt()) /
                        maxTime,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 550),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: status['$i'] == 'chosen'
                            ? AppColors.lime
                            : (status['$i'] == 'rejected'
                                ? context.bg
                                : AppColors.lavender),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: i == current
                              ? AppColors.ink
                              : context.borderColor,
                          width: i == current ? 3 : 1,
                        ),
                      ),
                      child: Text(
                        '${intervals[i]['name']} ${intervals[i]['start']}–${intervals[i]['end']}'
                        '${status['$i'] == 'chosen' ? ' ✓' : (status['$i'] == 'rejected' ? ' ✗' : '')}',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: status['$i'] == 'rejected'
                              ? context.subText
                              : context.text,
                          decoration: status['$i'] == 'rejected'
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // Time-axis numbers below the bars.
            for (var t = 0; t <= maxTime; t += 2)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Align(
                  alignment: Alignment(-1 + 2 * frac(t), 0),
                  child: Text(
                    '$t',
                    style: TextStyle(fontSize: 11, color: context.subText),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Grid-paths scene: drawn cells, the shaded path moving cell by cell,
/// and each cell showing the number of paths reaching it as it fills.
class _GridScene extends StatelessWidget {
  const _GridScene({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final values = [
      for (final row in _list(data, 'values'))
        [for (final v in (row as List)) v == null ? null : (v as num).toInt()],
    ];
    final current = _ints(data, 'current');
    final path = {
      for (final p in _list(data, 'path')) '${(p as List)[0]},${p[1]}',
    };
    final sources = {
      for (final p in _list(data, 'sources')) '${(p as List)[0]},${p[1]}',
    };
    final rows = values.length;
    final cols = rows == 0 ? 0 : values.first.length;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          for (var r = 0; r < rows; r++) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var c = 0; c < cols; c++) ...[
                  Column(
                    children: [
                      _Cell(
                        label: values[r][c] == null ? '·' : '${values[r][c]}',
                        size: 62,
                        fill: (r == current[0] && c == current[1])
                            ? AppColors.lavender
                            : (path.contains('$r,$c') ? AppColors.lime : null),
                        borderColor: (r == current[0] && c == current[1])
                            ? AppColors.ink
                            : (sources.contains('$r,$c')
                                ? AppColors.lavenderDeep
                                : null),
                        dimmed: values[r][c] == null,
                      ),
                      SizedBox(
                        height: 18,
                        child: Text(
                          r == 0 && c == 0
                              ? 'البداية'
                              : (r == rows - 1 && c == cols - 1
                                  ? 'النهاية 🏁'
                                  : (sources.contains('$r,$c')
                                      ? (r == current[0]
                                          ? 'من الشمال ←'
                                          : 'من فوق ↓')
                                      : '')),
                          style: GoogleFonts.ibmPlexSansArabic(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: context.subText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (c != cols - 1) const SizedBox(width: 10),
                ],
              ],
            ),
            if (r != rows - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// Prefix-sum scene: the array on top and its sums below, with the split line
/// shown at the position that achieves half the total.
class _Prefix extends StatelessWidget {
  const _Prefix({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final values = _ints(data, 'values');
    final prefixes = _intsOrNull(data, 'prefixes');
    final cursor = _int(data, 'cursor');
    final split = _int(data, 'split');
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          const _RowLabel('المصفوفة'),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              for (var i = 0; i < values.length; i++) ...[
                _Cell(
                  label: '${values[i]}',
                  fill: split >= 0
                      ? (i <= split ? AppColors.lime : AppColors.lavender)
                      : (i == cursor ? AppColors.lavender : null),
                  borderColor: i == cursor ? AppColors.ink : null,
                ),
                if (i == split)
                  Container(
                    width: 5,
                    height: 54,
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          const _RowLabel('المجموع التراكمي'),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              for (var i = 0; i < prefixes.length; i++)
                _Cell(
                  label: prefixes[i] == null ? '؟' : '${prefixes[i]}',
                  size: 48,
                  fill: i == split ? AppColors.lime : null,
                  borderColor: i == split ? AppColors.ink : null,
                  dimmed: prefixes[i] == null,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'الشمال = ${_int(data, 'left_sum', 0)}   |   اليمين = ${_int(data, 'right_sum', 0)}',
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: context.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// String scene: letters in cells, the i and j pointers moving, the pi table below them,
/// and matches shaded.
class _StringScene extends StatelessWidget {
  const _StringScene({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final text = (data['text'] as String?) ?? '';
    final pi = _intsOrNull(data, 'pi');
    final i = _int(data, 'i');
    final j = _int(data, 'j');
    final match = _ints(data, 'match').toSet();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              for (var k = 0; k < text.length; k++)
                Column(
                  children: [
                    SizedBox(
                      height: 20,
                      child: Text(
                        k == i ? 'i ↓' : (k == j ? 'j ↓' : ''),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.lavenderDeep,
                        ),
                      ),
                    ),
                    _Cell(
                      label: text[k],
                      fill: match.contains(k) ? AppColors.lime : null,
                      borderColor: k == i ? AppColors.ink : null,
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 14),
          const _RowLabel('pi[i] — أطول بادئة هي لاحقة أيضًا'),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              for (var k = 0; k < pi.length; k++)
                _Cell(
                  label: pi[k] == null ? '؟' : '${pi[k]}',
                  size: 48,
                  fill: k == i ? AppColors.limePale : null,
                  dimmed: pi[k] == null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Two-heaps median scene: the stream on top, the min-heap and max-heap in
/// two boxes, and the median large between them.
class _Heaps extends StatelessWidget {
  const _Heaps({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final stream = _ints(data, 'stream');
    final cursor = _int(data, 'cursor');
    final low = _ints(data, 'low');
    final high = _ints(data, 'high');
    final median = (data['median'] as String?) ?? '';
    Widget heapBox(String title, List<int> values, Color color) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            children: [
              _RowLabel(title),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var k = 0; k < values.length; k++)
                    _Cell(
                      label: '${values[k]}',
                      size: 46,
                      fill: k == 0 ? color : null,
                      borderColor: k == 0 ? AppColors.ink : null,
                    ),
                  if (values.isEmpty)
                    Text('فاضية', style: TextStyle(color: context.subText)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                values.isEmpty ? '' : 'القمة = ${values.first}',
                style: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: context.subText,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              for (var k = 0; k < stream.length; k++)
                _Cell(
                  label: '${stream[k]}',
                  size: 48,
                  fill: k == cursor ? AppColors.lavender : null,
                  borderColor: k == cursor ? AppColors.ink : null,
                  dimmed: k > cursor,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heapBox('الكومة الصغرى (النص الأصغر)', low, AppColors.lime),
            const SizedBox(width: 12),
            heapBox('الكومة الكبرى (النص الأكبر)', high, AppColors.lavender),
          ],
        ),
        if (median.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            'الوسيط الآن = $median',
            style: GoogleFonts.cairo(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: context.text,
            ),
          ),
        ],
      ],
    );
  }
}

/// Binary-search-on-the-answer scene: the tasks and their hours at the tried speed,
/// the range bar from lo to hi, and the mid marker moving as the range narrows.
class _BinarySearch extends StatelessWidget {
  const _BinarySearch({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final tasks = _ints(data, 'tasks');
    final hours = _ints(data, 'hours');
    final lo = _int(data, 'lo', 1);
    final hi = _int(data, 'hi', 11);
    final mid = _int(data, 'mid', 0);
    final total = _int(data, 'total', 0);
    final limit = _int(data, 'limit', 8);
    final ok = data['ok'] as bool?;
    return Column(
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var k = 0; k < tasks.length; k++)
                Column(
                  children: [
                    _Cell(label: '${tasks[k]}', size: 50),
                    const SizedBox(height: 4),
                    Text(
                      k < hours.length ? '${hours[k]} ساعة' : 'مهمة',
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.subText,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 8,
            children: [
              for (var v = 1; v <= 11; v++)
                Column(
                  children: [
                    SizedBox(
                      height: 18,
                      child: v == mid
                          ? const Text('mid ↓',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.lavenderDeep))
                          : null,
                    ),
                    _Cell(
                      label: '$v',
                      size: 40,
                      fill: v == mid
                          ? (ok == true
                              ? AppColors.lime
                              : (ok == false
                                  ? AppColors.danger
                                  : AppColors.lavender))
                          : (v >= lo && v <= hi ? AppColors.limePale : null),
                      textColor: v == mid && ok == false ? Colors.white : null,
                      borderColor: v == mid ? AppColors.ink : null,
                      dimmed: v < lo || v > hi,
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          mid == 0
              ? 'النطاق من $lo إلى $hi'
              : 'سرعة $mid ← $total ساعات (الحد $limit) ${ok == true ? '✓ تنفع' : '✗ ما تنفعش'} — النطاق الآن $lo..$hi',
          style: GoogleFonts.ibmPlexSansArabic(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: context.text,
          ),
        ),
      ],
    );
  }
}

/// Knapsack scene: item cards with their weight and value, and the dp table by capacity
/// filling item by item.
class _Knapsack extends StatelessWidget {
  const _Knapsack({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final n in _list(data, 'items'))
        (n as Map).map((k, v) => MapEntry('$k', v)),
    ];
    final dp = _ints(data, 'dp');
    final item = _int(data, 'item');
    final cursor = _int(data, 'cursor');
    final chosen = _ints(data, 'chosen').toSet();
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            for (var k = 0; k < items.length; k++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 550),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: chosen.contains(k)
                      ? AppColors.lime
                      : (k == item ? AppColors.lavender : context.card),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: k == item ? AppColors.ink : context.borderColor,
                    width: k == item ? 3 : 1.2,
                  ),
                ),
                child: Text(
                  'عنصر ${k + 1}\nوزن ${items[k]['w']} — قيمة ${items[k]['v']}'
                  '${chosen.contains(k) ? ' ✓' : ''}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: context.text,
                    height: 1.5,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const _RowLabel('dp[w] — أعلى قيمة عند كل سعة'),
        const SizedBox(height: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              for (var w = 0; w < dp.length; w++)
                Column(
                  children: [
                    _Cell(
                      label: '${dp[w]}',
                      size: 50,
                      fill: w == cursor
                          ? AppColors.lime
                          : (dp[w] > 0 ? AppColors.limePale : null),
                      borderColor: w == cursor ? AppColors.ink : null,
                    ),
                    const SizedBox(height: 4),
                    Text('w=$w',
                        style:
                            TextStyle(fontSize: 11.5, color: context.subText)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Point-covering scene: a number line with the points on it, the segments as bars above it covering
/// their range, and covered points colored.
class _Cover extends StatelessWidget {
  const _Cover({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final points = _ints(data, 'points');
    final segments = [
      for (final s in _list(data, 'segments'))
        [for (final v in (s as List)) (v as num).toInt()],
    ];
    final covered = _ints(data, 'covered').toSet();
    const maxX = 11;
    // Positioning as fractions of the width: each point and bar at its place on the line.
    double alignX(num v) => -1 + 2 * (v / maxX);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: 150,
        child: Stack(
          children: [
            // The segment bars above the line, each bar extending from its start to its end.
            for (var s = 0; s < segments.length; s++)
              Positioned(
                top: 18.0 + s * 8,
                left: 0,
                right: 0,
                height: 34,
                child: Align(
                  alignment: Alignment(
                      alignX((segments[s][0] + segments[s][1]) / 2), 0),
                  child: FractionallySizedBox(
                    widthFactor: (segments[s][1] - segments[s][0]) / maxX,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 550),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: s.isEven ? AppColors.lime : AppColors.lavender,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.ink, width: 2),
                      ),
                      child: Text(
                        'قطعة طولها 3: [${segments[s][0]} , ${segments[s][1]}]',
                        style: GoogleFonts.ibmPlexSansArabic(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: context.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // The number line itself.
            const Positioned(
              left: 0,
              right: 0,
              top: 92,
              child: Divider(height: 4, thickness: 4),
            ),
            for (var k = 0; k < points.length; k++) ...[
              Positioned(
                left: 0,
                right: 0,
                top: 79,
                child: Align(
                  alignment: Alignment(alignX(points[k]), 0),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 550),
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          covered.contains(k) ? AppColors.lime : context.card,
                      border: Border.all(color: AppColors.ink, width: 2),
                    ),
                    child: Text(
                      covered.contains(k) ? '✓' : '',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 112,
                child: Align(
                  alignment: Alignment(alignX(points[k]), 0),
                  child: Text(
                    '${points[k]}',
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: context.text,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cells-with-a-pointer scene for programming basics and sorting: values in a row, the pointer
/// standing on the current element, the highlighted one lime and the excluded one crossed out.
class _ArrayCells extends StatelessWidget {
  const _ArrayCells({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final values = _ints(data, 'values');
    final cursor = _int(data, 'cursor');
    final highlight = _ints(data, 'highlight').toSet();
    final dimmed = _ints(data, 'dimmed').toSet();
    final labels = [for (final v in _list(data, 'labels')) '$v'];
    return Directionality(
      // The row is read from the left, like the array order in code.
      textDirection: TextDirection.ltr,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          for (var i = 0; i < values.length; i++)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The pointer arrow slides above the current element.
                AnimatedOpacity(
                  opacity: i == cursor ? 1 : 0,
                  duration: const Duration(milliseconds: 450),
                  child: const Icon(Icons.arrow_downward_rounded,
                      color: AppColors.lavenderDeep, size: 22),
                ),
                _Cell(
                  label: '${values[i]}',
                  size: 62,
                  fill: highlight.contains(i)
                      ? AppColors.lime
                      : (i == cursor ? AppColors.lavender : null),
                  borderColor: i == cursor ? AppColors.ink : null,
                  dimmed: dimmed.contains(i),
                ),
                const SizedBox(height: 4),
                Text(
                  i < labels.length ? labels[i] : '$i',
                  style: GoogleFonts.cairo(
                    color: context.subText,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Variable and map boxes scene: the box name on top and its value large
/// inside it, with the value swapping with an animation at each execution line.
class _Variables extends StatelessWidget {
  const _Variables({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final boxes = [
      for (final b in _list(data, 'boxes')) _map({'b': b}, 'b'),
    ];
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 12,
      children: [
        for (final box in boxes)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${box['name']}',
                style: GoogleFonts.cairo(
                  color: context.subText,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 550),
                curve: Curves.easeOutCubic,
                width: 92,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.lavender,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.ink, width: 2.5),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Text(
                    '${box['value']}',
                    key: ValueKey('${box['value']}'),
                    style: GoogleFonts.cairo(
                      color: AppColors.ink,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Stack scene: elements piled up with the top highlighted in lime, so the
/// "last in, first out" rule is visible at a glance.
class _StackScene extends StatelessWidget {
  const _StackScene({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final items = [for (final v in _list(data, 'items')) '$v'];
    if (items.isEmpty) {
      return const SizedBox(
        height: 110,
        child: Center(child: _RowLabel('الكومة فارغة — ادفع أول عنصر')),
      );
    }
    return Column(
      children: [
        // The top first in the drawing, with each element below it older than it.
        for (var i = items.length - 1; i >= 0; i--)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  width: 170,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color:
                        i == items.length - 1 ? AppColors.lime : context.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: i == items.length - 1
                          ? AppColors.ink
                          : context.borderColor,
                      width: i == items.length - 1 ? 2.5 : 1.2,
                    ),
                  ),
                  child: Text(
                    items[i],
                    style: GoogleFonts.cairo(
                      color: context.text,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 64,
                  child: Text(
                    i == items.length - 1 ? '← الأعلى' : '',
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: context.subText,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Queue scene: a horizontal row with the front highlighted and the newcomer standing at the back,
/// so the "first in, first out" rule is visible.
class _QueueScene extends StatelessWidget {
  const _QueueScene({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final items = [for (final v in _list(data, 'items')) '$v'];
    if (items.isEmpty) {
      return const SizedBox(
        height: 110,
        child:
            Center(child: _RowLabel('الطابور فارغ — أول داخل سيقف في الأمام')),
      );
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          for (var i = 0; i < items.length; i++)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Cell(
                  label: items[i],
                  size: 62,
                  fill: i == 0 ? AppColors.lime : AppColors.lavender,
                  borderColor: i == 0 ? AppColors.ink : null,
                ),
                const SizedBox(height: 4),
                Text(
                  i == 0 ? 'الأمام' : (i == items.length - 1 ? 'الخلف' : ''),
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.subText,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
