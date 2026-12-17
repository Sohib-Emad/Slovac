import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/slo_mascot.dart';

/// Page not found (404) with Slo.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SloMascot(size: 170),
              const SizedBox(height: 12),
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
              Text(
                'الصفحة دي مش موجودة… سلو دّور عليها في كل حتة!',
                style: TextStyle(color: context.subText, fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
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
