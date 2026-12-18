// هيكل التطبيق المشترك لشاشات لوحة التحكم في Slovac.
//
// هذا الملف يرسم الإطار الذي تظهر به شاشات التدريب في فريمات Figma
// الحقيقية: شريط جانبي أسود ضيق بحواف دائرية كبيرة على الشمال،
// ومنطقة محتوى رمادية فاتحة على اليمين فوقها شريط علوي فيه البحث
// وبيانات المستخدم، ثم عنوان الصفحة ووصفها.
//
// الشاشات نفسها تمرّر محتواها فقط عبر [AppShell.child]، فلا تكرّر كل شاشة
// رسم الشريط الجانبي أو الشريط العلوي. على الشاشات الضيقة يختفي الشريط
// الجانبي ويحلّ محلّه صف أفقي قابل للتمرير بأهم روابط التنقّل.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../router/app_routes.dart';
import '../theme/app_colors.dart';

/// هيكل صفحة لوحة تحكم: شريط جانبي وشريط علوي وعنوان، والمحتوى بالداخل.
///
/// [activeRoute] هو مسار الشاشة الحالية من [AppRoutes]، ويُستخدم لتمييز
/// عنصر التنقّل النشط بكبسولة بيضاء كما في Figma. [title] عنوان الصفحة
/// الكبير بخط Cairo، و[subtitle] وصف قصير تحته، و[meta] بطاقة بيانات
/// وصفية اختيارية تظهر في الطرف المقابل للعنوان (مثل «PROBLEMS 128»).
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.activeRoute,
    required this.title,
    required this.subtitle,
    required this.child,
    this.meta,
    this.onSearch,
  });

  /// مسار الشاشة الحالية، لمقارنته بمسارات عناصر التنقّل وتمييز النشط.
  final String activeRoute;

  /// عنوان الصفحة الرئيسي (يُرسم بخط Cairo بوزن عريض).
  final String title;

  /// وصف قصير يظهر تحت العنوان بلون ثانوي.
  final String subtitle;

  /// محتوى الشاشة نفسه، ويُعرض في منطقة قابلة للتمرير عموديًّا.
  final Widget child;

  /// بطاقة بيانات وصفية اختيارية بجانب العنوان، أو null لإخفائها.
  final Widget? meta;

  /// ردّ فعل كتابة البحث في الشريط العلوي، أو null لبحث تجريبي يفتح
  /// قائمة المسائل عند الإرسال (شاشة المسائل تمرّر بحثها الفعلي هنا).
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    // نقاط التحوّل: الشريط الجانبي يحتاج عرضًا كافيًا بجانب المحتوى،
    // ودون ذلك نعتمد على صف الروابط الأفقي حتى لا ينضغط المحتوى.
    final width = MediaQuery.sizeOf(context).width;
    final showSidebar = width >= 980;
    final mobile = width < 640;

    return Scaffold(
      // خلفية رمادية فاتحة جدًّا كما في Figma، وداكنة في الوضع الليلي.
      backgroundColor: context.bg,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(mobile ? 10 : 18),
          child: Directionality(
            // التخطيط العام من الشمال لليمين حتى يبقى الشريط الجانبي
            // الأسود شمالًا والمحتوى يمينًا كما في Figma، بينما محتوى
            // كل منطقة داخليًّا RTL كالمعتاد.
            textDirection: TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showSidebar) ...[
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: _Sidebar(activeRoute: activeRoute),
                    ),
                  ),
                  const SizedBox(width: 28),
                ],
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TopBar(mobile: mobile, onSearch: onSearch),
                        if (!showSidebar) _MobileNav(activeRoute: activeRoute),
                        _PageHeader(
                          title: title,
                          subtitle: subtitle,
                          meta: meta,
                          mobile: mobile,
                        ),
                        // المحتوى وحده هو القابل للتمرير؛ الشريط العلوي
                        // والعنوان يظلان ثابتين أعلى الشاشة.
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.only(
                              top: 6,
                              bottom: mobile ? 16 : 24,
                            ),
                            child: child,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// عنصر تنقّل واحد في الشريط الجانبي: تسمية عربية ومسارها فقط،
/// دون أيقونات أو شارات كما في فريم Figma الحقيقي.
class _NavItem {
  const _NavItem(this.label, this.route);

  /// التسمية العربية الظاهرة محاذية لليمين.
  final String label;

  /// مسار الشاشة من [AppRoutes] الذي يفتحه العنصر عند الضغط.
  final String route;
}

/// عناصر التنقّل الثمانية كما في فريم Figma، بالترتيب نفسه من الأعلى.
const _navItems = <_NavItem>[
  _NavItem('لوحة التحكم', AppRoutes.dashboard),
  _NavItem('المسائل', AppRoutes.problems),
  _NavItem('الشرح البصري', AppRoutes.problemStatement),
  _NavItem('مساحة الكود', AppRoutes.workspace),
  _NavItem('التحليل', AppRoutes.analysis),
  _NavItem('سباق الشبح', AppRoutes.race),
  _NavItem('التدريب', AppRoutes.training),
  _NavItem('الفريق', AppRoutes.team),
];

/// الشريط الجانبي الأسود كما في فريم Figma الحقيقي: اسم Slovac وعلامة
/// دائرية ليمونية في الأعلى، وثمانية عناصر تنقّل عربية بمساحات فاضية
/// سخية بينها، وكارت «سباق شبح جديد» الليموني في الأسفل.
class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.activeRoute});

  /// مسار الشاشة الحالية لتمييز عنصر التنقّل النشط.
  final String activeRoute;

  @override
  Widget build(BuildContext context) {
    // تجاوب الارتفاع: على النوافذ الأقصر من فريم Figma نقلّل
    // المسافات وحجم كارت السباق حتى لا يفيض الشريط الجانبي.
    final height = MediaQuery.sizeOf(context).height;
    final compact = height < 900;
    final tiny = height < 680;
    return SizedBox(
      width: 240,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, compact ? 16 : 22, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // الترويسة: علامة دائرية ليمونية فيها معيّن أسود على
            // اليمين، واسم Slovac أبيض على الشمال كما في Figma.
            // في RTL أول عنصر في الصف هو الأيمن.
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.lime,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    // معيّن أسود: مربع صغير مدوّر 45 درجة.
                    child: Transform.rotate(
                      angle: 0.7853981633974483,
                      child: Container(
                        width: 14,
                        height: 14,
                        color: AppColors.onLime,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'Slovac',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: tiny ? 12 : (compact ? 20 : 44)),
            // عناصر التنقّل الثمانية بمسافة سخية بين كل عنصرين.
            for (var i = 0; i < _navItems.length; i++) ...[
              _SidebarItem(
                item: _navItems[i],
                active: _navItems[i].route == activeRoute,
                compact: compact,
                tiny: tiny,
              ),
              if (i != _navItems.length - 1)
                SizedBox(height: tiny ? 7 : (compact ? 12 : 26)),
            ],
            // فراغ مرن يدفع كارت السباق إلى أسفل الشريط دائمًا.
            const Spacer(),
            _PromoCard(compact: compact, tiny: tiny),
          ],
        ),
      ),
    );
  }
}

/// عنصر تنقّل واحد: نص عربي محاذٍ لليمين ونقطة صغيرة على الشمال.
/// النشط كبسولة بيضاء بنص أسود عريض ونقطة ليمونية أكبر، وغير النشط
/// نص أبيض ونقطة رمادية صغيرة، كما في Figma تمامًا.
class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.item,
    required this.active,
    this.compact = false,
    this.tiny = false,
  });

  /// بيانات العنصر: التسمية والمسار.
  final _NavItem item;

  /// هل هذا العنصر هو الشاشة الحالية فيُميَّز بالكبسولة البيضاء؟
  final bool active;

  /// حشوة رأسية أصغر على النوافذ القصيرة.
  final bool compact;
  final bool tiny;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        // الضغط ينتقل إلى مسار الشاشة مباشرة عبر go_router.
        onTap: () => context.go(item.route),
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 18,
            vertical: active
                ? (tiny ? 8 : (compact ? 10 : 13))
                : (tiny ? 2 : (compact ? 3 : 4)),
          ),
          child: Row(
            children: [
              // النص أولًا في RTL فيظهر محاذيًا لليمين.
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: active ? AppColors.ink : Colors.white,
                    fontSize: 17,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              // النقطة على الشمال: ليمونية كبيرة للنشط، ورمادية
              // صغيرة لغيره، داخل عرض ثابت حتى تصطف النقاط عموديًّا.
              SizedBox(
                width: 16,
                child: Center(
                  child: Container(
                    width: active ? 16 : 7,
                    height: active ? 16 : 7,
                    decoration: BoxDecoration(
                      color: active ? AppColors.lime : Colors.white38,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// كارت «سباق شبح جديد» الليموني أسفل الشريط الجانبي كما في Figma:
/// عنوان عريض، ونص وصفي، وزر أسود كبسولة بعرض الكارت يفتح السباق.
class _PromoCard extends StatelessWidget {
  const _PromoCard({this.compact = false, this.tiny = false});

  /// نسخة مضغوطة على النوافذ القصيرة؛ [tiny] تخفي الوصف أيضًا.
  final bool compact;
  final bool tiny;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(tiny ? 14 : (compact ? 16 : 22)),
      decoration: BoxDecoration(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'سباق شبح جديد',
            style: GoogleFonts.cairo(
              color: AppColors.onLime,
              fontSize: tiny ? 18 : (compact ? 19 : 21),
              fontWeight: FontWeight.w800,
            ),
          ),
          if (!tiny) ...[
            SizedBox(height: compact ? 6 : 8),
            Text(
              'اتسابق مع شبح ذكاء اصطناعي وشوف تقريرك بعد السباق.',
              style: GoogleFonts.ibmPlexSansArabic(
                color: AppColors.onLime,
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ],
          SizedBox(height: tiny ? 10 : (compact ? 12 : 18)),
          // زر أسود كبسولة بعرض الكارت، يفتح شاشة سباق الشبح.
          SizedBox(
            height: tiny ? 40 : (compact ? 44 : 48),
            child: FilledButton(
              onPressed: () => context.go(AppRoutes.race),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                textStyle: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('ابدأ السباق'),
            ),
          ),
        ],
      ),
    );
  }
}

/// صف روابط أفقي يظهر بدل الشريط الجانبي على الشاشات الضيقة،
/// بنفس عناصر التنقّل الثمانية وتسمياتها العربية.
class _MobileNav extends StatelessWidget {
  const _MobileNav({required this.activeRoute});

  /// مسار الشاشة الحالية لتمييز الرابط النشط.
  final String activeRoute;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _navItems.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = _navItems[index];
          final active = item.route == activeRoute;
          return Center(
            child: Material(
              color: active ? AppColors.ink : context.card,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: () => context.go(item.route),
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Text(
                    item.label,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: active ? Colors.white : context.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// الشريط العلوي كما في Figma: بحث كبسولة أبيض وأيقونة دائرية على
/// الشمال، وأفاتار لافندر واسم المستخدم على اليمين.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.mobile, this.onSearch});

  /// على الهاتف نخفي الاسم حتى يتّسع الشريط لحقل البحث.
  final bool mobile;

  /// ردّ فعل كتابة البحث إن مرّرته الشاشة (شاشة المسائل مثلًا).
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    // في RTL أول عنصر يظهر على اليمين: بيانات المستخدم أولًا، ثم
    // فراغ، ثم أيقونة دائرية وحقل البحث على الشمال كما في Figma.
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.lavender,
            shape: BoxShape.circle,
          ),
          child: Text(
            'S',
            style: GoogleFonts.cairo(
              color: AppColors.ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (!mobile) ...[
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'صهيب',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: context.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  'ICPC Training',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.subText,
                    fontSize: 12,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ],
        const Spacer(),
        // أيقونة دائرية بيضاء بجانب البحث كما في Figma.
        Material(
          color: context.card,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: 'الهدف اليومي',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('هدف اليوم: مسألتان DP بمستوى متوسط.'),
                ),
              );
            },
            icon: Icon(Icons.track_changes_rounded, color: context.text),
          ),
        ),
        const SizedBox(width: 12),
        // بحث كبسولة أبيض؛ الكتابة فيه تصل إلى الشاشة عبر onSearch
        // إن مرّرته، وإلا فتح الإرسال قائمة المسائل.
        SizedBox(
          width: mobile ? 170 : 360,
          child: TextField(
            onChanged: onSearch,
            onSubmitted:
                onSearch == null ? (_) => context.go(AppRoutes.problems) : null,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.text,
              fontSize: 14.5,
            ),
            decoration: InputDecoration(
              hintText: 'ابحث عن مسألة...',
              hintStyle: GoogleFonts.ibmPlexSansArabic(
                color: context.subText,
                fontSize: 14.5,
              ),
              filled: true,
              fillColor: context.card,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: const BorderSide(color: AppColors.lime, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// ترويسة الصفحة: العنوان الكبير ووصفه محاذيين لليمين كما في Figma،
/// وبطاقة بيانات وصفية اختيارية في الطرف المقابل إن وُجدت.
class _PageHeader extends StatelessWidget {
  const _PageHeader({
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.mobile,
  });

  /// عنوان الصفحة الرئيسي.
  final String title;

  /// وصف قصير تحت العنوان.
  final String subtitle;

  /// بطاقة بيانات وصفية اختيارية في الطرف المقابل.
  final Widget? meta;

  /// على الهاتف تصغر الخطوط قليلًا.
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.cairo(
                    color: context.text,
                    fontSize: mobile ? 34 : 46,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.subText,
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          if (meta != null) ...[
            const SizedBox(width: 20),
            meta!,
          ],
        ],
      ),
    );
  }
}
