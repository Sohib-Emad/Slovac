import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Slovac logo mark: the letter S drawn as a race track between a
/// lavender start node and a lime finish node.
class SlovacLogo extends StatelessWidget {
  const SlovacLogo({
    super.key,
    this.size = 40,
    this.onDark = false,
    this.withWordmark = false,
  });

  final double size;
  final bool onDark;
  final bool withWordmark;

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _STrackPainter(
          trackColor: onDark ? Colors.white : AppColors.ink,
        ),
      ),
    );
    if (!withWordmark) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 10),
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

class _STrackPainter extends CustomPainter {
  const _STrackPainter({required this.trackColor});

  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final start = Offset(w * 0.78, h * 0.14);
    final end = Offset(w * 0.22, h * 0.86);

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(w * 0.62, h * 0.02, w * 0.24, h * 0.06, w * 0.24, h * 0.28)
      ..cubicTo(w * 0.24, h * 0.46, w * 0.52, h * 0.48, w * 0.66, h * 0.56)
      ..cubicTo(w * 0.84, h * 0.66, w * 0.80, h * 0.92, w * 0.54, h * 0.94)
      ..cubicTo(w * 0.40, h * 0.95, w * 0.28, h * 0.91, end.dx, end.dy);

    canvas.drawPath(
      path,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.16
        ..strokeCap = StrokeCap.round,
    );

    void node(Offset center, Color fill) {
      canvas.drawCircle(center, w * 0.13, Paint()..color = Colors.white);
      canvas.drawCircle(center, w * 0.095, Paint()..color = fill);
    }

    node(start, AppColors.lavender);
    node(end, AppColors.lime);
  }

  @override
  bool shouldRepaint(_STrackPainter oldDelegate) =>
      oldDelegate.trackColor != trackColor;
}
