// اختبارات تجاوب: كل الشاشات المنشورة على مقاسات مختلفة دون فيض.
//
// الهدف التأكد أن لا شاشة تفيض أو تُقصّ على مقاس Figma (1440×1024)
// ولا على نافذة لابتوب أقصر (1280×720) ولا مقاس صغير (1024×600)
// ولا هاتف (390×844)، بعد إصلاح فيض كارت Auth الأسود والشريط
// الجانبي على النوافذ القصيرة.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/auth/presentation/pages/create_account_page.dart';
import 'package:slovac/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:slovac/features/auth/presentation/pages/reset_password_page.dart';
import 'package:slovac/features/auth/presentation/pages/sign_in_page.dart';
import 'package:slovac/features/design_rules/presentation/pages/design_rules_page.dart';
import 'package:slovac/features/landing/presentation/pages/landing_page.dart';
import 'package:slovac/features/not_found/presentation/pages/not_found_page.dart';
import 'package:slovac/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:slovac/features/problem_statement/presentation/pages/problem_statement_page.dart';
import 'package:slovac/features/problems/presentation/pages/problems_page.dart';
import 'package:slovac/features/team/presentation/pages/team_page.dart';
import 'package:slovac/features/training/presentation/pages/training_page.dart';
import 'package:slovac/features/workspace/presentation/pages/workspace_page.dart';

Widget _app(Widget page) {
  return MaterialApp(
    theme: SlovacTheme.light,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: page,
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  const sizes = <String, Size>{
    'figma': Size(1440, 1024),
    'laptop': Size(1280, 720),
    'small': Size(1024, 600),
    'phone': Size(390, 844),
  };

  const pages = <String, Widget>{
    'landing': LandingPage(),
    'sign-in': SignInPage(),
    'create-account': CreateAccountPage(),
    'forgot': ForgotPasswordPage(),
    'reset': ResetPasswordPage(),
    'design': DesignRulesPage(),
    'not-found': NotFoundPage(),
    'problems': ProblemsPage(),
    'statement': ProblemStatementPage(),
    'workspace': WorkspacePage(),
    'onboarding': OnboardingPage(),
    'training': TrainingPage(),
    'team': TeamPage(),
  };

  for (final page in pages.entries) {
    for (final size in sizes.entries) {
      testWidgets('${page.key} @ ${size.key} دون فيض', (tester) async {
        tester.view.physicalSize = size.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(page.value));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.runAsync(() => GoogleFonts.pendingFonts());
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
