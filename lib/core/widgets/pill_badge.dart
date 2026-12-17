// شارة صغيرة على شكل كبسولة لعرض تصنيف أو حالة باختصار.

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Small lime/lavender pill badge.
/// شارة صغيرة ليمونية أو لافندر على شكل كبسولة،
/// مثل عرض صعوبة مسألة أو تصنيفها أو حالة معيّنة.
class PillBadge extends StatelessWidget {
  const PillBadge({super.key, required this.label, this.color});

  final String label;
  // اللون الافتراضي ليموني، ويمكن تمرير اللافندر أو غيره من ألوان الهوية.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color ?? AppColors.lime,
        // نصف قطر ضخم (999) يعني استدارة كاملة مهما كان طول النص: شكل كبسولة.
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        // نص داكن دائمًا (onLime) لأنه يوضع فوق لون فاتح في الوضعين.
        style: const TextStyle(
          color: AppColors.onLime,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
