// هيكل التطبيق المشترك لشاشات لوحة التحكم في Slovac.
//
// هذا الملف يرسم الإطار الذي تظهر به شاشات التدريب في ملف Figma:
// إطار خارجي ليموني باهت، داخله هيكل أسود بزوايا كبيرة يضم شريطًا جانبيًّا
// أسود على اليمين (اتجاه RTL) ومنطقة محتوى رمادية فاتحة على اليسار،
// وفوق المحتوى شريط علوي فيه بيانات المستخدم والبحث والإشعارات،
// ثم عنوان الصفحة ووصفها وبطاقة بيانات وصفية اختيارية (meta).
//
// الشاشات نفسها تمرّر محتواها فقط عبر [AppShell.child]، فلا تكرّر كل شاشة
// رسم الشريط الجانبي أو الشريط العلوي. على الشاشات الضيقة يختفي الشريط
// الجانبي ويحلّ محلّه صف أفقي قابل للتمرير بأهم روابط التنقّل.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import 'slovac_logo.dart';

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

  @override
  Widget build(BuildContext context) {
    // نقاط التحوّل: الشريط الجانبي يحتاج عرضًا كافيًا بجانب المحتوى،
    // ودون ذلك نعتمد على صف الروابط الأفقي حتى لا ينضغط المحتوى.
    final width = MediaQuery.sizeOf(context).width;
    final showSidebar = width >= 980;
    final mobile = width < 640;

    return Scaffold(
      // الخلفية الخارجية هي الإطار الليموني الباهت في الوضع الفاتح،
      // وتتحوّل إلى داكنة في الوضع الليلي حتى لا تكون ساطعة أكثر من اللازم.
      backgroundColor:
          context.isDark ? AppColors.codeBgDark : AppColors.outerFrame,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(mobile ? 8 : 16),
          child: Container(
            // الهيكل الأسود الذي يضم الشريط الجانبي ومنطقة المحتوى معًا.
            decoration: BoxDecoration(
              color: AppColors.shell,
              borderRadius: BorderRadius.circular(mobile ? 26 : 34),
            ),
            padding: EdgeInsets.all(mobile ? 6 : 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // في اتجاه RTL أول عنصر في الصف يظهر على اليمين،
                // لذلك الشريط الجانبي أولًا ثم منطقة المحتوى.
                if (showSidebar) ...[
                  _Sidebar(activeRoute: activeRoute),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.bg,
                      borderRadius: BorderRadius.circular(mobile ? 22 : 26),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TopBar(mobile: mobile),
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
                            padding: EdgeInsets.fromLTRB(
                              mobile ? 16 : 30,
                              6,
                              mobile ? 16 : 30,
                              mobile ? 20 : 30,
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

/// عنصر تنقّل واحد في الشريط الجانبي: تسمية ومسار وأيقونة وشارة اختيارية.
class _NavItem {
  const _NavItem(this.label, this.route, this.icon, {this.badge});

  /// التسمية الظاهرة بجانب الأيقونة (بالإنجليزية كما في Figma).
  final String label;

  /// مسار الشاشة من [AppRoutes] الذي يفتحه العنصر عند الضغط.
  final String route;

  /// أيقونة خطية صغيرة تظهر في بداية العنصر (يمينه في RTL).
  final IconData icon;

  /// رقم شارة ليمونية اختيارية (مثل عدد الإشعارات)، أو null دون شارة.
  final int? badge;
}

/// مجموعة عناصر تنقّل تحت عنوان صغير (عام، التدريب، الحساب...).
class _NavGroup {
  const _NavGroup(this.title, this.items);

  /// عنوان المجموعة الرمادي الصغير فوق عناصرها.
  final String title;

  /// عناصر المجموعة بالترتيب الذي تظهر به من الأعلى إلى الأسفل.
  final List<_NavItem> items;
}

/// مجموعات التنقّل كاملة كما في فريمات Figma، بالترتيب نفسه.
const _navGroups = <_NavGroup>[
  _NavGroup('عام', [
    _NavItem('Landing', AppRoutes.landing, Icons.flag_outlined),
    _NavItem('Dashboard', AppRoutes.dashboard, Icons.grid_view_rounded),
  ]),
  _NavGroup('التدريب', [
    _NavItem('Problems', AppRoutes.problems, Icons.format_list_bulleted),
    _NavItem(
      'Problem statement',
      AppRoutes.problemStatement,
      Icons.route_outlined,
    ),
    _NavItem('Code workspace', AppRoutes.workspace, Icons.code_rounded),
    _NavItem(
      'Analysis',
      AppRoutes.analysis,
      Icons.bar_chart_rounded,
      badge: 3,
    ),
    _NavItem('Race', AppRoutes.race, Icons.emoji_events_outlined),
    _NavItem('Training', AppRoutes.training, Icons.track_changes_outlined),
  ]),
  _NavGroup('الحساب', [
    _NavItem('Sign in', AppRoutes.signIn, Icons.login_rounded),
    _NavItem('Create account', AppRoutes.createAccount, Icons.person_add_alt),
    _NavItem(
      'Forgot password',
      AppRoutes.forgotPassword,
      Icons.lock_outline_rounded,
    ),
    _NavItem(
      'Reset password',
      AppRoutes.resetPassword,
      Icons.restart_alt_rounded,
    ),
    _NavItem('Onboarding', AppRoutes.onboarding, Icons.tune_rounded),
  ]),
  _NavGroup('الفريق والتصميم', [
    _NavItem('Team', AppRoutes.team, Icons.groups_outlined, badge: 2),
    _NavItem(
      'Design rules',
      AppRoutes.designRules,
      Icons.design_services_outlined,
    ),
    _NavItem('Page not found', '/not-found', Icons.help_outline_rounded),
  ]),
];

/// الشريط الجانبي الأسود: الشعار، ثم مجموعات التنقّل، ثم بطاقة ترويجية.
class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.activeRoute});

  /// مسار الشاشة الحالية لتمييز عنصر التنقّل النشط.
  final String activeRoute;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // عرض الشريط الجانبي في فريمات Figma يقارب 234 بكسل.
      width: 234,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
        children: [
          // الشعار مع الاسم، وتحته وصف المنصة بخط رمادي صغير.
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: SlovacLogo(size: 34, onDark: true, withWordmark: true),
          ),
          const SizedBox(height: 6),
          Text(
            'منصة تدريب ICPC',
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 22),
          // كل مجموعة: عنوانها الصغير ثم عناصرها واحدًا تحت الآخر.
          for (final group in _navGroups) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 14),
              child: Text(
                group.title,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Colors.white38,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final item in group.items)
              _SidebarItem(
                item: item,
                active: item.route == activeRoute,
              ),
          ],
          const SizedBox(height: 20),
          const _PromoCard(),
        ],
      ),
    );
  }
}

/// عنصر تنقّل واحد؛ النشط منه كبسولة بيضاء بنص أسود عريض كما في Figma.
class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.item, required this.active});

  /// بيانات العنصر: التسمية والمسار والأيقونة والشارة.
  final _NavItem item;

  /// هل هذا العنصر هو الشاشة الحالية فيُميَّز بالكبسولة البيضاء؟
  final bool active;

  @override
  Widget build(BuildContext context) {
    final foreground = active ? AppColors.ink : Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: active ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          // الضغط ينتقل إلى مسار الشاشة مباشرة عبر go_router.
          onTap: () => context.go(item.route),
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(item.icon, size: 19, color: foreground),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: foreground,
                      fontSize: 15,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                // الشارة الليمونية تظهر فقط للعناصر التي تحمل رقمًا.
                if (item.badge != null)
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.lime,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${item.badge}',
                      style: const TextStyle(
                        color: AppColors.onLime,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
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

/// بطاقة ترويجية ليمونية أسفل الشريط الجانبي تدعو إلى سباق شبحي.
class _PromoCard extends StatelessWidget {
  const _PromoCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'جاهز لسباق شبحي؟',
            style: GoogleFonts.cairo(
              color: AppColors.onLime,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'نافس أفضل محاولة سابقة لك على نفس المسألة.',
            style: GoogleFonts.ibmPlexSansArabic(
              color: AppColors.onLime,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          // زر أسود صغير فوق الليموني، يفتح شاشة السباق.
          FilledButton(
            onPressed: () => context.go(AppRoutes.race),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              textStyle: GoogleFonts.ibmPlexSansArabic(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Text('ابدأ سباق'),
          ),
        ],
      ),
    );
  }
}

/// صف روابط أفقي يظهر بدل الشريط الجانبي على الشاشات الضيقة.
class _MobileNav extends StatelessWidget {
  const _MobileNav({required this.activeRoute});

  /// مسار الشاشة الحالية لتمييز الرابط النشط.
  final String activeRoute;

  @override
  Widget build(BuildContext context) {
    // أهم شاشات التدريب فقط، حتى يبقى الصف قصيرًا على الهاتف.
    const items = <_NavItem>[
      _NavItem('Dashboard', AppRoutes.dashboard, Icons.grid_view_rounded),
      _NavItem('Problems', AppRoutes.problems, Icons.format_list_bulleted),
      _NavItem(
        'Problem statement',
        AppRoutes.problemStatement,
        Icons.route_outlined,
      ),
      _NavItem('Code workspace', AppRoutes.workspace, Icons.code_rounded),
      _NavItem('Race', AppRoutes.race, Icons.emoji_events_outlined),
      _NavItem('Training', AppRoutes.training, Icons.track_changes_outlined),
    ];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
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

/// الشريط العلوي: صورة المستخدم واسمه ومستواه، والبحث، وزر الإشعارات.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.mobile});

  /// على الهاتف نخفي الاسم والمستوى حتى يتّسع الشريط لحقل البحث.
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(mobile ? 16 : 30, 20, mobile ? 16 : 30, 8),
      child: Row(
        children: [
          // صورة رمزية دائرية باللافندر تحمل الحرف الأول من الاسم.
          Container(
            width: 46,
            height: 46,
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
                  'sohib_cf',
                  textDirection: TextDirection.ltr,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'المستوى: متوسط · 1485',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.subText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
          const Spacer(),
          // بحث عام على شكل كبسولة بيضاء؛ إرساله يفتح قائمة المسائل.
          SizedBox(
            width: mobile ? 150 : 340,
            child: TextField(
              onSubmitted: (_) => context.go(AppRoutes.problems),
              style: GoogleFonts.ibmPlexSansArabic(
                color: context.text,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'دوّر على صفحة أو مسألة...',
                hintStyle: GoogleFonts.ibmPlexSansArabic(
                  color: context.subText,
                  fontSize: 14,
                ),
                filled: true,
                fillColor: context.card,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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
          const SizedBox(width: 12),
          // زر إشعارات دائري أبيض عليه شارة ليمونية بعدد الإشعارات.
          Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                color: context.card,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'الإشعارات',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('عندك إشعاران جديدان في التحليل والفريق.'),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.notifications_none_rounded,
                    color: context.text,
                  ),
                ),
              ),
              PositionedDirectional(
                top: -2,
                start: -2,
                child: Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.lime,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '2',
                    style: TextStyle(
                      color: AppColors.onLime,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ترويسة الصفحة: العنوان الكبير ووصفه، وبطاقة البيانات الوصفية مقابلهما.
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

  /// على الهاتف تصغر الخطوط وتترتّب البطاقة تحت العنوان بدلًا من جانبه.
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    // كتلة العنوان والوصف، تُستخدم في التخطيطين العريض والضيق معًا.
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.cairo(
            color: context.text,
            fontSize: mobile ? 32 : 42,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: GoogleFonts.ibmPlexSansArabic(
            color: context.subText,
            fontSize: 13.5,
            height: 1.6,
          ),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(mobile ? 16 : 30, 10, mobile ? 16 : 30, 16),
      child: mobile || meta == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading,
                if (meta != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: meta,
                  ),
                ],
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: heading),
                const SizedBox(width: 20),
                meta!,
              ],
            ),
    );
  }
}

/// بطاقة بيانات وصفية بيضاء على شكل كبسولة بنص أحادي المسافة (Mono).
///
/// تُستخدم بجانب عنوان الصفحة لعرض بيانات مثل «PROBLEMS 128» أو حدود
/// المسألة. [lines] سطر واحد أو أكثر، وتُعرض باتجاه LTR لأنها رموز
/// وأرقام لاتينية في الغالب.
class MetaPill extends StatelessWidget {
  const MetaPill({super.key, required this.lines});

  /// أسطر النص الأحادي المسافة داخل البطاقة، بالترتيب من الأعلى للأسفل.
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final line in lines)
              Text(
                line,
                style: TextStyle(
                  color: context.subText,
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// زر كبسولة أساسي بالليموني، بخط عربي صحيح، لإجراءات الشاشات الرئيسية.
class LimePillButton extends StatelessWidget {
  const LimePillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// نص الزر الظاهر.
  final String label;

  /// ما يحدث عند الضغط، أو null لتعطيل الزر.
  final VoidCallback? onPressed;

  /// أيقونة اختيارية قبل النص.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.onLime,
        disabledBackgroundColor: AppColors.lime.withValues(alpha: 0.55),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// زر كبسولة ثانوي أبيض بحدود رفيعة، للإجراءات الأقل أهمية بجانب الأساسي.
class GhostPillButton extends StatelessWidget {
  const GhostPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// نص الزر الظاهر.
  final String label;

  /// ما يحدث عند الضغط، أو null لتعطيل الزر.
  final VoidCallback? onPressed;

  /// أيقونة اختيارية قبل النص.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: context.card,
        foregroundColor: context.text,
        side: BorderSide(color: context.borderColor),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
