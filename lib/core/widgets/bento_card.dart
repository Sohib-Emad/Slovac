// بطاقة Bento: السطح الأساسي الذي تُبنى عليه أغلب شاشات Slovac.

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// White bento card with large radius — the core Slovac surface.
/// بطاقة بيضاء بزوايا كبيرة على خلفية رمادية فاتحة — السطح الأساسي في Slovac.
/// ضع المحتوى بداخلها، ويمكن تخصيص اللون والحشوة ونصف قطر الزوايا عند الحاجة.
class BentoCard extends StatelessWidget {
  const BentoCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(28),
    this.radius = 28,
  });

  final Widget child;
  // لون اختياري؛ إن لم يُمرَّر تستخدم البطاقة لون السطح المناسب للوضع الحالي
  // (أبيض في الفاتح وداكن في الليلي) عبر context.card.
  final Color? color;
  // الحشوة والزوايا الافتراضيتان كبيرتان عمدًا (28) وهما جزء من بصمة التصميم،
  // فلا تغيّرهما في الشاشات إلا لسبب واضح.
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
