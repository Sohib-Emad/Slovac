// =============================================================================
// شاشة البداية (Splash) لمنصة Slovac
// -----------------------------------------------------------------------------
// أول شاشة يراها المستخدم: مسرح أسود فيه شعار S على هيئة مسار سباق،
// والشبح Slo، وشارات VISUAL / CODE / RACE، وشريط تحميل متحرّك.
// بعد انتهاء المؤقّت تنتقل الشاشة تلقائيًا إلى صفحة الهبوط، ويمكن
// للمستخدم تخطّي الانتظار باللمس في أي مكان أو بزر «تخطي».
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/supabase/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/pill_badge.dart';
import '../../../../core/widgets/slo_mascot.dart';
import '../../../../core/widgets/slovac_logo.dart';

/// Main splash: black stage, S-track logo, Slo, loading bar,
/// then auto-navigate to Landing. Tap / button skips.
/// شاشة البداية السوداء بهوية Slovac.
///
/// تعرض الشعار وSlo وشريط التحميل، ثم تنتقل تلقائيًا إلى صفحة
/// الهبوط بعد نحو 2.4 ثانية، أو فورًا عند اللمس أو الضغط على «تخطي».
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.signedInOverride});

  /// حالة تسجيل دخول محقونة للتيستات فقط؛ null يعني الحالة الحقيقية.
  final bool? signedInOverride;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

// حالة الشاشة: مسؤولة عن حركة شريط التحميل ومؤقّت الانتقال التلقائي.
class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  // متحكّم حركة شريط التحميل: يتحرّك من 0 إلى 1 خلال 2200 مللي ثانية،
  // أي ينتهي قبل الانتقال بقليل حتى يرى المستخدم الشريط مكتملًا.
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  // مؤقّت الانتقال التلقائي؛ يُحفظ هنا حتى نتمكّن من إلغائه عند إغلاق
  // الشاشة مبكرًا فلا يحدث تنقّل بعد اختفائها.
  Timer? _timer;

  @override
  // عند ظهور الشاشة: نبدأ حركة الشريط، ونضبط الانتقال بعد 2400 مللي
  // ثانية (أطول من الحركة بـ 200 مللي ثانية لعرض نسبة 100% لحظة قصيرة).
  void initState() {
    super.initState();
    _progress.forward();
    _timer = Timer(const Duration(milliseconds: 2400), _goLanding);
  }

  // الانتقال إلى صفحة الهبوط مع استبدال الشاشة الحالية في مكدّس
  // التنقّل (go)، فلا يعود زر الرجوع إلى شاشة البداية. ونتحقق من
  // mounted لأن المؤقّت قد ينطلق بعد مغادرة الشاشة أصلًا.
  void _goLanding() {
    if (!mounted) return;
    // المسجل دخوله يفتح على لوحة التحكم مباشرة، والزائر على الهبوط.
    final signedIn = widget.signedInOverride ??
        (SupabaseConfig.isReady && SupabaseConfig.isSignedIn);
    context.go(signedIn ? AppRoutes.dashboard : AppRoutes.landing);
  }

  @override
  // تنظيف الموارد عند إزالة الشاشة: إلغاء المؤقّت وإيقاف المتحكّم.
  void dispose() {
    _timer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // خلفية سوداء (ink) تجعل الشعار والليموني واللافندر يبرزون بوضوح.
    return Scaffold(
      backgroundColor: AppColors.ink,
      // لمس أي مكان في الشاشة يتخطّى الانتظار وينتقل فورًا للهبوط.
      body: GestureDetector(
        onTap: _goLanding,
        child: Stack(
          children: [
            // دائرتان زخرفيتان كبيرتان تخرجان جزئيًا عن حواف الشاشة:
            // ليمونية في الأعلى ولافندر في الأسفل، خلف المحتوى.
            // Decorative circles.
            PositionedDirectional(
              top: -120,
              start: -80,
              child: _circle(300, AppColors.lime.withValues(alpha: 0.9)),
            ),
            PositionedDirectional(
              bottom: -140,
              end: -60,
              child: _circle(340, AppColors.lavender.withValues(alpha: 0.85)),
            ),
            // المحتوى الرئيسي في المنتصف، داخل المنطقة الآمنة بعيدًا
            // عن النتوءات وشريط الحالة.
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // الشعار كبيرًا بنسخته المخصّصة للخلفيات الداكنة.
                      const SlovacLogo(size: 120, onDark: true),
                      const SizedBox(height: 8),
                      // اسم المنصة بالإنجليزية، لذلك يُعرض باتجاه LTR
                      // صريح حتى لا يتأثر باتجاه الواجهة العربي RTL.
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          'Slovac',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 64,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'افهم المسألة بصريًا، وبعدين اكتب الحل بثقة',
                        style: TextStyle(color: Colors.white70, fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),
                      // Slo، الشبح التميمة، بجسم أبيض يناسب الخلفية السوداء.
                      const SloMascot(size: 150, bodyColor: Colors.white),
                      const SizedBox(height: 28),
                      // الشارات الثلاث التي تلخّص فكرة المنصة: شرح بصري،
                      // وكود، وسباق ضد الشبح. Wrap يلفّها لسطر جديد عند
                      // ضيق الشاشة بدل أن تفيض عن الحواف.
                      const Wrap(
                        spacing: 10,
                        children: [
                          PillBadge(label: 'VISUAL'),
                          PillBadge(
                            label: 'CODE',
                            color: AppColors.lavender,
                          ),
                          PillBadge(label: 'RACE'),
                        ],
                      ),
                      const SizedBox(height: 40),
                      // شريط التحميل بعرض ثابت: AnimatedBuilder يعيد بناء
                      // هذا الجزء فقط مع كل نبضة من متحكّم الحركة، دون
                      // إعادة بناء الشاشة كلها.
                      SizedBox(
                        width: 320,
                        child: AnimatedBuilder(
                          animation: _progress,
                          builder: (context, _) {
                            // تحويل قيمة الحركة (0..1) إلى نسبة مئوية صحيحة.
                            final pct = (_progress.value * 100).round();
                            return Column(
                              children: [
                                // صف «LOADING» والنسبة باتجاه LTR لأن
                                // النص والرقم إنجليزيان/جدوليان.
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'LOADING',
                                        style: TextStyle(
                                          color: Colors.white54,
                                          letterSpacing: 3,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        '$pct%',
                                        style: const TextStyle(
                                          color: AppColors.lime,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                // قصّ أطراف الشريط بنصف قطر كبير جدًا
                                // ليبدو على شكل كبسولة مستديرة تمامًا.
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: _progress.value,
                                    minHeight: 12,
                                    backgroundColor: Colors.white12,
                                    color: AppColors.lime,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      // زر تخطٍّ صريح لمن لا يريد الانتظار ولا يعرف أن
                      // اللمس في أي مكان يعمل أيضًا.
                      TextButton(
                        onPressed: _goLanding,
                        child: const Text(
                          'تخطي',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // دالة مساعدة صغيرة لبناء دائرة زخرفية بلون وحجم معيّنين، حتى لا
  // نكرّر نفس الحاوية مرتين في الأعلى.
  Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
