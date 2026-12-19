// زرّا Slovac الأساسيان على شكل كبسولة: أساسي ليموني وثانوي بإطار.
// استخدمهما بدل بناء أزرار جديدة في الشاشات حتى يظل الشكل موحّدًا.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Lime pill primary action. One per card/screen section.
/// زر الإجراء الأساسي بالليموني على شكل كبسولة.
/// يُفضَّل زر أساسي واحد فقط في كل بطاقة أو قسم حتى يظل الإجراء الأهم واضحًا.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expanded = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  // expanded يجعل الزر بعرض الحاوية كاملًا (مفيد في النماذج وعلى الموبايل)،
  // وبدونه يأخذ الزر عرض محتواه فقط.
  final bool expanded;
  // أثناء التحميل يتعطّل الزر ويظهر مؤشر دوران بدل النص حتى لا يُضغط مرتين.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      // تمرير null يعطّل الزر في فلاتر؛ نستغل ذلك أثناء التحميل.
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.onLime,
        // لون أبهت قليلًا عند التعطيل حتى يبدو الزر غير متاح دون أن يختفي.
        disabledBackgroundColor: AppColors.lime.withValues(alpha: 0.55),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      // المحتوى: مؤشر تحميل أثناء الانتظار، أو أيقونة اختيارية يليها نص الزر.
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.onLime,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(label),
              ],
            ),
    );
    // التمدّد اختياري كما شرحنا عند تعريف expanded أعلاه.
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Outlined pill secondary action.
/// زر إجراء ثانوي بإطار على شكل كبسولة، للخيارات الأقل أهمية بجانب الأساسي.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        // ألوانه تتبع الثيم (نص وإطار شبه شفاف) فيعمل في الوضعين الفاتح والداكن.
        foregroundColor: context.text,
        side: BorderSide(color: context.subText.withValues(alpha: 0.45)),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20),
            const SizedBox(width: 8),
          ],
          Text(label),
        ],
      ),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
