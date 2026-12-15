# Mihrab | محراب

Prayer times, adhkar and tasbih — a Flutter app.

## Features

- **Prayer times (المواقيت)** — times from the AlAdhan API with local `adhan` calculation as offline fallback, Egyptian method, GPS + city name, Hijri date and countdown.
- **Adhkar (الأذكار)** — 128 chapters from Hisn al-Muslim in 6 categories, with search and a repeat counter.
- **Tasbih (السبحة)** — dhikr picker, targets 33 / 100 / 1000 / ∞, streak tracking.
- **More (المزيد)** — settings, language, account and about.
- **Account** — login / register with Supabase Auth (email + password); guest mode works without an account.

## Tech stack

- Flutter / Dart — `material_ui`
- State management: Cubit (`flutter_bloc`)
- Local storage: Hive (+ `SharedPreferences` via Hive service)
- Auth: Supabase (`supabase_flutter`)
- Prayer-times API: AlAdhan via `http`
- Location: `geolocator` + `geocoding`

## Setup

```bash
flutter pub get
```

Supabase credentials live in `lib/core/config/supabase_config.dart` (`url` and `anonKey`). The app runs as a guest when they are empty.

```bash
flutter run
```

## Release build (Android)

```bash
flutter clean
flutter pub get
flutter build apk --release
```

The APK is created at `build/app/outputs/flutter-apk/app-release.apk`.

## Project structure

```text
lib/
  core/        # config, i18n, services, theme, widgets
  features/    # adhkar, auth, more, prayer, tasbih
  main.dart    # MihrabApp — login-first entry point
test/
  widget_test.dart
```

## Notes

- The Android display name is `Mihrab | محراب` (`android/app/src/main/AndroidManifest.xml`).
- The Android application ID is `com.example.mihrab`.
