import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/pill_badge.dart';
import '../../../../core/widgets/slo_mascot.dart';
import '../../../../core/widgets/slovac_logo.dart';

/// Main splash: black stage, S-track logo, Slo, loading bar,
/// then auto-navigate to Landing. Tap / button skips.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _progress.forward();
    _timer = Timer(const Duration(milliseconds: 2400), _goLanding);
  }

  void _goLanding() {
    if (mounted) context.go(AppRoutes.landing);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: GestureDetector(
        onTap: _goLanding,
        child: Stack(
          children: [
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
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SlovacLogo(size: 120, onDark: true),
                      const SizedBox(height: 8),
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
                      const SloMascot(size: 150, bodyColor: Colors.white),
                      const SizedBox(height: 28),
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
                      SizedBox(
                        width: 320,
                        child: AnimatedBuilder(
                          animation: _progress,
                          builder: (context, _) {
                            final pct = (_progress.value * 100).round();
                            return Column(
                              children: [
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

  Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
