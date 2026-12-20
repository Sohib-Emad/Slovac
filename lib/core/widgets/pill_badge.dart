// A small pill-shaped badge for showing a category or status briefly.

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Small lime/lavender pill badge.
/// A small lime or lavender pill badge, such as showing a problem's
/// difficulty, its category, or a particular status.
class PillBadge extends StatelessWidget {
  const PillBadge({super.key, required this.label, this.color});

  final String label;
  // The default color is lime; lavender or another brand color can be passed.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color ?? AppColors.lime,
        // A huge radius (999) means fully rounded whatever the text length: a pill shape.
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        // Always dark text (onLime) because it sits on a light color in both modes.
        style: const TextStyle(
          color: AppColors.onLime,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
