// Bento card: the core surface most Slovac screens are built on.

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// White bento card with large radius — the core Slovac surface.
/// A white card with large corners on a light gray background — Slovac's core surface.
/// Put content inside it; color, padding, and corner radius can be customized when needed.
class BentoCard extends StatelessWidget {
  const BentoCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(22),
    this.radius = 24,
  });

  final Widget child;
  // Optional color; if not passed, the card uses the surface color for the current
  // mode (white in light, dark at night) via context.card.
  final Color? color;
  // Padding 22 and corners 24: a density that is lighter on the eye while keeping
  // the design signature, so do not change them in screens without a clear reason.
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
