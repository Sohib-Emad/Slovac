// =============================================================================
// صفحة الهبوط (Landing) لمنصة Slovac — مطابقة لفريم Figma
// «10 Landing — Sohib» (1440×5360).
// -----------------------------------------------------------------------------
// صفحة عربية RTL طويلة قابلة للتمرير، أقسامها بالترتيب كما في الفريم:
// هيدر أسود كبسولة، هيرو بعنوان ضخم وكارت شرح بصري (دوائر متداخلة
// وأعمدة)، أرقام وكبسولات موضوعات، المميزات الست، بانل أسود «إزاي
// Slovac بيشتغل؟»، قسم الشرح البصري مع كارت كود، شريط أرقام ليموني،
// الكوتش والفريق، الأسئلة الشائعة، دعوة أخيرة سوداء، ثم فوتر أسود.
//
// الألوان هنا مأخوذة حرفيًا من فريم Figma (ليموني #D9F24F ولافندر
// #B9B0F2 وبنفسجي #7C6FE0...)، وهي تختلف قليلًا عن رموز التطبيق
// العامة، فعُرّفت محليًا في هذا الملف حتى لا تتأثر باقي الشاشات.
//
// التجاوب: العرض 900 فأكثر تخطيط واسع كما في الفريم، وأقل من 640
// جوال (عمود واحد وخطوط أصغر، يناسب 390)، وبينهما تخطيط متوسط.
// المحتوى نفسه لا يتغيّر؛ تتغيّر فقط طريقة ترتيبه وعدد الأعمدة.
// =============================================================================

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/widgets/slovac_logo.dart';
import 'package:slovac/features/problem_statement/domain/entities/problem_statement.dart';
import 'package:slovac/features/problem_statement/presentation/widgets/visual_scene_view.dart';

// ألوان فريم Figma حرفيًا، معرّفة محليًا لهذه الصفحة فقط.
const Color _bg = Color(0xFFE9E9E7); // خلفية الصفحة رمادية فاتحة.
const Color _ink = Color(0xFF151515); // الأسود الأساسي للنصوص والبانلات.
const Color _lime = Color(0xFFD9F24F); // الليموني الأساسي في الهوية.
const Color _lavender = Color(0xFFB9B0F2); // اللافندر الثانوي.
const Color _violet = Color(0xFF7C6FE0); // بنفسجي التسميات الصغيرة.
const Color _gray = Color(0xFF6B7280); // رمادي النصوص الشارحة.
const Color _gray2 = Color(0xFF6F6F6F); // رمادي ثانٍ أفتح قليلًا.
const Color _gray3 = Color(0xFF9AA0AA); // رمادي باهت للفواصل والتفاصيل.
const Color _darkPill = Color(0xFF2A2A2A); // كبسولة غامقة فوق الأسود.

/// صفحة الهبوط العامة لمنصة Slovac، مطابقة لفريم Figma.
///
/// الصفحة عربية وRTL بالكامل (الاتجاه مضبوط من جذر التطبيق)، والأرقام
/// والمصطلحات الإنجليزية داخل جزر LTR صريحة حتى لا يتلخبط ترتيبها.
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    // نقاط التحوّل المتجاوبة: واسعة من 900، وجوال أقل من 640.
    final double width = MediaQuery.sizeOf(context).width;
    final bool isWide = width >= 900;
    final bool isMobile = width < 640;
    final double pagePadding = isMobile ? 16 : 40;
    // عرض المحتوى الفعلي بعد الحشوة، لحساب عرض بطاقات الشبكات بدقة.
    final double contentWidth = math.min(width, 1360.0) - (pagePadding * 2);
    final double sectionGap = isMobile ? 56 : 96;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            // المحتوى محصور بعرض أقصى 1360 في المنتصف كفريم Figma،
            // والفوتر وحده يمتد بعرض الشاشة كاملًا كما في الفريم.
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1360),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: pagePadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const SizedBox(height: 20),
                      _Header(isWide: isWide, isMobile: isMobile),
                      SizedBox(height: isMobile ? 40 : 72),
                      _Hero(isMobile: isMobile),
                      SizedBox(height: isMobile ? 28 : 40),
                      const _VisualCard(),
                      SizedBox(height: isMobile ? 32 : 48),
                      _StatsAndTopics(isMobile: isMobile),
                      SizedBox(height: sectionGap),
                      _Features(
                        isWide: isWide,
                        isMobile: isMobile,
                        contentWidth: contentWidth,
                      ),
                      SizedBox(height: sectionGap),
                      _HowItWorks(isWide: isWide, isMobile: isMobile),
                      SizedBox(height: sectionGap),
                      _VisualExplanation(
                        isWide: isWide,
                        isMobile: isMobile,
                      ),
                      SizedBox(height: sectionGap),
                      _LimeStats(isMobile: isMobile),
                      SizedBox(height: sectionGap),
                      _CoachAndTeam(isWide: isWide, isMobile: isMobile),
                      SizedBox(height: sectionGap),
                      _Faq(isMobile: isMobile),
                      SizedBox(height: sectionGap),
                      _FinalCta(isMobile: isMobile),
                      SizedBox(height: isMobile ? 48 : 80),
                    ],
                  ),
                ),
              ),
            ),
            _Footer(isWide: isWide, isMobile: isMobile),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// أدوات تنسيق مشتركة
// -----------------------------------------------------------------------------

/// نمط العناوين: خط Cairo بوزن عريض كما في الفريم.
TextStyle _heading(double size, {Color color = _ink, double height = 1.2}) {
  return GoogleFonts.cairo(
    fontSize: size,
    fontWeight: FontWeight.w800,
    height: height,
    color: color,
  );
}

/// نمط النصوص الشارحة: IBM Plex Sans Arabic بارتفاع سطر مريح.
TextStyle _body(
  double size, {
  Color color = _gray,
  FontWeight weight = FontWeight.w400,
  double height = 1.7,
}) {
  return GoogleFonts.ibmPlexSansArabic(
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color,
  );
}

/// نمط التسميات الإنجليزية الصغيرة (eyebrow/tags): خط أحادي المسافة.
TextStyle _mono(double size, {Color color = _violet}) {
  // Cairo بوزن عريض وتباعد حروف يعطي إحساس التسمية التقنية
  // دون الحاجة لخط إضافي يُحمّل من الإنترنت.
  return GoogleFonts.cairo(
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
    color: color,
  );
}

/// تسمية قسم إنجليزية صغيرة على الطرف الأيسر كما في الفريم.
class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.label, {this.onDark = false});

  final String label;
  // على البانلات السوداء تكون التسمية ليمونية بدل البنفسجية.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        label,
        style: _mono(13, color: onDark ? _lime : _violet),
      ),
    );
  }
}

/// ترويسة قسم: عنوان ووصف محاذيان يمينًا، والتسمية الإنجليزية يسارًا.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.eyebrow,
    required this.title,
    this.description,
    required this.isMobile,
    this.onDark = false,
  });

  final String eyebrow;
  final String title;
  final String? description;
  final bool isMobile;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // في RTL أول عنصر في الصف يظهر يمينًا: العنوان والوصف.
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: _heading(
                  isMobile ? 30 : 44,
                  color: onDark ? Colors.white : _ink,
                ),
              ),
              if (description != null) ...<Widget>[
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Text(
                    description!,
                    style: _body(
                      isMobile ? 15 : 17,
                      color: onDark ? _gray3 : _gray,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 16),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: _Eyebrow(eyebrow, onDark: onDark),
        ),
      ],
    );
  }
}

/// زر كبسولة بلون وخلفية قابلين للضبط، يُستخدم في كل أقسام الصفحة.
class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.compact = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;
  // compact للأزرار الصغيرة داخل الهيدر.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 30,
            vertical: compact ? 10 : 15,
          ),
          child: Text(
            label,
            style: _body(
              compact ? 14 : 16,
              color: foreground,
              weight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

/// دائرة مرقّمة صغيرة تتناوب بين الليموني واللافندر كما في الفريم.
class _NumberCircle extends StatelessWidget {
  const _NumberCircle(this.label, {required this.lime, this.size = 46});

  final String label;
  final bool lime;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: lime ? _lime : _lavender,
        shape: BoxShape.circle,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: size * 0.36,
            fontWeight: FontWeight.w800,
            height: 1,
            color: _ink,
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// الهيدر: شريط أسود كبسولة
// -----------------------------------------------------------------------------

/// هيدر الصفحة: شريط أسود مدوّر الحواف داخل حواف الصفحة، الشعار
/// والتنقّل يمينًا وزرّا الدخول والبدء يسارًا كما في الفريم.
class _Header extends StatelessWidget {
  const _Header({required this.isWide, required this.isMobile});

  final bool isWide;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 22,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: _ink,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: <Widget>[
          // الشعار: حرف S داخل مربع ليموني مدوّر وبجانبه اسم Slovac.
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _lime,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const SlovacLogo(size: 24),
          ),
          const SizedBox(width: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              'Slovac',
              style: GoogleFonts.cairo(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                height: 1,
                color: Colors.white,
              ),
            ),
          ),
          // روابط التنقّل تظهر على الشاشات الواسعة فقط حتى لا يزدحم
          // الهيدر على الجوال؛ الأقسام نفسها موجودة في الفوتر.
          if (isWide) ...<Widget>[
            const SizedBox(width: 40),
            _HeaderLink('المسائل', AppRoutes.problems),
            _HeaderLink('التدريب', AppRoutes.training),
            _HeaderLink('السباق', AppRoutes.race),
            _HeaderLink('الفريق', AppRoutes.team),
          ],
          const Spacer(),
          // على الجوال تصغر حشوة الأزرار حتى يتسع الهيدر كله.
          _PillButton(
            label: 'تسجيل الدخول',
            background: _darkPill,
            foreground: Colors.white,
            compact: true,
            onPressed: () => context.go(AppRoutes.signIn),
          ),
          const SizedBox(width: 8),
          _PillButton(
            label: 'ابدأ مجانًا',
            background: _lime,
            foreground: _ink,
            compact: true,
            onPressed: () => context.go(AppRoutes.createAccount),
          ),
        ],
      ),
    );
  }
}

/// رابط تنقّل نصي أبيض داخل الهيدر الأسود.
class _HeaderLink extends StatelessWidget {
  const _HeaderLink(this.label, this.route);

  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => context.go(route),
      child: Text(
        label,
        style: _body(15, color: Colors.white, weight: FontWeight.w600),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// الهيرو: عنوان ضخم ووصف وأزرار
// -----------------------------------------------------------------------------

/// قسم الهيرو: عنوان ضخم بسطرين محاذى يمينًا مع شريط ليموني سميك
/// تحت نهاية السطر الثاني، ثم وصف وزرّا بدء كما في الفريم.
class _Hero extends StatelessWidget {
  const _Hero({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final double titleSize = isMobile ? 40 : 76;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'من الصفر إلى ICPC.\nبمشاهد حية تفهمها.',
          style: _heading(titleSize, height: 1.25),
        ),
        const SizedBox(height: 14),
        // الشريط الليموني السميك القصير تحت نهاية السطر الثاني من
        // جهة اليسار كما في الفريم؛ محاذاته فيزيائية يسارًا عمدًا.
        Align(
          alignment: const Alignment(-0.32, 0),
          child: Container(
            width: isMobile ? 150 : 260,
            height: 9,
            decoration: BoxDecoration(
              color: _lime,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            'الطالب بيضيع بين أساسيات متفرقة ومسائل ICPC مخيفة. Slovac '
            'مسار بصري متدرج: أساسيات البرمجة، ثم هياكل البيانات، ثم '
            'الخوارزميات، ثم مسائل ICPC — كل درس مشهد متحرك تفهمه '
            'وتختار تبدأ منين. السباق والتحليل والفريق بيسندوك في الطريق.',
            style: _body(isMobile ? 16 : 19, color: _gray2),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _PillButton(
              label: 'ابدأ مسارك من الأساسيات',
              background: _ink,
              foreground: Colors.white,
              onPressed: () => context.go(AppRoutes.createAccount),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.signIn),
              child: Text(
                'عندي حساب — سجّل دخول',
                style: _body(15, color: _gray2, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // رحلة Slovac في سطر واحد مرقم: من النص المخيف لخطوتك الجاية.
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final (int number, String label) in <(int, String)>[
              (1, 'أساسيات البرمجة'),
              (2, 'هياكل البيانات'),
              (3, 'الخوارزميات'),
              (4, 'مسائل ICPC بمشهدها'),
            ])
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: _lime,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$number',
                        style: _heading(13, height: 1),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(label,
                        style: _body(14, color: _ink, weight: FontWeight.w700)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// كارت الشرح البصري: مشهد حي متحرك من مسألة حقيقية
// -----------------------------------------------------------------------------

/// كارت الشرح البصري الأبيض الكبير أسفل الهيرو: مشهد حي متحرك من
/// مسألة اختيار الأنشطة نفسها، يتنقل بين إطاراته تلقائيًا فيرى
/// الزائر الفكرة تتحرك أمامه لا وصفًا لها.
class _VisualCard extends StatefulWidget {
  const _VisualCard();

  @override
  State<_VisualCard> createState() => _VisualCardState();
}

class _VisualCardState extends State<_VisualCard> {
  /// إطارات مشهد الأنشطة: اختيار ورفض على خط الزمن خطوة خطوة.
  static const _frames = <(Map<String, dynamic>, String)>[
    (
      {
        'kind': 'intervals',
        'intervals': [
          {'name': 'A', 'start': 1, 'end': 3},
          {'name': 'B', 'start': 2, 'end': 5},
          {'name': 'C', 'start': 4, 'end': 6},
          {'name': 'D', 'start': 5, 'end': 7},
          {'name': 'E', 'start': 7, 'end': 9},
        ],
        'status': <String, String>{},
        'current': -1,
        'last_end': 0,
        'max_time': 10,
        'note': 'كل نشاط شريط على خط الزمن — عاوزين أكبر عدد بلا تداخل',
      },
      'المسألة نفسها مرسومة: أنشطة على خط زمن، والمطلوب أكبر عدد لا يتداخل.',
    ),
    (
      {
        'kind': 'intervals',
        'intervals': [
          {'name': 'A', 'start': 1, 'end': 3},
          {'name': 'B', 'start': 2, 'end': 5},
          {'name': 'C', 'start': 4, 'end': 6},
          {'name': 'D', 'start': 5, 'end': 7},
          {'name': 'E', 'start': 7, 'end': 9},
        ],
        'status': {'0': 'chosen', '1': 'rejected'},
        'current': 1,
        'last_end': 3,
        'max_time': 10,
        'note': 'اخترنا A لأنه يخلص بدري، وB مرفوض لأنه يتداخل معاه',
      },
      'نرتب بالنهاية: اللي يخلص بدري يسيب مساحة أكبر لباقي الأنشطة.',
    ),
    (
      {
        'kind': 'intervals',
        'intervals': [
          {'name': 'A', 'start': 1, 'end': 3},
          {'name': 'B', 'start': 2, 'end': 5},
          {'name': 'C', 'start': 4, 'end': 6},
          {'name': 'D', 'start': 5, 'end': 7},
          {'name': 'E', 'start': 7, 'end': 9},
        ],
        'status': {
          '0': 'chosen',
          '1': 'rejected',
          '2': 'chosen',
          '3': 'rejected'
        },
        'current': 3,
        'last_end': 6,
        'max_time': 10,
        'note': 'C ينفع بعد A، وD مرفوض لأنه يتداخل مع C',
      },
      'كل قرار يظهر على المشهد نفسه: مختار ليموني ومرفوض مشطوب.',
    ),
    (
      {
        'kind': 'intervals',
        'intervals': [
          {'name': 'A', 'start': 1, 'end': 3},
          {'name': 'B', 'start': 2, 'end': 5},
          {'name': 'C', 'start': 4, 'end': 6},
          {'name': 'D', 'start': 5, 'end': 7},
          {'name': 'E', 'start': 7, 'end': 9},
        ],
        'status': {
          '0': 'chosen',
          '1': 'rejected',
          '2': 'chosen',
          '3': 'rejected',
          '4': 'chosen',
        },
        'current': -1,
        'last_end': 9,
        'max_time': 10,
        'note': 'الإجابة = 3 أنشطة: A وC وE',
      },
      'فهمت الفكرة من المشهد؟ دلوقتي اكتب الحل بنفسك في مساحة الكود.',
    ),
  ];

  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // المشهد يتحرك وحده كل ثانيتين حتى يرى الزائر الفكرة حية.
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % _frames.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (sceneData, caption) = _frames[_index];
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const _VisualCardHeader(),
          const SizedBox(height: 16),
          VisualSceneView(
            scene: VisualScene(kind: 'intervals', data: sceneData),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Text(
              caption,
              key: ValueKey(_index),
              textAlign: TextAlign.center,
              style: _body(16, color: _ink, weight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (var i = 0; i < _frames.length; i++)
                Container(
                  width: i == _index ? 26 : 10,
                  height: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: i == _index ? _lime : _gray3,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ترويسة كارت الشرح: العنوان يمينًا وكبسولة النتيجة الليمونية يسارًا.
class _VisualCardHeader extends StatelessWidget {
  const _VisualCardHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'مشهد حي من مسألة حقيقية — اختيار الأنشطة 1846E',
            overflow: TextOverflow.ellipsis,
            style: _body(16, color: _ink, weight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: _lime,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              'LIVE SCENE',
              style: _mono(13, color: _ink),
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// الأرقام وكبسولات الموضوعات
// -----------------------------------------------------------------------------

/// ثلاثة أرقام في المنتصف ثم صف كبسولات الموضوعات البيضاء بنقط
/// ليمونية، كما في الفريم أسفل كارت الشرح البصري.
class _StatsAndTopics extends StatelessWidget {
  const _StatsAndTopics({required this.isMobile});

  final bool isMobile;

  static const List<String> _topics = <String>[
    'DP',
    'Graphs',
    'Greedy',
    'Trees',
    'Strings',
    'Math',
    'Data Structures',
    'Binary Search',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.center,
          spacing: isMobile ? 36 : 110,
          runSpacing: 20,
          children: const <Widget>[
            _HeroStat(number: '128+', label: 'مسألة بشرح بصري'),
            _HeroStat(number: '4', label: 'خطوات لكل شرح'),
            _HeroStat(number: '24/7', label: 'سباق شبح متاح'),
          ],
        ),
        SizedBox(height: isMobile ? 28 : 40),
        // كبسولات الموضوعات؛ Wrap يلفّها لصف ثانٍ على العروض
        // الضيقة، وكل كبسولة بسطر واحد لا ينكسر.
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            for (final String topic in _topics) _TopicPill(topic),
          ],
        ),
      ],
    );
  }
}

/// رقم ضخم ووصفه تحته، في صف أرقام الهيرو.
class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(number, style: _heading(38, height: 1)),
        ),
        const SizedBox(height: 6),
        Text(label, style: _body(14, color: _gray2)),
      ],
    );
  }
}

/// كبسولة موضوع بيضاء بنقطة ليمونية واسم الموضوع بالإنجليزية.
class _TopicPill extends StatelessWidget {
  const _TopicPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: _lime,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              label,
              softWrap: false,
              style: _mono(14, color: _ink),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// المميزات الست
// -----------------------------------------------------------------------------

/// بيانات بطاقة ميزة واحدة: رقمها وعنوانها ووصفها وتاجها الإنجليزي.
class _Feature {
  const _Feature(this.number, this.title, this.description, this.tag);

  final String number;
  final String title;
  final String description;
  final String tag;
}

/// قسم المميزات: ست بطاقات بيضاء في شبكة 3×2 على الواسعة،
/// وعمودين على المتوسطة، وعمود واحد على الجوال.
class _Features extends StatelessWidget {
  const _Features({
    required this.isWide,
    required this.isMobile,
    required this.contentWidth,
  });

  final bool isWide;
  final bool isMobile;
  final double contentWidth;

  static const List<_Feature> _features = <_Feature>[
    _Feature(
      '01',
      'الشرح البصري المتحرك',
      'المسألة تتقسم ٤ خطوات: معنى النص، الموديل، ليه الطريقة دي، '
          'والتنفيذ — برسم متحرك لكل خطوة.',
      '4 STEPS',
    ),
    _Feature(
      '02',
      'مساحة كود متكاملة',
      'المسألة والمحرر والتلميحات وحالة النجاح في شاشة واحدة، '
          'بـ ٤ لغات وتشغيل على الأمثلة.',
      'C++ · PY · JAVA',
    ),
    _Feature(
      '03',
      'تحليل الأداء',
      'بعد كل محاولة: النتيجة والوقت والمحاولات والموضوعات، '
          'وتقرير يوريك قوي في إيه وضعيف في إيه.',
      'REPORT',
    ),
    _Feature(
      '04',
      'سباق الشبح',
      'اتسابق مع شبح ذكاء اصطناعي تحت ضغط الوقت، وخد تقرير '
          'مفصل بعد السباق.',
      'GHOST RACE',
    ),
    _Feature(
      '05',
      'التدريب المنظم',
      'خطة على حسب مستواك وساعاتك، ومحاكاة بضغط المسابقة الحقيقية.',
      'PLAN',
    ),
    _Feature(
      '06',
      'الكوتش والفريق',
      'الكوتش يدعي الطلاب ويشوف مين متأخر في إيه — من غير ما '
          'يشوف الكود قبل التسليم.',
      'TEAM',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // عدد الأعمدة حسب العرض، وعرض البطاقة محسوب من عرض المحتوى
    // بعد خصم الفراغات حتى تتوزع الشبكة دون فيض.
    final int columns = isWide ? 3 : (isMobile ? 1 : 2);
    const double gap = 20;
    final double cardWidth = (contentWidth - gap * (columns - 1)) / columns;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _SectionHeader(
          eyebrow: 'FEATURES',
          title: 'كل اللي تحتاجه عشان تتقدم في ICPC',
          description: 'مش مجرد مسائل وحلول — منظومة كاملة: افهم، '
              'اتدرب، اتسابق، وحلّل أداءك خطوة بخطوة.',
          isMobile: isMobile,
        ),
        SizedBox(height: isMobile ? 28 : 44),
        Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            for (int i = 0; i < _features.length; i++)
              SizedBox(
                width: cardWidth,
                child: _FeatureCard(
                  feature: _features[i],
                  // الدوائر تتناوب ليموني/لافندر كما في الفريم.
                  lime: i.isEven,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// بطاقة ميزة بيضاء: دائرة مرقّمة أعلى اليمين، وعنوان ووصف،
/// وتاج إنجليزي صغير أسفل اليسار.
class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature, required this.lime});

  final _Feature feature;
  final bool lime;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _NumberCircle(feature.number, lime: lime),
          const SizedBox(height: 22),
          Text(feature.title, style: _heading(23)),
          const SizedBox(height: 10),
          Text(feature.description, style: _body(15)),
          const SizedBox(height: 22),
          // التاج على الطرف الأيسر من البطاقة كما في الفريم.
          Align(
            alignment: Alignment.centerLeft,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(feature.tag, style: _mono(12)),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// إزاي Slovac بيشتغل؟ — بانل أسود بخط زمني
// -----------------------------------------------------------------------------

/// بيانات خطوة واحدة في الخط الزمني: رقمها وعنوانها ووصفها.
class _Step {
  const _Step(this.number, this.title, this.description, this.lime);

  final String number;
  final String title;
  final String description;
  final bool lime;
}

/// بانل أسود مدوّر فيه أربع خطوات على خط زمني أفقي، ودائرة لافندر
/// كبيرة تخرج من الركن العلوي الأيمن كما في الفريم. على الجوال
/// تتحول الخطوات لقائمة عمودية.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.isWide, required this.isMobile});

  final bool isWide;
  final bool isMobile;

  static const List<_Step> _steps = <_Step>[
    _Step(
      '1',
      'حدد مستواك',
      'هاندلك وساعاتك المتاحة، وأول خطة تتولد على مقاسك.',
      true,
    ),
    _Step(
      '2',
      'افهم بصريًا',
      'كل مسألة بشرح متحرك قبل ما تشوف أي كود.',
      false,
    ),
    _Step(
      '3',
      'اكتب وجرّب',
      'شغّل على الأمثلة، خد تلميحات بالتدريج، وسلّم.',
      true,
    ),
    _Step(
      '4',
      'حلّل واتسابق',
      'تقرير أداء وسباقات شبح ترفع مستواك كل أسبوع.',
      true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(40),
      child: Container(
        color: _ink,
        child: Stack(
          children: <Widget>[
            // دائرة لافندر ديكورية تخرج من الركن العلوي الأيمن.
            Positioned(
              right: -120,
              top: -150,
              child: Container(
                width: 240,
                height: 240,
                decoration: const BoxDecoration(
                  color: _lavender,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isMobile ? 26 : 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _SectionHeader(
                    eyebrow: 'HOW IT WORKS',
                    title: 'إزاي Slovac بيشتغل؟',
                    isMobile: isMobile,
                    onDark: true,
                  ),
                  SizedBox(height: isMobile ? 32 : 52),
                  if (isWide)
                    // خط زمني أفقي: خط رفيع خلف الدوائر المرقّمة.
                    Stack(
                      children: <Widget>[
                        Positioned(
                          top: 25,
                          left: 40,
                          right: 40,
                          child: Container(height: 2, color: _darkPill),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            for (final _Step step in _steps)
                              Expanded(child: _StepColumn(step: step)),
                          ],
                        ),
                      ],
                    )
                  else
                    Column(
                      children: <Widget>[
                        for (final _Step step in _steps) ...<Widget>[
                          _StepRow(step: step),
                          const SizedBox(height: 24),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// خطوة في الخط الزمني الأفقي: دائرة مرقّمة وعنوان ووصف تحتها.
class _StepColumn extends StatelessWidget {
  const _StepColumn({required this.step});

  final _Step step;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _NumberCircle(step.number, lime: step.lime, size: 52),
          const SizedBox(height: 18),
          Text(
            step.title,
            style: _heading(21, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(step.description, style: _body(14, color: _gray3)),
        ],
      ),
    );
  }
}

/// خطوة في القائمة العمودية على الجوال: دائرة بجانب النص.
class _StepRow extends StatelessWidget {
  const _StepRow({required this.step});

  final _Step step;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _NumberCircle(step.number, lime: step.lime, size: 48),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                step.title,
                style: _heading(20, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(step.description, style: _body(14, color: _gray3)),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// الشرح البصري: خطوات وكارت أعمدة وكارت كود
// -----------------------------------------------------------------------------

/// قسم الشرح البصري: عمود خطوات يمينًا، والمشهد الحي وتحته كارت كود يسارًا.
class _VisualExplanation extends StatelessWidget {
  const _VisualExplanation({required this.isWide, required this.isMobile});

  final bool isWide;
  final bool isMobile;

  static const List<String> _steps = <String>[
    'معنى النص: إيه المطلوب بالظبط؟',
    'الموديل: تحويل المسألة لصورة أوضح',
    'ليه الطريقة دي؟ مبرر كل اختيار',
    'التنفيذ: كود مرجعي وأخطاء شائعة',
  ];

  @override
  Widget build(BuildContext context) {
    final Widget stepsColumn = Column(
      children: <Widget>[
        for (int i = 0; i < _steps.length; i++) ...<Widget>[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 20,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: i.isEven ? _lime : _lavender,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _steps[i],
                    style: _body(
                      16,
                      color: _ink,
                      weight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );

    final Widget visualColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // نفس المشهد الحي المتحرك، لا أعمدة زخرفية.
        const _VisualCard(),
        const SizedBox(height: 16),
        const _CodeCard(),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _SectionHeader(
          eyebrow: 'VISUAL EXPLANATION',
          title: 'مش هتتخيل الحل. هتشوفه.',
          description: 'كل خطوة في الشرح ليها رسم متحرك، وفي الآخر '
              'الكود المرجعي والأخطاء اللي بيقع فيها معظم الناس.',
          isMobile: isMobile,
        ),
        SizedBox(height: isMobile ? 28 : 44),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // في RTL أول عمود يمينًا: كبسولات الخطوات.
              Expanded(flex: 5, child: stepsColumn),
              const SizedBox(width: 28),
              Expanded(flex: 6, child: visualColumn),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              stepsColumn,
              const SizedBox(height: 12),
              visualColumn,
            ],
          ),
      ],
    );
  }
}

/// كارت الكود الأسود: سطرا كود بخط أحادي المسافة وليبل لغة لافندر.
class _CodeCard extends StatelessWidget {
  const _CodeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 24),
      decoration: BoxDecoration(
        color: _ink,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // الكود دائمًا LTR ومحاذى يسارًا كالمحررات.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'for (int i = 1; i <= n; i++)',
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.7,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '  dp[i] = max(dp[i-1], dp[i-2] + a[i]);',
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.7,
                    color: _lime,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text('C++17', style: _mono(12, color: _lavender)),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// شريط الأرقام الليموني
// -----------------------------------------------------------------------------

/// بانل ليموني بعرض المحتوى فيه أربعة أرقام بفواصل رفيعة،
/// ويتحول لشبكة 2×2 على الجوال.
class _LimeStats extends StatelessWidget {
  const _LimeStats({required this.isMobile});

  final bool isMobile;

  static const List<(String, String)> _stats = <(String, String)>[
    ('128+', 'مسألة بشرح بصري'),
    ('4', 'خطوات لكل شرح'),
    ('4', 'لغات برمجة'),
    ('24/7', 'سباق شبح متاح'),
  ];

  @override
  Widget build(BuildContext context) {
    Widget stat((String, String) item) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(item.$1, style: _heading(40, height: 1)),
          ),
          const SizedBox(height: 6),
          Text(
            item.$2,
            style: _body(14, color: _ink, weight: FontWeight.w600),
          ),
        ],
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 40,
        vertical: isMobile ? 28 : 36,
      ),
      decoration: BoxDecoration(
        color: _lime,
        borderRadius: BorderRadius.circular(36),
      ),
      child: isMobile
          ? Wrap(
              alignment: WrapAlignment.spaceAround,
              spacing: 24,
              runSpacing: 24,
              children: <Widget>[
                for (final (String, String) item in _stats)
                  SizedBox(width: 130, child: stat(item)),
              ],
            )
          : Row(
              children: <Widget>[
                for (int i = 0; i < _stats.length; i++) ...<Widget>[
                  Expanded(child: stat(_stats[i])),
                  // فاصل رفيع بين الأرقام ما عدا بعد الأخير.
                  if (i < _stats.length - 1)
                    Container(
                      width: 1,
                      height: 56,
                      color: _ink.withValues(alpha: 0.18),
                    ),
                ],
              ],
            ),
    );
  }
}

// -----------------------------------------------------------------------------
// الكوتش والفريق
// -----------------------------------------------------------------------------

/// بيانات عضو فريق في كارت التقدم: اسمه ونسبته ولون شريط تقدمه.
class _Member {
  const _Member(this.name, this.percent, this.barColor, this.avatarColor);

  final String name;
  final int percent;
  final Color barColor;
  final Color avatarColor;
}

/// قسم الكوتش والفريق: كارت لافندر تسويقي يمينًا وكارت أبيض
/// بتقدم أعضاء الفريق وأشرطة تقدمهم يسارًا كما في الفريم.
class _CoachAndTeam extends StatelessWidget {
  const _CoachAndTeam({required this.isWide, required this.isMobile});

  final bool isWide;
  final bool isMobile;

  static const List<_Member> _members = <_Member>[
    _Member('صهيب', 86, _ink, _lime),
    _Member('ميرون', 74, _lavender, _lavender),
    _Member('حنين', 92, _ink, _lime),
    _Member('عبد الباقي', 68, _lavender, _lavender),
  ];

  @override
  Widget build(BuildContext context) {
    final Widget lavenderCard = Container(
      padding: EdgeInsets.all(isMobile ? 26 : 36),
      decoration: BoxDecoration(
        color: _lavender,
        borderRadius: BorderRadius.circular(36),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'شوف الصورة كاملة من غير ما تفتح كود حد.',
            style: _heading(isMobile ? 26 : 32),
          ),
          const SizedBox(height: 14),
          Text(
            'لوحة للكوتش فيها تقدم الفريق، الموضوعات الضعيفة، ومين '
            'محتاج دفعة — والتفاصيل بتظهر بعد التسليم بس.',
            style: _body(16, color: _ink.withValues(alpha: 0.75)),
          ),
          const SizedBox(height: 26),
          _PillButton(
            label: 'اعمل فريقك',
            background: _ink,
            foreground: Colors.white,
            onPressed: () => context.go(AppRoutes.team),
          ),
        ],
      ),
    );

    final Widget progressCard = Container(
      padding: EdgeInsets.all(isMobile ? 26 : 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('تقدم الفريق هذا الأسبوع', style: _heading(22)),
          const SizedBox(height: 24),
          for (final _Member member in _members) ...<Widget>[
            _MemberRow(member: member),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _SectionHeader(
          eyebrow: 'COACH & TEAM',
          title: 'للكوتش والفريق كمان',
          description: 'تابع تقدم كل طالب والموضوعات اللي متأخر فيها، '
              'مع احترام خصوصية الكود قبل التسليم.',
          isMobile: isMobile,
        ),
        SizedBox(height: isMobile ? 28 : 44),
        if (isWide)
          // IntrinsicHeight يجعل الكارتين بنفس الارتفاع داخل قائمة
          // التمرير دون فرض ارتفاع لا نهائي على الصف.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // في RTL أول كارت يمينًا: الكارت اللافندر.
                Expanded(child: lavenderCard),
                const SizedBox(width: 24),
                Expanded(child: progressCard),
              ],
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              lavenderCard,
              const SizedBox(height: 20),
              progressCard,
            ],
          ),
      ],
    );
  }
}

/// صف عضو فريق: أفاتار ملون واسم يمينًا ونسبة يسارًا وشريط تقدم.
class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member});

  final _Member member;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: member.avatarColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                member.name.characters.first,
                style: _body(
                  15,
                  color: _ink,
                  weight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              member.name,
              style: _body(16, color: _ink, weight: FontWeight.w700),
            ),
            const Spacer(),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '${member.percent}%',
                style: _body(15, color: _gray2, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // شريط التقدم يمتلئ من اليمين (بداية RTL) بنسبة العضو.
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 10,
            color: _bg,
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: member.percent / 100,
              child: Container(color: member.barColor),
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// الأسئلة الشائعة
// -----------------------------------------------------------------------------

/// بيانات سؤال شائع: السؤال وجوابه.
class _FaqItem {
  const _FaqItem(this.question, this.answer);

  final String question;
  final String answer;
}

/// قسم الأسئلة الشائعة: ثلاث بطاقات بيضاء بدائرة «؟» متناوبة الألوان.
class _Faq extends StatelessWidget {
  const _Faq({required this.isMobile});

  final bool isMobile;

  static const List<_FaqItem> _items = <_FaqItem>[
    _FaqItem(
      'هل Slovac مناسب للمبتدئين؟',
      'أيوه — أول خطوة بعد التسجيل تحديد مستواك وساعاتك، '
          'والخطة بتتبني على كده.',
    ),
    _FaqItem(
      'إيه سباق الشبح؟',
      'سباق ضد شبح ذكاء اصطناعي بيحاكي منافس حقيقي، وبعده '
          'تقرير بأدائك وسرعتك.',
    ),
    _FaqItem(
      'الكوتش يقدر يشوف الكود بتاعي؟',
      'لا — الكوتش يشوف التقدم والموضوعات بس، والكود بيظهر '
          'بعد التسليم.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _SectionHeader(
          eyebrow: 'FAQ',
          title: 'أسئلة بتتسأل كتير',
          isMobile: isMobile,
        ),
        SizedBox(height: isMobile ? 28 : 44),
        for (int i = 0; i < _items.length; i++) ...<Widget>[
          Container(
            padding: EdgeInsets.all(isMobile ? 22 : 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _NumberCircle('؟', lime: i.isEven, size: 48),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(_items[i].question, style: _heading(20)),
                      const SizedBox(height: 8),
                      Text(_items[i].answer, style: _body(15)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// الدعوة الأخيرة والفوتر
// -----------------------------------------------------------------------------

/// بانل الدعوة الأخير الأسود: دائرة لافندر من الركن العلوي الأيمن
/// فيها بادج الشعار، ونصف دائرة ليمونية من الأسفل يسارًا، وعنوان
/// ووصف وزرّا بدء كما في الفريم.
class _FinalCta extends StatelessWidget {
  const _FinalCta({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(40),
      child: Container(
        color: _ink,
        child: Stack(
          children: <Widget>[
            // دائرة لافندر تخرج من الركن العلوي الأيمن وبها بادج S.
            Positioned(
              right: -150,
              top: -160,
              child: Container(
                width: 240,
                height: 240,
                decoration: const BoxDecoration(
                  color: _lavender,
                  shape: BoxShape.circle,
                ),
                child: Align(
                  alignment: const Alignment(-0.55, 0.55),
                  child: Container(
                    width: 54,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _lime,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const SlovacLogo(size: 34),
                  ),
                ),
              ),
            ),
            // نصف دائرة ليمونية كبيرة تخرج من الأسفل يسارًا.
            Positioned(
              left: -110,
              bottom: -150,
              child: Container(
                width: 280,
                height: 280,
                decoration: const BoxDecoration(
                  color: _lime,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isMobile ? 28 : 52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'جاهز تبدأ أول سباق شبح؟',
                    style: _heading(
                      isMobile ? 30 : 46,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'اعمل حسابك، حدد مستواك، وخد أول خطة تدريب في دقائق.',
                    style: _body(isMobile ? 15 : 17, color: _gray3),
                  ),
                  const SizedBox(height: 30),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: <Widget>[
                      _PillButton(
                        label: 'ابدأ مجانًا',
                        background: _lime,
                        foreground: _ink,
                        onPressed: () => context.go(AppRoutes.createAccount),
                      ),
                      _PillButton(
                        label: 'شوف الشرح',
                        background: _darkPill,
                        foreground: Colors.white,
                        onPressed: () => context.go(AppRoutes.problems),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// فوتر أسود بعرض الشاشة كاملًا: الشعار والوصف يمينًا، وثلاثة
/// أعمدة روابط بعناوين ليمونية، وسطر حقوق صغير أسفل اليسار.
class _Footer extends StatelessWidget {
  const _Footer({required this.isWide, required this.isMobile});

  final bool isWide;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final Widget brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _lime,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const SlovacLogo(size: 24),
            ),
            const SizedBox(width: 10),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                'Slovac',
                style: GoogleFonts.cairo(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Text(
            'منصة تدريب ICPC بالشرح البصري وسباقات الشبح.',
            style: _body(15, color: _gray3),
          ),
        ),
      ],
    );

    final List<Widget> columns = <Widget>[
      const _FooterColumn(
        title: 'المنصة',
        links: <(String, String)>[
          ('المسائل', AppRoutes.problems),
          ('التدريب', AppRoutes.training),
          ('سباق الشبح', AppRoutes.race),
        ],
      ),
      const _FooterColumn(
        title: 'الحساب',
        links: <(String, String)>[
          ('تسجيل الدخول', AppRoutes.signIn),
          ('إنشاء حساب', AppRoutes.createAccount),
          ('إعداد الحساب', AppRoutes.onboarding),
        ],
      ),
      const _FooterColumn(
        title: 'الفريق',
        links: <(String, String)>[
          ('الكوتش', AppRoutes.team),
          ('التحليل', AppRoutes.analysis),
          ('قواعد التصميم', AppRoutes.designRules),
        ],
      ),
    ];

    return Container(
      color: _ink,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 56,
        vertical: isMobile ? 36 : 52,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 2, child: brand),
                    for (final Widget column in columns)
                      Expanded(child: column),
                  ],
                )
              else ...<Widget>[
                brand,
                const SizedBox(height: 36),
                Wrap(
                  spacing: 48,
                  runSpacing: 32,
                  children: columns,
                ),
              ],
              const SizedBox(height: 44),
              // سطر الحقوق أسفل اليسار كما في الفريم.
              Align(
                alignment: Alignment.centerLeft,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '© 2026 Slovac — ICPC Training',
                    style: _body(13, color: _gray3),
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

/// عمود روابط في الفوتر: عنوان ليموني وروابط بيضاء تحته.
class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.links});

  final String title;
  final List<(String, String)> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: _heading(17, color: _lime)),
        const SizedBox(height: 16),
        for (final (String label, String route) in links) ...<Widget>[
          InkWell(
            onTap: () => context.go(route),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                label,
                style: _body(15, color: Colors.white, height: 1.3),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
