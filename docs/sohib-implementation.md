# Sohib's implementation — branch `sohib`

First Flutter implementation of Sohib's screens. The branch was updated from
`main` (PR #1) before starting, so README + `docs/screenshots` + assets are here.

## What's implemented

| Screen | Route | File |
|---|---|---|
| Main splash | `/` | `lib/features/splash/presentation/pages/splash_page.dart` |
| Landing (detailed) | `/landing` | `lib/features/landing/presentation/pages/landing_page.dart` |
| Sign in | `/sign-in` | `lib/features/auth/presentation/pages/sign_in_page.dart` |
| Create account | `/create-account` | `lib/features/auth/presentation/pages/create_account_page.dart` |
| Forgot password | `/forgot-password` | `lib/features/auth/presentation/pages/forgot_password_page.dart` |
| Reset password | `/reset-password` | `lib/features/auth/presentation/pages/reset_password_page.dart` |
| Design rules | `/design-rules` | `lib/features/design_rules/presentation/pages/design_rules_page.dart` |
| Page not found | (catch-all) | `lib/features/not_found/presentation/pages/not_found_page.dart` |

Teammates' screens (Dashboard, Problems, Problem statement, Code workspace,
Analysis, Race, Training, Team, Onboarding) are clearly-marked placeholders in
`lib/features/placeholders/` so navigation never crashes; each owner replaces
their page on their own branch.

## Structure

- `lib/main.dart`, `lib/app.dart` — entry, Arabic RTL locale, light/dark themes.
- `lib/core/theme/` — design tokens (`AppColors`) + `SlovacTheme`
  (Cairo headings, IBM Plex Sans Arabic body via `google_fonts`).
- `lib/core/widgets/` — `SlovacLogo` (S-track CustomPainter), `SloMascot`,
  `BentoCard`, `PrimaryButton`/`SecondaryButton`, `PillBadge`, `SlovacTextField`.
- `lib/core/router/` — `AppRoutes` + `AppRouter` (go_router, catch-all → 404).
- `lib/features/auth/` — feature-first: `domain/` repository contract,
  `data/` mock implementation, `presentation/` Cubit + pages.
- `assets/` — logo + splash SVG artwork.

## How to run

```bash
flutter pub get
flutter run          # Android / iOS / Web / Desktop
flutter analyze
flutter test
```

> Note: platform folders (`android/`, `ios/`, `web/`, …) are not committed yet.
> If they are missing in your checkout, generate them once with
> `flutter create . --project-name slovac` (it will not overwrite `lib/`).

## What's mocked

Auth runs against `MockAuthRepository`
(`lib/features/auth/data/repositories/mock_auth_repository.dart`) behind the
`AuthRepository` interface — swap in the real API implementation later without
touching UI/Cubit. Demo rules:

- Sign in fails when the password is exactly `wrong`.
- Create account fails when the email contains `taken`.
- Forgot password always succeeds; the demo reset code is `123456`.
- Reset password only accepts `123456`.

## Next steps

1. Generate/commit platform folders and run on device + web (390px check).
2. Bundle Cairo / IBM Plex Sans Arabic fonts as assets (offline) instead of
   `google_fonts` runtime fetching.
3. Real auth API + token storage + router auth guard.
4. Golden tests for these 8 screens (light/dark, desktop/mobile).
5. Merge teammates' screens from their branches, replacing placeholders.
