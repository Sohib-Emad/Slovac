// =============================================================================
// صفحة «غير موجودة» (404) لمنصة Slovac
// -----------------------------------------------------------------------------
// تظهر عند فتح رابط أو مسار غير معروف. بدل رسالة خطأ جافة، يستقبل
// Slo المستخدم برقم 404 ضخم وزر واضح يعيده إلى الصفحة الرئيسية.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/slo_mascot.dart';

/// Page not found (404) with Slo.
/// صفحة الخطأ 404 بهوية Slovac.
///
/// تعرض التميمة Slo ورقم 404 ضخمًا ورسالة ودودة، وزرًا واحدًا
/// للعودة إلى صفحة الهبوط.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    // المحتوى كله في منتصف الشاشة عموديًا وأفقيًا، بحشوة تحميه من
    // الحواف على الشاشات الضيقة.
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Slo كبيرًا كوجه ودود للصفحة بدل أيقونة خطأ تقليدية.
              const SloMascot(size: 170),
              const SizedBox(height: 12),
              // الرقم 404 ضخم بخط Cairo، وباتجاه LTR صريح لأنه رقم
              // جدولي لا يجب أن يتأثر باتجاه الواجهة العربي.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '404',
                  style: GoogleFonts.cairo(
                    fontSize: 110,
                    fontWeight: FontWeight.w900,
                    height: 1,
                    color: context.text,
                  ),
                ),
              ),
              // رسالة خفيفة تشرح ما حدث دون مصطلحات تقنية مخيفة.
              Text(
                'الصفحة دي مش موجودة… سلو دّور عليها في كل حتة!',
                style: TextStyle(color: context.subText, fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              // الإجراء الوحيد في الصفحة: العودة للرئيسية مع استبدال
              // المسار الحالي (go) حتى لا يرجع المستخدم للرابط الخاطئ.
              PrimaryButton(
                label: 'ارجع للرئيسية',
                icon: Icons.home_rounded,
                onPressed: () => context.go(AppRoutes.landing),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
