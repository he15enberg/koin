# Koin

Private, on-device expense tracker for Android (Flutter). Reads bank SMS, turns them into
transactions, and shows spends, income, accounts, bills and budgets. UI and features follow
the axio app (light + dark themes), but with Koin's own branding. For personal use with friends
(sideloaded APK, not Play Store).

## Stack
- Flutter / Dart, GetX (state, navigation, DI)
- SQLite + drift (ORM), encrypted with SQLite3MultipleCiphers (key in Android Keystore)
- `packages/koin_engine`: pure Dart SMS parser engine (no Flutter, no DB)

## Structure
```
packages/koin_engine/   SMS → transactions, bills, balances (separate module, own tests)
lib/core/               app registries (categories, bank brands); theme/tokens move here in the redesign
lib/utils/              constants, theme, formatters, helpers, logger (legacy location)
lib/data/               drift tables, DAOs, repositories (the only code that touches the DB)
lib/ingestion/          SMS import / live listener / background handler → engine → DB
lib/features/<name>/    screens/, widgets/, controllers/ per feature
lib/common/             shared widgets (K-prefixed)
```

## Rules
1. Always follow the clean folder structure above. One feature = one folder.
2. Keep modules separated: UI → controllers → repositories → DB. The engine is used only by
   `lib/ingestion`. Screens never call the DB or the engine directly.
3. Data handling is always structured: typed models, no raw maps in UI, money as integer
   paise (never double), dates as DateTime, and DB changes only via drift migrations.
4. Always build a clean, polished UI: theme tokens only (no hard-coded colours or sizes),
   both light and dark themes, responsive (no fixed widths that overflow; test small screens
   and large fonts), reusable `K*` widgets.
5. Privacy first: no internet in release builds, no analytics. Never commit real SMS,
   exports or personal data. Test data must be synthetic.
6. Naming: `App*` for constants and utils, `K*` for shared widgets and theme classes, plain
   names for screens and controllers. Files are snake_case.
7. Quality gate before every commit: `flutter analyze` shows 0 issues and `flutter test`
   passes. Use `AppLogger`, never `print`.
8. Engine changes need tests in `packages/koin_engine/test` (golden outputs must match).
9. Permissions are requested only with the feature that needs them, with a short "why"
   screen (SMS, notifications, background location, contacts).
10. Work on a branch. Don't commit or push without asking.
