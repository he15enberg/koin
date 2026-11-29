# Koin

A private, on-device expense tracker for Android. Koin reads your bank SMS, turns them into transactions, and shows where your money goes. Nothing leaves your phone: the release build doesn't even request internet access.

> **Status:** in active rebuild. The UI and features are being reworked screen by screen. The new SMS parser engine is on the `koin-parser-engine` branch.

## Stack

- Flutter 3.47 / Dart 3.8, GetX (state, navigation, DI)
- sqflite (local database), fl_chart (charts)
- SMS: `flutter_sms_inbox` (first-run import), `easy_sms_receiver` (live)

## Run

```bash
flutter pub get
flutter run            # Android device or emulator (SMS needs a real device)
flutter analyze        # must report no issues
flutter test
```

## Project layout

```
lib/
  common/        reusable widgets (K-prefixed: KAppBar, KTransactionBox…)
  data/local/    sqflite database, models, repositories
  features/      onboarding, home, transactions, profile (screens + controllers)
  services/      SMS engine and listeners
  utils/         AppColors, AppSizes, AppTexts, AppImages, theme, formatters, AppLogger
```

## Conventions

- **App-wide constants and utilities** use the `App…` prefix (`AppColors`, `AppTheme`).
- **Reusable widgets and theme classes** use `K…` (Koin), so they never clash with Flutter names.
- **Screens and controllers** have no prefix.
- **Logging:** use `AppLogger`, never `print`. Strict lints are enabled in `analysis_options.yaml`.
- **Privacy:** never commit real SMS or exports.
