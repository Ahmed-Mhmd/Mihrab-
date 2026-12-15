# Mihrab | محراب

Prayer times, adhkar and tasbih — a Flutter app.

## Screenshots

![Mihrab app screenshots](screenshots/showcase.png)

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

## Project structure

```text
lib/
  core/        # config, i18n, services, theme, widgets
  features/    # adhkar, auth, more, prayer, tasbih
  main.dart    # MihrabApp — login-first entry point
test/
  widget_test.dart
```
