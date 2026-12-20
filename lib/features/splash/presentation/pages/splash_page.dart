// =============================================================================
// Splash screen for the Slovac platform
// -----------------------------------------------------------------------------
// The first screen the user sees: a black stage with the S logo as a race track,
// the ghost Slo, VISUAL / CODE / RACE badges, and an animated loading bar.
// After the timer ends the screen moves automatically to the landing page, and the user can
// skip the wait by tapping anywhere or with the "Skip" button.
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
/// Black splash screen with the Slovac identity.
///
/// Shows the logo, Slo, and the loading bar, then moves automatically to the landing
/// page after about 2.4 seconds, or immediately on tap or pressing "Skip".
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.signedInOverride});

  /// Injected sign-in state for tests only; null means the real state.
  final bool? signedInOverride;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

// Screen state: responsible for the loading-bar animation and the automatic-transition timer.
class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  // Loading-bar animation controller: moves from 0 to 1 over 2200 milliseconds,
  // ending a little before the transition so the user sees the bar complete.
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  // Automatic-transition timer; kept here so we can cancel it when the screen
  // closes early, so no navigation happens after it disappears.
  Timer? _timer;

  @override
  // When the screen appears: we start the bar animation and set the transition after 2400 milli-
  // seconds (200 milliseconds longer than the animation, to show 100% briefly).
  void initState() {
    super.initState();
    _progress.forward();
    _timer = Timer(const Duration(milliseconds: 2400), _goLanding);
  }

  // Moving to the landing page while replacing the current screen in the navigation
  // stack (go), so the back button does not return to the splash screen. We check
  // mounted because the timer may fire after the screen has already been left.
  void _goLanding() {
    if (!mounted) return;
    // A signed-in user opens directly on the dashboard, and a visitor on the landing page.
    final signedIn = widget.signedInOverride ??
        (SupabaseConfig.isReady && SupabaseConfig.isSignedIn);
    context.go(signedIn ? AppRoutes.dashboard : AppRoutes.landing);
  }

  @override
  // Cleaning up resources when the screen is removed: cancelling the timer and disposing the controller.
  void dispose() {
    _timer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Black (ink) background making the logo, lime, and lavender stand out clearly.
    return Scaffold(
      backgroundColor: AppColors.ink,
      // Tapping anywhere on the screen skips the wait and moves immediately to the landing page.
      body: GestureDetector(
        onTap: _goLanding,
        child: Stack(
          children: [
            // Two large decorative circles partly extending beyond the screen edges:
            // lime at the top and lavender at the bottom, behind the content.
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
            // Main content in the center, inside the safe area away
            // from notches and the status bar.
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // The logo large, in its version for dark backgrounds.
                      const SlovacLogo(size: 120, onDark: true),
                      const SizedBox(height: 8),
                      // Platform name in English, so it is shown in explicit LTR
                      // direction so the Arabic RTL UI direction does not affect it.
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
                      // Slo, the mascot ghost, with a white body suiting the black background.
                      const SloMascot(size: 150, bodyColor: Colors.white),
                      const SizedBox(height: 28),
                      // The three badges summarizing the platform idea: visual explanation,
                      // code, and racing the ghost. Wrap wraps them to a new line when
                      // the screen is narrow instead of overflowing the edges.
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
                      // Fixed-width loading bar: AnimatedBuilder rebuilds
                      // only this part with every tick of the animation controller, without
                      // rebuilding the whole screen.
                      SizedBox(
                        width: 320,
                        child: AnimatedBuilder(
                          animation: _progress,
                          builder: (context, _) {
                            // Converting the animation value (0..1) into a whole percentage.
                            final pct = (_progress.value * 100).round();
                            return Column(
                              children: [
                                // The "LOADING" and percentage row in LTR direction because
                                // the text and number are English/tabular.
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
                                // Clipping the bar ends with a very large radius
                                // so it looks like a fully rounded pill.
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
                      // Explicit skip button for someone who does not want to wait and does not know that
                      // tapping anywhere also works.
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

  // Small helper function to build a decorative circle with a given color and size, so we do not
  // repeat the same container twice above.
  Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
