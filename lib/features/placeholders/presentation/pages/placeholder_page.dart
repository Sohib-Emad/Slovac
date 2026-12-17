import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/slo_mascot.dart';

/// Temporary stand-in for teammates' screens so navigation never crashes.
/// Each owner replaces their route's page on their own branch.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    required this.owner,
  });

  final String title;
  final String owner;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: BentoCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SloMascot(size: 110),
                  const SizedBox(height: 16),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'الشاشة دي لسه بتتبني — مسؤول عنها $owner.',
                    style: TextStyle(color: context.subText, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'ارجع للرئيسية',
                    onPressed: () => context.go(AppRoutes.landing),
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
