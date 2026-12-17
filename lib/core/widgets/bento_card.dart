import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// White bento card with large radius — the core Slovac surface.
class BentoCard extends StatelessWidget {
  const BentoCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(28),
    this.radius = 28,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.card,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
