// ==========================================================================
// File: shared scaffold for the auth screens and its tools
// --------------------------------------------------------------------------
// Purpose: everything the four auth screens share in one place, matching
// the Figma frames: a huge black card on the left (logo, marketing title,
// topic circles, and chart columns), and a white card on the right holding
// the screen's form aligned right (RTL). On mobile the black card
// turns into a compact top section with the form below it.
// The file also includes the field validators, the input field, the black button,
// the password-strength bar, and the error banner, so they are not repeated on every screen.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:slovac/core/theme/app_colors.dart';

// ---------------------------------------------------------------------------
// Shared form validators (Egyptian Arabic messages).
// ---------------------------------------------------------------------------
// Shared validators for the auth form fields: each function returns null when
// the input is valid, or an error message shown under the field when it is not. The UI messages
// stay in Egyptian dialect as they are, and validation here is format-only (shape and length); real
// validation of the data is the server's responsibility later.

// Simplified pattern for an email address: letters and dots before @ and a domain after it.
final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$');

/// Email validation: required, roughly in name@domain.tld format.
String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'اكتب البريد الإلكتروني';
  if (!_emailPattern.hasMatch(email)) return 'البريد شكله مش مظبوط';
  return null;
}

/// Password validation at sign-in: required, at least 6 characters.
String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'اكتب كلمة المرور';
  if (password.length < 6) return 'كلمة المرور لازم تكون 6 حروف على الأقل';
  return null;
}

/// Validation of a new password (create account / reset) as in Figma:
/// at least 8 characters, containing a digit and an uppercase letter.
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

/// Name validation: required, and spaces alone are not enough.
String? validateName(String? value) {
  if ((value?.trim() ?? '').isEmpty) return 'اكتب اسمك الكامل';
  return null;
}

/// Codeforces handle validation: required, only Latin letters, digits, underscores,
/// dots, or hyphens, and at least 3 characters.
String? validateHandle(String? value) {
  final handle = value?.trim() ?? '';
  if (handle.isEmpty) return 'اكتب الهاندل بتاعك على Codeforces';
  if (!RegExp(r'^[A-Za-z0-9_.-]{3,}$').hasMatch(handle)) {
    return 'الهاندل شكله مش مظبوط';
  }
  return null;
}

/// Builds a confirm-password validator bound to the original field.
/// Builds a validator for the "confirm password" field that compares its value
/// with the original password at submit time, catching any difference between them.
String? Function(String?) confirmPasswordValidator(
  TextEditingController passwordController,
) {
  return (value) {
    if ((value ?? '').isEmpty) return 'أكّد كلمة المرور';
    if (value != passwordController.text) return 'كلمتا المرور مش زي بعض';
    return null;
  };
}

/// Reset-code validation: exactly 6 digits, no more and no less.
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
// The shared scaffold for the four screens with the same Figma layout: a huge black card
// on the left and a white form card on the right, on a very light gray
// background. The black card's content has a fixed shape across the four screens (topic
// circles and columns); only its title and description change from screen to screen.

/// A unified visual scaffold for the four auth screens so they look like one family.
///
/// [heroTitle] and [heroSubtitle] are the black card's texts, [title] and [subtitle] are
/// the form card's title and description, and [child] is the form fields and buttons.
/// [headerBadge] is an optional element above the title (the "?" circle on the forgot-
/// password screen, for example).
class AuthScaffold extends StatelessWidget {
  /// The huge black-card title, e.g. "Your return to training starts here."
  final String heroTitle;

  /// The gray descriptive line under the black-card title.
  final String heroSubtitle;

  /// The form-card title, e.g. "Sign in".
  final String title;

  /// The small descriptive line under the form title.
  final String subtitle;

  /// Optional badge above the form title (the "?" circle, for example).
  final Widget? headerBadge;

  /// The form content itself: the fields, the button, and the links below them.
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
            // Wide screens: the black card on the left at nearly full height,
            // and the form card on the right, vertically centered.
            if (constraints.maxWidth >= 900) {
              // Height responsiveness: on windows shorter than the Figma frame
              // (1024) we reduce the padding and gap and scale down the black card's
              // content by a single factor so the columns below it are not clipped.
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
                  // The layout itself is left-to-right so the black card stays
                  // on the left and the form on the right as in Figma, while
                  // each card's inner content is RTL as usual.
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
            // Mobile (390, for example): the black card is a compact top section,
            // the form card is below it, and everything is scrollable.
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

/// The huge black card: logo at the top right, the huge white title,
/// the descriptive line, then the overlapping topic circles, and the small chart columns
/// at the bottom. Fixed shape across the four screens; only the title
/// and description change. [compact] scales everything down for the mobile top version.
class _HeroPanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool compact;

  /// Scale factor for the card content on screens shorter/narrower than the Figma
  /// frame, so the composition stays complete without clipping.
  final double scale;

  const _HeroPanel({
    required this.title,
    required this.subtitle,
    this.compact = false,
    this.scale = 1,
  });

  @override
  Widget build(BuildContext context) {
    // One scale factor for all elements; 1 at the full Figma size.
    final s = scale;
    return Container(
      padding: EdgeInsets.all(compact ? 24 : 44 * s),
      decoration: BoxDecoration(
        // The identity black in both modes always; in dark mode we add a light
        // border so the card separates from the dark background.
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(compact ? 28 : 36 * s + 8),
        border: context.isDark
            ? Border.all(color: Colors.white.withValues(alpha: 0.14))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The logo at the top right: an S mark in a lime rounded square,
          // with the Slovac name in white beside it (the first item in RTL is the rightmost).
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
          // The huge white title aligned right as in Figma.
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
          // Flexible space pushing the circles and columns to the bottom of the card on wide
          // screens; on mobile, a small fixed distance.
          if (compact) const SizedBox(height: 8) else const Spacer(),
          _TopicCircles(scale: s),
          SizedBox(height: compact ? 16 : 36 * s),
          _MiniBars(scale: s),
        ],
      ),
    );
  }
}

/// The fixed overlapping topic circles on the four screens: a large lavender
/// "64 DP", a smaller lime "23 Greedy" overlapping it from the bottom left,
/// and white text "41 Graphs" to their left.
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
          // The large lavender circle on the right.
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
          // The white text "41 Graphs" to the left of the lavender circle.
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
          // The smaller lime circle overlapping the lavender one from below,
          // drawn after it so it appears above it in the overlap region.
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

/// One topic circle: a huge number with the topic name below it, in dark text over
/// the light color (lime or lavender).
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

/// The small chart columns at the bottom of the black card: dark gray, lime,
/// and lavender, aligned right and lined up on a single baseline.
class _MiniBars extends StatelessWidget {
  final double scale;

  const _MiniBars({required this.scale});

  @override
  Widget build(BuildContext context) {
    final s = scale;
    // (Height, color) for each column from left to right as in Figma;
    // null means the default dark gray over black.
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

/// The white form card with large rounded corners: an optional badge, then the title and descriptive
/// line aligned right, then the screen's fields in [child].
class _FormCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? headerBadge;
  final bool compact;

  /// Smaller padding and title on short windows so the action button shows
  /// without long scrolling.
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
        // White in light mode, and a dark card in dark mode (context.card).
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
// Shared form tools: the field, the black button, the links, and the strength bar.
// ---------------------------------------------------------------------------

/// Auth-screen input field as in Figma: a small label above the field,
/// a light-gray background, and medium rounded corners (16, not a full pill).
/// Password fields (obscure) get a show/hide button, and Latin-script
/// fields (email/handle/password) are written left to right.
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

  /// true for password fields: hides the text and adds the eye button.
  final bool obscure;

  /// true for Latin-script fields: writing and hint direction left to right.
  final bool latin;
  final TextInputType? keyboardType;

  /// Validator function: returns the error text or null if the input is valid.
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final void Function(String)? onFieldSubmitted;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

// Internal state: is the password currently hidden or visible, and
// the field key used to clear a shown error as soon as it is fixed.
class _AuthTextFieldState extends State<AuthTextField> {
  late bool _hidden = widget.obscure;
  final _fieldKey = GlobalKey<FormFieldState<String>>();

  @override
  Widget build(BuildContext context) {
    // The normal field border is light, lime when focused, and red on error.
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
          key: _fieldKey,
          controller: widget.controller,
          // Revalidate only once an error is already shown, so fixing
          // the field clears the message immediately without nagging
          // about a half-typed value before the first submit.
          onChanged: (_) {
            final field = _fieldKey.currentState;
            if (field?.hasError ?? false) field!.validate();
          },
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
            // Very light gray in light mode, and darker than the card in dark mode.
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
            // The eye button in password fields only; tapping toggles _hidden.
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

/// The primary action button on the auth screens: a black pill spanning the full form
/// width as in Figma (lime in dark mode so it stands out over
/// the dark card). While loading it is disabled and shows a spinner.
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
        // Passing null disables the button; we use that while loading.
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

/// Bottom link below the form as in Figma: a gray question with a bold dark
/// link beside it, aligned right (the RTL start).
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

/// A thin divider line inside the form card (between the button and the bottom link, for example).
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

/// The lime "ICPC Training" badge below the sign-in form as in Figma.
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

/// Password-strength bar as in Figma: a gray track that fills with lime from
/// the right as the password gets stronger, with a strength description below it (e.g. "Strong").
/// Listens to [controller], so it updates live while typing.
class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({super.key, required this.controller});

  final TextEditingController controller;

  // Strength score from 0 to 1: length 8+, a digit, an uppercase letter, and a lowercase letter or
  // a symbol or length 12+; each requirement is roughly a quarter of the bar.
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
    // Even a short password shows a small bar instead of complete emptiness.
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
        // Lime for strong, lavender for medium, and red for weak.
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
                  // The fill starts from the right (the RTL start) as in Figma.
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

/// One item in the password-requirements list (reset screen): a lime
/// checkmark inside a circle when the requirement is met, gray before it is met.
class PasswordRequirement extends StatelessWidget {
  const PasswordRequirement({
    super.key,
    required this.label,
    required this.met,
  });

  final String label;

  /// Is the requirement met in the password currently typed?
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
/// A light-red error banner shown above the form after the operation fails,
/// carrying the repository message as-is so the user knows what happened.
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
