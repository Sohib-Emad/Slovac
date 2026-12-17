import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Slo (سلو) — the friendly ghost racer mascot, drawn with CustomPainter
/// so it stays crisp and theme-aware without image assets.
class SloMascot extends StatelessWidget {
  const SloMascot({
    super.key,
    this.size = 120,
    this.bodyColor = AppColors.lime,
  });

  final double size;
  final Color bodyColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SloPainter(bodyColor: bodyColor)),
    );
  }
}

class _SloPainter extends CustomPainter {
  const _SloPainter({required this.bodyColor});

  final Color bodyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Paint()..color = bodyColor;
    final ink = Paint()..color = AppColors.ink;

    // Antenna with lavender node.
    canvas.drawLine(
      Offset(w * 0.52, h * 0.16),
      Offset(w * 0.64, h * 0.05),
      Paint()
        ..color = AppColors.ink
        ..strokeWidth = w * 0.035
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(w * 0.66, h * 0.05),
      w * 0.045,
      Paint()..color = AppColors.lavender,
    );

    // Ghost body: rounded dome with a wavy bottom.
    final path = Path()
      ..moveTo(w * 0.18, h * 0.82)
      ..lineTo(w * 0.18, h * 0.44)
      ..arcToPoint(
        Offset(w * 0.82, h * 0.44),
        radius: Radius.circular(w * 0.32),
      )
      ..lineTo(w * 0.82, h * 0.82)
      ..quadraticBezierTo(w * 0.74, h * 0.72, w * 0.66, h * 0.82)
      ..quadraticBezierTo(w * 0.58, h * 0.72, w * 0.50, h * 0.82)
      ..quadraticBezierTo(w * 0.42, h * 0.72, w * 0.34, h * 0.82)
      ..quadraticBezierTo(w * 0.26, h * 0.72, w * 0.18, h * 0.82)
      ..close();
    canvas.drawPath(path, body);

    // Arms.
    canvas.drawCircle(Offset(w * 0.14, h * 0.60), w * 0.07, body);
    canvas.drawCircle(Offset(w * 0.86, h * 0.56), w * 0.07, body);

    // Eyes + smile.
    canvas.drawCircle(Offset(w * 0.40, h * 0.46), w * 0.045, ink);
    canvas.drawCircle(Offset(w * 0.60, h * 0.46), w * 0.045, ink);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.52),
        width: w * 0.22,
        height: h * 0.16,
      ),
      0.3,
      2.5,
      false,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035
        ..strokeCap = StrokeCap.round,
    );

    // Code badge </> on the belly.
    canvas.drawCircle(Offset(w * 0.50, h * 0.70), w * 0.11, ink);
    final tp = TextPainter(
      text: TextSpan(
        text: '</>',
        style: TextStyle(
          color: AppColors.lime,
          fontSize: w * 0.11,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(w * 0.50 - tp.width / 2, h * 0.70 - tp.height / 2));

    // Feet.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.36, h * 0.90),
        width: w * 0.20,
        height: h * 0.07,
      ),
      ink,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.64, h * 0.90),
        width: w * 0.20,
        height: h * 0.07,
      ),
      ink,
    );
  }

  @override
  bool shouldRepaint(_SloPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor;
}
