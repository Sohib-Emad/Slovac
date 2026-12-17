// =============================================================================
// صفحة مؤقتة (Placeholder) لشاشات أعضاء الفريق في Slovac
// -----------------------------------------------------------------------------
// بديل مؤقت عن الشاشات التي لم تُبنَ بعد، حتى يعمل التنقّل كاملًا من
// اليوم الأول ولا ينهار التطبيق عند فتح أي مسار. تعرض اسم الشاشة
// واسم المسؤول عنها، وسيستبدل كل عضو هذه الصفحة بشاشته الحقيقية على
// فرعه الخاص في GitHub.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/slo_mascot.dart';

/// Temporary stand-in for teammates' screens so navigation never crashes.
/// Each owner replaces their route's page on their own branch.
/// صفحة مؤقتة تحلّ محل شاشة لم تُبنَ بعد.
///
/// تُمرَّر لها [title] وهو اسم الشاشة، و[owner] وهو اسم العضو
/// المسؤول عن بنائها، فتظهر رسالة واضحة بدل شاشة فارغة أو خطأ.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    required this.owner,
  });

  /// اسم الشاشة المؤجّلة كما يظهر للمستخدم (غالبًا بالإنجليزية).
  final String title;
  /// اسم عضو الفريق المسؤول عن بناء هذه الشاشة.
  final String owner;

  @override
  Widget build(BuildContext context) {
    // بطاقة واحدة في المنتصف، بعرض أقصى 560 حتى لا تتمدد بشكل
    // مبالغ فيه على الشاشات الواسعة.
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: BentoCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Slo في أعلى البطاقة ليبقى الطابع ودودًا رغم أن
                  // الشاشة غير جاهزة بعد.
                  const SloMascot(size: 110),
                  const SizedBox(height: 16),
                  // اسم الشاشة باتجاه LTR لأنه غالبًا اسم إنجليزي،
                  // فلا تختلط محاذاته مع النص العربي حوله.
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // رسالة توضّح أن الشاشة قيد البناء وتسمّي المسؤول
                  // عنها، حتى يعرف الفريق لمن يوجّه أي سؤال عنها.
                  Text(
                    'الشاشة دي لسه بتتبني — مسؤول عنها $owner.',
                    style: TextStyle(color: context.subText, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // زر العودة للرئيسية حتى لا يعلق المستخدم في صفحة
                  // مؤقتة بلا مخرج.
                  PrimaryButton(
                    label: 'ارجع للرئيسية',
                    onPressed: () => context.go(AppRoutes.landing),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
