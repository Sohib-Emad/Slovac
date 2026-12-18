// ==========================================================================
// ملف: الهيكل المشترك لشاشات المصادقة وأدواتها
// --------------------------------------------------------------------------
// الغرض: كل ما تشترك فيه شاشات المصادقة الأربع في مكان واحد، بنفس شكل
// فريمات Figma: كارت أسود ضخم على الشمال (الشعار والعنوان التسويقي
// ودوائر الموضوعات والأعمدة البيانية)، وكارت أبيض على اليمين فيه
// نموذج الشاشة محاذيًا لليمين (RTL). على الموبايل يتحوّل الكارت
// الأسود إلى جزء علوي مضغوط ويأتي النموذج أسفله.
// يضم الملف أيضًا دوال التحقق من الحقول، وحقل الإدخال والزر الأسود
// وشريط قوة كلمة المرور وشريط الخطأ، حتى لا تتكرّر في كل شاشة.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:slovac/core/theme/app_colors.dart';

// ---------------------------------------------------------------------------
// Shared form validators (Egyptian Arabic messages).
// ---------------------------------------------------------------------------
// دوال التحقق المشتركة من حقول نماذج المصادقة: كل دالة تعيد null عند
// صحة الإدخال، أو رسالة خطأ تظهر تحت الحقل عند الخطأ. رسائل الواجهة
// بالعامية المصرية كما هي، والتحقق هنا شكلي فقط (صيغة وطول)؛ أما
// التحقق الحقيقي من البيانات فمسؤولية الخادم لاحقًا.

// نمط مبسّط لصيغة البريد الإلكتروني: أحرف ونقاط قبل @ ونطاق بعدها.
final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$');

/// التحقق من البريد: مطلوب، وبصيغة name@domain.tld تقريبًا.
String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'اكتب البريد الإلكتروني';
  if (!_emailPattern.hasMatch(email)) return 'البريد شكله مش مظبوط';
  return null;
}

/// التحقق من كلمة المرور عند تسجيل الدخول: مطلوبة، و6 أحرف على الأقل.
String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'اكتب كلمة المرور';
  if (password.length < 6) return 'كلمة المرور لازم تكون 6 حروف على الأقل';
  return null;
}

/// التحقق من كلمة مرور جديدة (إنشاء حساب / إعادة تعيين) كما في Figma:
/// 8 أحرف على الأقل، وفيها رقم وحرف كبير.
String? validateNewPassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'اكتب كلمة المرور';
  if (password.length < 8) return 'كلمة المرور لازم تكون 8 حروف على الأقل';
  if (!RegExp(r'\d').hasMatch(password) ||
      !RegExp(r'[A-Z]').hasMatch(password)) {
    return 'لازم يكون فيها رقم وحرف كبير';
  }
  return null;
}

/// التحقق من الاسم: مطلوب، ولا يكفي أن يكون مسافات فقط.
String? validateName(String? value) {
  if ((value?.trim() ?? '').isEmpty) return 'اكتب اسمك الكامل';
  return null;
}

/// التحقق من هاندل Codeforces: مطلوب، وأحرف لاتينية وأرقام وشرطات
/// سفلية أو نقاط أو شرطات عادية فقط، و3 أحرف على الأقل.
String? validateHandle(String? value) {
  final handle = value?.trim() ?? '';
  if (handle.isEmpty) return 'اكتب الهاندل بتاعك على Codeforces';
  if (!RegExp(r'^[A-Za-z0-9_.-]{3,}$').hasMatch(handle)) {
    return 'الهاندل شكله مش مظبوط';
  }
  return null;
}

/// Builds a confirm-password validator bound to the original field.
/// بالعربية: يبني دالة تحقق لحقل «تأكيد كلمة المرور» تقارن قيمته
/// بكلمة المرور الأصلية لحظة الإرسال، فتكشف أي اختلاف بينهما.
String? Function(String?) confirmPasswordValidator(
  TextEditingController passwordController,
) {
  return (value) {
    if ((value ?? '').isEmpty) return 'أكّد كلمة المرور';
    if (value != passwordController.text) return 'كلمتا المرور مش زي بعض';
    return null;
  };
}

/// التحقق من رمز إعادة التعيين: 6 أرقام بالضبط، لا أكثر ولا أقل.
String? validateResetCode(String? value) {
  final code = value?.trim() ?? '';
  if (code.isEmpty) return 'اكتب الكود اللي وصلك';
  if (!RegExp(r'^\d{6}$').hasMatch(code)) return 'الكود 6 أرقام';
  return null;
}

// ---------------------------------------------------------------------------
// Scaffold shared by the four auth pages, matching the Figma frames:
// a huge black card on the left and a white form card on the right.
// ---------------------------------------------------------------------------
// الهيكل المشترك للشاشات الأربع بنفس تخطيط Figma: كارت أسود ضخم
// على الشمال وكارت نموذج أبيض على اليمين، على خلفية رمادية فاتحة
// جدًّا. محتوى الكارت الأسود ثابت الشكل في الشاشات الأربع (دوائر
// الموضوعات والأعمدة)، ويتغيّر عنوانه ووصفه فقط من شاشة لأخرى.

/// هيكل بصري موحّد لشاشات المصادقة الأربع حتى تبدو كعائلة واحدة.
///
/// [heroTitle] و[heroSubtitle] نصّا الكارت الأسود، و[title] و[subtitle]
/// عنوان كارت النموذج ووصفه، و[child] حقول النموذج وأزراره.
/// [headerBadge] عنصر اختياري أعلى العنوان (دائرة «؟» في شاشة نسيت
/// كلمة المرور مثلًا).
class AuthScaffold extends StatelessWidget {
  /// عنوان الكارت الأسود الضخم، مثل «رجوعك للتدريب يبدأ من هنا.»
  final String heroTitle;

  /// السطر الوصفي الرمادي تحت عنوان الكارت الأسود.
  final String heroSubtitle;

  /// عنوان كارت النموذج، مثل «تسجيل الدخول».
  final String title;

  /// السطر الوصفي الصغير تحت عنوان النموذج.
  final String subtitle;

  /// شارة اختيارية أعلى عنوان النموذج (دائرة «؟» مثلًا).
  final Widget? headerBadge;

  /// محتوى النموذج نفسه: الحقول والزر والروابط أسفلهما.
  final Widget child;

  const AuthScaffold({
    super.key,
    required this.heroTitle,
    required this.heroSubtitle,
    required this.title,
    required this.subtitle,
    this.headerBadge,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // الشاشات الواسعة: الكارت الأسود شمالًا بكامل الارتفاع
            // تقريبًا، وكارت النموذج يمينًا متمركزًا رأسيًّا.
            if (constraints.maxWidth >= 900) {
              // تجاوب الارتفاع: على النوافذ الأقصر من فريم Figma
              // (1024) نقلّل الحشوة والفجوة ونصغّر محتوى الكارت
              // الأسود بمعامل واحد حتى لا تُقصّ الأعمدة أسفله.
              final pad = constraints.maxHeight >= 900 ? 28.0 : 20.0;
              final gap = constraints.maxWidth >= 1200 ? 64.0 : 36.0;
              final heroWidth =
                  (constraints.maxWidth - pad * 2 - gap) * 42 / 100;
              final heroScale = ((constraints.maxHeight - pad * 2) / 800)
                  .clamp(0.55, 1.0)
                  .toDouble();
              final widthScale = (heroWidth / 560).clamp(0.55, 1.0).toDouble();
              final scale = heroScale < widthScale ? heroScale : widthScale;
              return Padding(
                padding: EdgeInsets.all(pad),
                child: Directionality(
                  // التخطيط نفسه من الشمال لليمين حتى يبقى الكارت
                  // الأسود شمالًا والنموذج يمينًا كما في Figma، بينما
                  // محتوى كل كارت داخليًّا RTL كالمعتاد.
                  textDirection: TextDirection.ltr,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 42,
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: _HeroPanel(
                            title: heroTitle,
                            subtitle: heroSubtitle,
                            scale: scale,
                          ),
                        ),
                      ),
                      SizedBox(width: gap),
                      Expanded(
                        flex: 58,
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Center(
                            child: SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 640,
                                ),
                                child: _FormCard(
                                  title: title,
                                  subtitle: subtitle,
                                  headerBadge: headerBadge,
                                  dense: constraints.maxHeight < 880,
                                  child: child,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            // الموبايل (390 مثلًا): الكارت الأسود جزء علوي مضغوط،
            // وكارت النموذج أسفله، والكل قابل للتمرير.
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HeroPanel(
                    title: heroTitle,
                    subtitle: heroSubtitle,
                    compact: true,
                    scale: 0.62,
                  ),
                  const SizedBox(height: 16),
                  _FormCard(
                    title: title,
                    subtitle: subtitle,
                    headerBadge: headerBadge,
                    compact: true,
                    child: child,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// الكارت الأسود الضخم: الشعار أعلى اليمين، والعنوان الأبيض الضخم،
/// والسطر الوصفي، ثم دوائر الموضوعات المتداخلة، والأعمدة البيانية
/// الصغيرة في الأسفل. ثابت الشكل في الشاشات الأربع؛ يتغيّر العنوان
/// والوصف فقط. [compact] يصغّر كل شيء لنسخة الموبايل العلوية.
class _HeroPanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool compact;

  /// معامل تصغير محتوى الكارت على الشاشات الأقصر/الأضيق من فريم
  /// Figma، حتى يبقى التكوين كاملًا دون قصّ.
  final double scale;

  const _HeroPanel({
    required this.title,
    required this.subtitle,
    this.compact = false,
    this.scale = 1,
  });

  @override
  Widget build(BuildContext context) {
    // معامل تصغير واحد لكل العناصر؛ 1 على مقاس Figma الكامل.
    final s = scale;
    return Container(
      padding: EdgeInsets.all(compact ? 24 : 44 * s),
      decoration: BoxDecoration(
        // أسود الهوية دائمًا في الوضعين؛ وفي الوضع الداكن نضيف إطارًا
        // خفيفًا حتى ينفصل الكارت عن الخلفية الداكنة.
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(compact ? 28 : 36 * s + 8),
        border: context.isDark
            ? Border.all(color: Colors.white.withValues(alpha: 0.14))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // الشعار أعلى اليمين: علامة S في مربع ليموني بحواف دائرية،
          // وبجانبها اسم Slovac بالأبيض (الأول في RTL هو الأيمن).
          Row(
            children: [
              Container(
                width: 52 * s,
                height: 52 * s,
                decoration: BoxDecoration(
                  color: AppColors.lime,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    'S',
                    style: GoogleFonts.cairo(
                      fontSize: 30 * s,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      color: AppColors.onLime,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  'Slovac',
                  style: GoogleFonts.cairo(
                    fontSize: compact ? 20 : (24 * s).clamp(18, 24),
                    fontWeight: FontWeight.w800,
                    height: 1,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 20 : 44 * s),
          // العنوان الأبيض الضخم محاذيًا لليمين كما في Figma.
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: compact ? 28 : (43 * s).clamp(27, 43),
              fontWeight: FontWeight.w800,
              height: 1.35,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 14 * s),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: compact ? 14 : (16.5 * s).clamp(13, 16.5),
              height: 1.7,
              color: Colors.white.withValues(alpha: 0.62),
            ),
          ),
          // فراغ مرن يدفع الدوائر والأعمدة إلى أسفل الكارت في الشاشات
          // الواسعة؛ على الموبايل مسافة ثابتة صغيرة.
          if (compact) const SizedBox(height: 8) else const Spacer(),
          _TopicCircles(scale: s),
          SizedBox(height: compact ? 16 : 36 * s),
          _MiniBars(scale: s),
        ],
      ),
    );
  }
}

/// دوائر الموضوعات المتداخلة الثابتة في الشاشات الأربع: لافندر كبيرة
/// «64 DP»، وليموني أصغر «23 Greedy» متداخلة معها من أسفل الشمال،
/// ونص أبيض «41 Graphs» على شمالهما.
class _TopicCircles extends StatelessWidget {
  final double scale;

  const _TopicCircles({required this.scale});

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return SizedBox(
      height: 272 * s,
      child: Stack(
        children: [
          // الدائرة اللافندر الكبيرة يمينًا.
          Positioned(
            right: 58 * s,
            top: 6 * s,
            child: _TopicCircle(
              diameter: 188 * s,
              color: AppColors.lavender,
              number: '64',
              label: 'DP',
              scale: s,
            ),
          ),
          // النص الأبيض «41 Graphs» شمال الدائرة اللافندر.
          Positioned(
            right: 272 * s,
            top: 84 * s,
            child: Column(
              children: [
                Text(
                  '41',
                  style: GoogleFonts.cairo(
                    fontSize: 34 * s,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Graphs',
                  style: TextStyle(
                    fontSize: 13 * s,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          // الدائرة الليموني الأصغر متداخلة مع اللافندر من أسفلها،
          // وتُرسم بعدها حتى تظهر فوقها عند منطقة التداخل.
          Positioned(
            right: 164 * s,
            top: 146 * s,
            child: _TopicCircle(
              diameter: 118 * s,
              color: AppColors.lime,
              number: '23',
              label: 'Greedy',
              scale: s,
            ),
          ),
        ],
      ),
    );
  }
}

/// دائرة موضوع واحدة: رقم ضخم وتحته اسم الموضوع، بنص داكن فوق
/// اللون الفاتح (ليموني أو لافندر).
class _TopicCircle extends StatelessWidget {
  final double diameter;
  final Color color;
  final String number;
  final String label;
  final double scale;

  const _TopicCircle({
    required this.diameter,
    required this.color,
    required this.number,
    required this.label,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            number,
            style: GoogleFonts.cairo(
              fontSize: 36 * scale,
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: AppColors.onLime,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 13 * scale,
              fontWeight: FontWeight.w700,
              color: AppColors.onLime,
            ),
          ),
        ],
      ),
    );
  }
}

/// الأعمدة البيانية الصغيرة أسفل الكارت الأسود: رمادي غامق وليموني
/// ولافندر، محاذية لليمين ومتراصّة على خط أساس واحد.
class _MiniBars extends StatelessWidget {
  final double scale;

  const _MiniBars({required this.scale});

  @override
  Widget build(BuildContext context) {
    final s = scale;
    // (الارتفاع، اللون) لكل عمود من الشمال إلى اليمين كما في Figma؛
    // null يعني الرمادي الغامق الافتراضي فوق الأسود.
    final bars = <(double, Color?)>[
      (44, null),
      (72, null),
      (56, null),
      (104, AppColors.lime),
      (68, AppColors.lavender),
      (84, null),
    ];
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < bars.length; i++) ...[
            Container(
              width: 52 * s,
              height: bars[i].$1 * s,
              decoration: BoxDecoration(
                color: bars[i].$2 ?? Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12 * s),
              ),
            ),
            if (i != bars.length - 1) SizedBox(width: 14 * s),
          ],
        ],
      ),
    );
  }
}

/// كارت النموذج الأبيض بحواف كبيرة: شارة اختيارية، ثم العنوان والسطر
/// الوصفي محاذيين لليمين، ثم حقول الشاشة في [child].
class _FormCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? headerBadge;
  final bool compact;

  /// حشوة وعنوان أصغر على النوافذ القصيرة حتى يظهر زر الإجراء
  /// دون تمرير طويل.
  final bool dense;
  final Widget child;

  const _FormCard({
    required this.title,
    required this.subtitle,
    this.headerBadge,
    this.compact = false,
    this.dense = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 24 : (dense ? 40 : 56),
        vertical: compact ? 28 : (dense ? 30 : 48),
      ),
      decoration: BoxDecoration(
        // أبيض في الفاتح، وبطاقة داكنة في الليلي (context.card).
        color: context.card,
        borderRadius: BorderRadius.circular(compact ? 28 : 36),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (headerBadge != null) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: headerBadge,
            ),
            const SizedBox(height: 20),
          ],
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: compact ? 28 : (dense ? 30 : 35),
              fontWeight: FontWeight.w800,
              height: 1.3,
              color: context.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 15.5,
              height: 1.6,
              color: context.subText,
            ),
          ),
          SizedBox(height: dense ? 20 : 30),
          child,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// أدوات النموذج المشتركة: الحقل والزر الأسود والروابط وشريط القوة.
// ---------------------------------------------------------------------------

/// حقل إدخال شاشات المصادقة كما في Figma: عنوان صغير فوق الحقل،
/// وخلفية رمادية فاتحة وحواف دائرية متوسطة (16، ليست كبسولة كاملة).
/// حقول كلمة المرور (obscure) تحصل على زر إظهار/إخفاء، والحقول
/// اللاتينية (بريد/هاندل/كلمة مرور) تُكتب من الشمال لليمين.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.latin = false,
    this.keyboardType,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;

  /// true لحقول كلمة المرور: يخفي النص ويضيف زر العين.
  final bool obscure;

  /// true للحقول اللاتينية: اتجاه الكتابة والتلميح من الشمال لليمين.
  final bool latin;
  final TextInputType? keyboardType;

  /// دالة التحقق: ترجع نص الخطأ أو null إذا كان الإدخال سليمًا.
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final void Function(String)? onFieldSubmitted;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

// الحالة الداخلية الوحيدة: هل كلمة المرور مخفية الآن أم ظاهرة؟
class _AuthTextFieldState extends State<AuthTextField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    // حدّ الحقل العادي خفيف، وعند التركيز ليموني، وعند الخطأ أحمر.
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: context.text,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          obscureText: _hidden,
          keyboardType: widget.keyboardType,
          validator: widget.validator,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onFieldSubmitted,
          textDirection: widget.latin ? TextDirection.ltr : null,
          textAlign: widget.latin ? TextAlign.left : TextAlign.start,
          style: TextStyle(fontSize: 15.5, color: context.text),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(
              fontSize: 15,
              color: context.subText.withValues(alpha: 0.75),
            ),
            filled: true,
            // رمادي فاتح جدًّا في الفاتح، وأدكن من البطاقة في الليلي.
            fillColor: context.bg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 17,
            ),
            border: border(context.subText.withValues(alpha: 0.18)),
            enabledBorder: border(context.subText.withValues(alpha: 0.18)),
            focusedBorder: border(
              context.isDark ? AppColors.limeDark : AppColors.lime,
              1.8,
            ),
            errorBorder: border(AppColors.danger),
            focusedErrorBorder: border(AppColors.danger, 1.8),
            // زر العين في حقول كلمة المرور فقط؛ الضغط يقلب _hidden.
            suffixIcon: widget.obscure
                ? IconButton(
                    tooltip:
                        _hidden ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 21,
                      color: context.subText,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// زر الإجراء الأساسي في شاشات المصادقة: كبسولة سوداء بعرض النموذج
/// كاملًا كما في Figma (وفي الوضع الداكن ليموني حتى يبرز فوق
/// البطاقة الداكنة). أثناء التحميل يتعطّل ويظهر مؤشر دوران.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final bg = context.isDark ? AppColors.limeDark : AppColors.ink;
    final fg = context.isDark ? AppColors.onLime : Colors.white;
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: FilledButton(
        // تمرير null يعطّل الزر؛ نستغل ذلك أثناء التحميل.
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg.withValues(alpha: 0.55),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.ibmPlexSansArabic(
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: loading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
              )
            : Text(label),
      ),
    );
  }
}

/// رابط سفلي أسفل النموذج كما في Figma: سؤال رمادي وبجانبه رابط
/// عريض داكن، محاذيان لليمين (بداية RTL).
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.question,
    required this.linkLabel,
    required this.onTap,
  });

  final String question;
  final String linkLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(question, style: TextStyle(fontSize: 15, color: context.subText)),
        const SizedBox(width: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Text(
              linkLabel,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: context.text,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// خط فاصل رفيع داخل كارت النموذج (بين الزر والرابط السفلي مثلًا).
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: context.subText.withValues(alpha: 0.22),
    );
  }
}

/// شارة «ICPC Training» الليموني أسفل نموذج تسجيل الدخول كما في Figma.
class IcpcBadge extends StatelessWidget {
  const IcpcBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          'ICPC Training',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.onLime,
          ),
        ),
      ),
    );
  }
}

/// شريط قوة كلمة المرور كما في Figma: مسار رمادي يمتلئ بالليموني من
/// اليمين كلما قويت كلمة المرور، وتحته وصف القوة («قوية» مثلًا).
/// يستمع إلى [controller] فيتحدّث لحظيًّا أثناء الكتابة.
class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({super.key, required this.controller});

  final TextEditingController controller;

  // حساب القوة من 0 إلى 1: الطول 8+، ورقم، وحرف كبير، وحرف صغير أو
  // رمز أو طول 12+؛ كل شرط ربع الشريط تقريبًا.
  static double _score(String password) {
    if (password.isEmpty) return 0;
    var points = 0;
    if (password.length >= 8) points++;
    if (RegExp(r'\d').hasMatch(password)) points++;
    if (RegExp(r'[A-Z]').hasMatch(password)) points++;
    if (RegExp(r'[a-z]').hasMatch(password) &&
        (password.length >= 12 || RegExp(r'[^A-Za-z0-9]').hasMatch(password))) {
      points++;
    }
    // حتى كلمة المرور القصيرة تظهر شريطًا صغيرًا بدل الفراغ التام.
    return points == 0 ? 0.12 : points / 4;
  }

  static String _label(double score) {
    if (score == 0) return 'قوة كلمة المرور';
    if (score < 0.5) return 'قوة كلمة المرور: ضعيفة';
    if (score < 0.75) return 'قوة كلمة المرور: متوسطة';
    if (score < 1) return 'قوة كلمة المرور: قوية';
    return 'قوة كلمة المرور: قوية جدًا';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final score = _score(value.text);
        // الليموني للقوية، واللافندر للمتوسطة، والأحمر للضعيفة.
        final fill = score >= 0.75
            ? AppColors.lime
            : score >= 0.5
                ? AppColors.lavender
                : AppColors.danger;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 7,
                color: context.bg,
                child: FractionallySizedBox(
                  // الامتلاء يبدأ من اليمين (بداية RTL) كما في Figma.
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: score,
                  child: Container(color: fill),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _label(score),
              style: TextStyle(fontSize: 13.5, color: context.subText),
            ),
          ],
        );
      },
    );
  }
}

/// بند واحد في قائمة شروط كلمة المرور (شاشة إعادة التعيين): علامة
/// صح ليموني داخل دائرة عند تحقق الشرط، ورمادية قبل تحققه.
class PasswordRequirement extends StatelessWidget {
  const PasswordRequirement({
    super.key,
    required this.label,
    required this.met,
  });

  final String label;

  /// هل تحقق الشرط في كلمة المرور المكتوبة حاليًّا؟
  final bool met;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color:
                met ? AppColors.lime : context.subText.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_rounded,
            size: 14,
            color: met ? AppColors.onLime : context.subText,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 14.5,
            color: met ? context.text : context.subText,
          ),
        ),
      ],
    );
  }
}

/// Inline error card shown above a form when an auth action fails.
/// بالعربية: شريط خطأ أحمر خفيف يظهر أعلى النموذج بعد فشل العملية،
/// ويحمل رسالة المستودع كما هي حتى يعرف المستخدم ما الذي حدث.
class AuthErrorBanner extends StatelessWidget {
  final String message;

  const AuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: error.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: error.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: error, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.5,
                color: error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
