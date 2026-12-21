// Shared app shell for Slovac's dashboard screens.
//
// This file draws the frame in which the training screens appear in the real
// Figma frames: a narrow black sidebar with large rounded corners on the left,
// and a light gray content area on the right topped by a bar with search
// and user data, then the page title and its description.
//
// Screens pass only their content via [AppShell.child], so no screen redraws
// the sidebar or top bar. On narrow screens the sidebar disappears and is
// replaced by a horizontally scrollable row of the main navigation links.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../l10n/app_locale.dart';
import '../router/app_routes.dart';
import '../supabase/supabase_config.dart';
import '../theme/app_colors.dart';
import '../../features/assistant/presentation/assistant_fab.dart';
import '../../features/auth/data/repositories/supabase_auth_repository.dart';
import 'slovac_logo.dart';

/// Dashboard page shell: sidebar, top bar, and title, with the content inside.
///
/// [activeRoute] is the current screen's route from [AppRoutes], used to mark
/// the active navigation item with a white pill as in Figma. [title] is the large
/// page title in Cairo, [subtitle] a short description under it, and [meta] an
/// optional metadata card shown opposite the title (such as "PROBLEMS 128").
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.activeRoute,
    required this.title,
    required this.subtitle,
    required this.child,
    this.meta,
    this.onSearch,
    this.initialSearch = '',
  });

  /// The current screen's route, compared against nav item routes to mark the active one.
  final String activeRoute;

  /// The main page title (drawn in bold Cairo).
  final String title;

  /// A short description shown under the title in a secondary color.
  final String subtitle;

  /// The screen content itself, shown in a vertically scrollable area.
  final Widget child;

  /// An optional metadata card beside the title, or null to hide it.
  final Widget? meta;

  /// Callback for typing in the top-bar search, or null to open the
  /// problem list carrying the typed query on submit (the problems
  /// screen passes its real in-page search here instead).
  final ValueChanged<String>? onSearch;

  /// Text shown in the search field on arrival, e.g. a query that
  /// came in through the link, so the field matches the filtering.
  final String initialSearch;

  @override
  Widget build(BuildContext context) {
    // Breakpoints: the sidebar needs enough width beside the content; below
    // that we rely on the horizontal link row so the content is not squeezed.
    final width = MediaQuery.sizeOf(context).width;
    final showSidebar = width >= 980;
    final mobile = width < 640;

    // LTR here only pins the assistant button to the bottom-right;
    // the body sets its own direction for the content.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        // Very light gray background as in Figma, and dark in night mode.
        backgroundColor: context.bg,
        // AI assistant entry point on every internal screen.
        floatingActionButton: const AssistantFab(),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(mobile ? 10 : 18),
            child: Directionality(
              // The overall layout runs left-to-right so the black sidebar stays on the
              // left and the content on the right as in Figma, while each area's inner
              // content remains RTL as usual.
              textDirection: TextDirection.ltr,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showSidebar) ...[
                    Directionality(
                      textDirection:
                          context.isLtr ? TextDirection.ltr : TextDirection.rtl,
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
                      textDirection:
                          context.isLtr ? TextDirection.ltr : TextDirection.rtl,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _TopBar(
                              mobile: mobile,
                              onSearch: onSearch,
                              initialSearch: initialSearch),
                          if (!showSidebar)
                            _MobileNav(activeRoute: activeRoute),
                          _PageHeader(
                            title: title,
                            subtitle: subtitle,
                            meta: meta,
                            mobile: mobile,
                          ),
                          // Only the content scrolls; the top bar
                          // and title stay fixed at the top of the screen.
                          Expanded(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.only(
                                top: 6,
                                // Extra bottom room on phones so the
                                // assistant button never covers the
                                // last action at the end of the scroll.
                                bottom: mobile ? 96 : 24,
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
      ),
    );
  }
}

/// One sidebar navigation item: an Arabic label and its route only, with
/// no icons or badges, as in the real Figma frame.
class _NavItem {
  const _NavItem(this.label, this.english, this.route);

  /// The visible Arabic label, right-aligned.
  final String label;

  /// The English label when the UI language is switched.
  final String english;

  /// The screen route from [AppRoutes] that the item opens when tapped.
  final String route;
}

/// The eight navigation items as in the Figma frame, in the same top-down order.
const _navItems = <_NavItem>[
  _NavItem('لوحة التحكم', 'Dashboard', AppRoutes.dashboard),
  _NavItem('مسار التعلم', 'Learning Path', AppRoutes.learning),
  _NavItem('المسائل', 'Problems', AppRoutes.problems),
  _NavItem('الشرح البصري', 'Visual Explanation', AppRoutes.problemStatement),
  _NavItem('مساحة الكود', 'Code Workspace', AppRoutes.workspace),
  _NavItem('التحليل', 'Analysis', AppRoutes.analysis),
  _NavItem('سباق الشبح', 'Ghost Race', AppRoutes.race),
  _NavItem('التدريب', 'Training', AppRoutes.training),
  _NavItem('الفريق', 'Team', AppRoutes.team),
];

/// The black sidebar as in the real Figma frame: the Slovac logo (an S mark
/// in a rounded lime square with the name beside it) at the top, eight Arabic
/// navigation items with generous empty space between them, and the lime
/// "new ghost race" card at the bottom.
class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.activeRoute});

  /// The current screen's route, to mark the active navigation item.
  final String activeRoute;

  @override
  Widget build(BuildContext context) {
    // Height responsiveness: on windows shorter than the Figma frame we shrink
    // the spacing and race-card size so the sidebar does not overflow.
    final height = MediaQuery.sizeOf(context).height;
    final compact = height < 900;
    final tiny = height < 680;
    return SizedBox(
      width: 216,
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, compact ? 14 : 20, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: the Slovac logo in the same style as the landing header — a black
            // S mark inside a rounded lime square, with the white Slovac name right
            // beside it, aligned and sized to match.
            // In RTL the first item in a row is the rightmost, so the mark and name
            // gather at the right edge, aligned with the navigation items below them.
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  // The same S mark used in the landing header.
                  child: const SlovacLogo(size: 25),
                ),
                const SizedBox(width: 10),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'Slovac',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: tiny ? 12 : (compact ? 20 : 44)),
            // The eight navigation items with generous space between each pair.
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
            // Flexible space that always pushes the race card to the bottom of the sidebar.
            const Spacer(),
            _PromoCard(compact: compact, tiny: tiny),
          ],
        ),
      ),
    );
  }
}

/// One navigation item: right-aligned Arabic text and a small dot on the left.
/// The active one is a white pill with bold black text and a larger lime dot;
/// inactive ones are white text with a small gray dot, exactly as in Figma.
class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.item,
    required this.active,
    this.compact = false,
    this.tiny = false,
  });

  /// The item data: label and route.
  final _NavItem item;

  /// Whether this item is the current screen and so is marked with the white pill.
  final bool active;

  /// Smaller vertical padding on short windows.
  final bool compact;
  final bool tiny;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        // Tapping navigates straight to the screen's route via go_router.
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
              // Text comes first in RTL, so it appears right-aligned.
              Expanded(
                child: Text(
                  context.t(item.label, item.english),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: active ? AppColors.ink : Colors.white,
                    fontSize: 17,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              // The dot on the left: large lime for the active item, small gray for the
              // rest, inside a fixed width so the dots line up vertically.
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

/// The lime "new ghost race" card at the bottom of the sidebar, as in Figma:
/// a bold title, descriptive text, and a full-width black pill button that opens the race.
class _PromoCard extends StatelessWidget {
  const _PromoCard({this.compact = false, this.tiny = false});

  /// A compact version on short windows; [tiny] also hides the description.
  final bool compact;
  final bool tiny;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(tiny ? 12 : (compact ? 14 : 18)),
      decoration: BoxDecoration(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.t('سباق شبح جديد', 'New Ghost Race'),
            style: GoogleFonts.cairo(
              color: AppColors.onLime,
              fontSize: tiny ? 16 : (compact ? 17 : 19),
              fontWeight: FontWeight.w800,
            ),
          ),
          if (!tiny) ...[
            SizedBox(height: compact ? 6 : 8),
            Text(
              context.t(
                'اتسابق مع شبح ذكاء اصطناعي بيكتب قدامك وشوف تقريرك بعد السباق.',
                'Race an AI ghost that types live in front of you.',
              ),
              style: GoogleFonts.ibmPlexSansArabic(
                color: AppColors.onLime,
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ],
          SizedBox(height: tiny ? 10 : (compact ? 12 : 18)),
          // A full-width black pill button that opens the ghost race screen.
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
              child: Text(context.t('ابدأ السباق', 'Start Race')),
            ),
          ),
        ],
      ),
    );
  }
}

/// A horizontal link row shown instead of the sidebar on narrow screens,
/// with the same eight navigation items and their Arabic labels.
class _MobileNav extends StatelessWidget {
  const _MobileNav({required this.activeRoute});

  /// The current screen's route, to mark the active link.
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
                    context.t(item.label, item.english),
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

/// The top bar as in Figma: a white pill search and a circular icon on the
/// left, and a lavender avatar with the real user name on the right.
class _TopBar extends StatefulWidget {
  const _TopBar({required this.mobile, this.onSearch, this.initialSearch = ''});

  /// Search text shown on arrival (from the link query).
  final String initialSearch;

  /// On phones we hide the name so the bar has room for the search field.
  final bool mobile;

  /// Search-typing callback if the screen passed one (the problems screen, for example).
  final ValueChanged<String>? onSearch;

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  /// Search-field controller, seeded with any link query.
  late final TextEditingController _searchController =
      TextEditingController(text: widget.initialSearch);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// The user name as in their profile, fetched once and cached so the
  /// request is not repeated with every screen.
  static String? _cachedName;
  static String? _cachedUserId;

  String _name = 'متدرب Slovac';

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  /// Fetches the display name from the profiles table, falling back to the
  /// handle, then to the part of the email before @ if there is no name.
  Future<void> _loadName() async {
    final user = SupabaseConfig.currentUser;
    if (user == null) return;
    if (_cachedUserId == user.id && _cachedName != null) {
      _name = _cachedName!;
      return;
    }
    try {
      final profile = await SupabaseConfig.client
          .from('profiles')
          .select('display_name, codeforces_handle')
          .eq('id', user.id)
          .maybeSingle();
      final name = (profile?['display_name'] as String?) ??
          (profile?['codeforces_handle'] as String?) ??
          user.email?.split('@').first ??
          'متدرب Slovac';
      _cachedName = name;
      _cachedUserId = user.id;
      if (mounted) setState(() => _name = name);
    } catch (_) {
      // Failing to fetch the name keeps the generic name and does not break the top bar.
    }
  }

  /// Signs the user out through the real auth repository, clears the
  /// cached display name so the next account never inherits it, and
  /// returns to the sign-in screen. A failure is reported honestly
  /// instead of pretending the session ended.
  Future<void> _signOut() async {
    try {
      await const SupabaseAuthRepository().signOut();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.t(
              'مش قادرين نسجّل خروج دلوقتي، جرّب تاني',
              'Could not sign out right now, try again',
            ),
          ),
        ),
      );
      return;
    }
    _cachedName = null;
    _cachedUserId = null;
    if (mounted) context.go(AppRoutes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final mobile = widget.mobile;
    final onSearch = widget.onSearch;
    // In RTL the first item appears on the right: user data first, then space,
    // then a circular icon and the search field on the left, as in Figma.
    return Row(
      children: [
        // Account menu on the avatar: the only place sign-out lives in
        // the shell, wired to the real auth repository.
        PopupMenuButton<String>(
          tooltip: context.t('الحساب', 'Account'),
          offset: const Offset(0, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          onSelected: (value) {
            if (value == 'sign-out') _signOut();
          },
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              enabled: false,
              child: Text(
                _name,
                style: GoogleFonts.ibmPlexSansArabic(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            PopupMenuItem<String>(
              value: 'sign-out',
              child: Row(
                children: [
                  const Icon(Icons.logout_rounded, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    context.t('تسجيل خروج', 'Sign out'),
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.lavender,
              shape: BoxShape.circle,
            ),
            child: Text(
              _name.trim().isEmpty ? 'S' : _name.trim()[0].toUpperCase(),
              style: GoogleFonts.cairo(
                color: AppColors.ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        if (!mobile) ...[
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _name,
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
        // Arabic/English language toggle button at the top of every inner screen.
        const LanguageToggle(),
        const SizedBox(width: 12),
        // A white circular icon beside the search, as in Figma.
        Material(
          color: context.card,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: context.t('الهدف اليومي', 'Daily goal'),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text('هدف اليوم: حل مسألة واحدة ومراجعة شرحها البصري.'),
                ),
              );
            },
            icon: Icon(Icons.track_changes_rounded, color: context.text),
          ),
        ),
        const SizedBox(width: 12),
        // White pill search; typing reaches the screen via onSearch if it
        // passed one, otherwise submitting opens the problem list with
        // the typed query actually carried in the link.
        SizedBox(
          width: mobile ? 120 : 360,
          child: TextField(
            controller: _searchController,
            onChanged: onSearch,
            onSubmitted: onSearch == null
                ? (value) => context.go(
                      value.trim().isEmpty
                          ? AppRoutes.problems
                          : '${AppRoutes.problems}?q='
                              '${Uri.encodeQueryComponent(value.trim())}',
                    )
                : null,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.text,
              fontSize: 14.5,
            ),
            decoration: InputDecoration(
              hintText: context.t('ابحث عن مسألة...', 'Search problems...'),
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

/// Page header: the large title and its description right-aligned as in
/// Figma, with an optional metadata card on the opposite side if present.
class _PageHeader extends StatelessWidget {
  const _PageHeader({
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.mobile,
  });

  /// The main page title.
  final String title;

  /// A short description under the title.
  final String subtitle;

  /// An optional metadata card on the opposite side.
  final Widget? meta;

  /// On phones the fonts shrink a little.
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    // Known screen titles are translated centrally here so language switching
    // works on every inner screen from one place.
    const titles = <String, String>{
      'لوحة التحكم': 'Dashboard',
      'المسائل': 'Problems',
      'شرح المسألة': 'Problem Explanation',
      'التحليل': 'Analysis',
      'سباق الشبح': 'Ghost Race',
      'التدريب': 'Training',
      'الفريق': 'Team',
      'ابدأ رحلتك': 'Start Your Journey',
      'نظرة على تدريبك': 'Your Training Overview',
    };
    final shownTitle = context.t(title, titles[title] ?? title);
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shownTitle,
                  style: GoogleFonts.cairo(
                    color: context.text,
                    fontSize: mobile ? 30 : 38,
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
