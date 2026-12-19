// صفحة مؤقتة (Placeholder) للشاشات التي لم تُبنَ بعد.
//
// تعرض اسم الشاشة واسم المسؤول عنها من الفريق، وزرًّا للعودة إلى
// صفحة الهبوط، حتى لا ينكسر أي مسار تنقّل أثناء تطوير الشاشات.
// عند جاهزية أي شاشة حقيقية يُستبدل مسارها في الراوتر بها مباشرة
// ولا تعود هذه الصفحة مستخدمة لذلك المسار.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/slo_mascot.dart';

/// صفحة «تحت البناء» بسيطة تحمل اسم الشاشة واسم صاحبها من الفريق.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title, required this.owner});

  /// اسم الشاشة المؤقتة كما يظهر للمستخدم (غالبًا بالإنجليزية).
  final String title;

  /// اسم عضو الفريق المسؤول عن بناء هذه الشاشة.
  final String owner;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // خلفية رمادية فاتحة من رموز الهوية، وتتبدل مع الوضع الداكن.
      backgroundColor: context.bg,
      body: Center(
        child: ConstrainedBox(
          // عرض أقصى مريح حتى لا يتمدد الكارت على الشاشات العريضة.
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: BentoCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // تميمة Slovac في أعلى الكارت.
                  const SloMascot(size: 100),
                  const SizedBox(height: 16),
                  // اسم الشاشة بخط Cairo العريض، وباتجاه لاتيني لأن
                  // أسماء الشاشات المؤقتة مكتوبة بالإنجليزية.
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      title,
                      style: GoogleFonts.cairo(
                        color: context.text,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'الشاشة دي لسه تحت البناء — مسؤول عنها $owner.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: context.subText,
                      fontSize: 16,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // العودة إلى صفحة الهبوط بدل ترك المستخدم في صفحة ميتة.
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
