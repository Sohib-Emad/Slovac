// Slovac logo: the letter S drawn as a race track between a start and an end point.
// Drawn in code with CustomPainter, so it stays sharp at any size with no image files.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Slovac logo mark: the letter S drawn as a race track between a
/// lavender start node and a lime finish node.
/// The Slovac logo mark: an S shaped as a race track between a lavender start
/// node and a lime end node, with the option to add the Slovac name beside it.
class SlovacLogo extends StatelessWidget {
  const SlovacLogo({
    super.key,
    this.size = 40,
    this.onDark = false,
    this.withWordmark = false,
  });

  final double size;
  // onDark is for dark backgrounds: the track and name become white instead of dark.
  final bool onDark;
  // withWordmark adds the written Slovac name beside the mark.
  final bool withWordmark;

  @override
  Widget build(BuildContext context) {
    // The mark alone is square; we build it first because it is used in both cases.
    final mark = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _STrackPainter(
          trackColor: onDark ? Colors.white : AppColors.ink,
        ),
      ),
    );
    // Without the name, return just the mark and finish here.
    if (!withWordmark) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 10),
        // The name is in Latin letters, so we force LTR so its order does not flip inside an RTL UI.
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            'Slovac',
            style: GoogleFonts.cairo(
              fontSize: size * 0.72,
              fontWeight: FontWeight.w900,
              height: 1,
              color: onDark ? Colors.white : context.text,
            ),
          ),
        ),
      ],
    );
  }
}

// Painter for the S track; coordinates are proportions of the size, so the logo works at any scale.
class _STrackPainter extends CustomPainter {
  const _STrackPainter({required this.trackColor});

  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // The start point is top-right and the end point bottom-left, as in the brand file.
    final start = Offset(w * 0.78, h * 0.14);
    final end = Offset(w * 0.22, h * 0.86);

    // The S path, made of four connected cubic Bezier curves from start to end.
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(w * 0.62, h * 0.02, w * 0.24, h * 0.06, w * 0.24, h * 0.28)
      ..cubicTo(w * 0.24, h * 0.46, w * 0.52, h * 0.48, w * 0.66, h * 0.56)
      ..cubicTo(w * 0.84, h * 0.66, w * 0.80, h * 0.92, w * 0.54, h * 0.94)
      ..cubicTo(w * 0.40, h * 0.95, w * 0.28, h * 0.91, end.dx, end.dy);

    // Draw the path as a thick line (16% of the width) with round caps so it looks like a race track.
    canvas.drawPath(
      path,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.16
        ..strokeCap = StrokeCap.round,
    );

    // A node on the track: a larger white circle behind a smaller colored circle,
    // so a white frame shows around it separating it from the line.
    void node(Offset center, Color fill) {
      canvas.drawCircle(center, w * 0.13, Paint()..color = Colors.white);
      canvas.drawCircle(center, w * 0.095, Paint()..color = fill);
    }

    // Start in lavender and end in lime — the two brand colors.
    node(start, AppColors.lavender);
    node(end, AppColors.lime);
  }

  @override
  // Repaint only when the track color changes, for performance.
  bool shouldRepaint(_STrackPainter oldDelegate) =>
      oldDelegate.trackColor != trackColor;
}
