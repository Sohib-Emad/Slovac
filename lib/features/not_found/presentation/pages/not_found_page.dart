// =============================================================================
// "Not found" page (404) for the Slovac platform
// -----------------------------------------------------------------------------
// Shown when opening an unknown link or route. Instead of a dry error message, Slo greets
// the user with a huge 404 number and a clear button returning them to the home page.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/slo_mascot.dart';

/// Page not found (404) with Slo.
/// 404 error page with the Slovac identity.
///
/// Shows the mascot Slo, a huge 404 number, a friendly message, and one button
/// to return to the landing page.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    // All content centered vertically and horizontally on screen, with padding protecting it from
    // the edges on narrow screens.
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Slo large as a friendly face for the page instead of a traditional error icon.
              const SloMascot(size: 170),
              const SizedBox(height: 12),
              // The 404 number huge in Cairo font, in explicit LTR direction because it is a tabular
              // number that must not be affected by the Arabic UI direction.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '404',
                  style: GoogleFonts.cairo(
                    fontSize: 110,
                    fontWeight: FontWeight.w900,
                    height: 1,
                    color: context.text,
                  ),
                ),
              ),
              // A light message explaining what happened without scary technical terms.
              Text(
                'الصفحة دي مش موجودة… سلو دّور عليها في كل حتة!',
                style: TextStyle(color: context.subText, fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              // The page's only action: return home while replacing
              // the current route (go) so the user does not go back to the wrong link.
              PrimaryButton(
                label: 'ارجع للرئيسية',
                icon: Icons.home_rounded,
                onPressed: () => context.go(AppRoutes.landing),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
