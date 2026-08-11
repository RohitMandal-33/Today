# Today — Flutter App

AI-powered personal daily companion. This is the mobile client for the [Today PRD](../Today-PRD.md).

## Stack (PRD Ch.29)

| Layer | Choice |
|---|---|
| Framework | Flutter (iOS + Android) |
| State | Riverpod |
| Navigation | GoRouter (5-tab shell + Capture modal) |
| Local DB | Drift / SQLite (offline-first) |
| Backend | FastAPI + Supabase *(not wired yet)* |
| Push | Firebase Cloud Messaging *(not wired yet)* |

## Project structure

Feature-first Clean Architecture — each MVP feature gets its own module:

```
lib/
├── main.dart / app.dart / bootstrap.dart
├── core/
│   ├── database/       # Drift schema + generated code
│   ├── router/         # GoRouter route table (PRD Ch.15)
│   ├── theme/          # Design tokens (PRD Ch.17)
│   ├── providers/      # Shared Riverpod providers
│   └── widgets/        # App shell, shared UI
├── features/
│   ├── today/          # Morning Brief, Today's Mission
│   ├── capture/        # Quick Capture modal
│   ├── timeline/       # Chronological view
│   ├── journey/        # XP, achievements, heatmap
│   └── you/            # Settings, privacy, integrations
└── l10n/               # Externalized strings (PRD Ch.20)
```

## Prerequisites

- Flutter 3.44+ (`flutter doctor` passes)
- Xcode (iOS) and/or Android Studio (Android)

## Getting started

```bash
cd today_app

# Install dependencies
flutter pub get

# Generate Drift DB code + localizations
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n

# Run on a connected device or simulator
flutter run
```

## What's scaffolded (MVP foundation)

- **Navigation**: 5-tab bottom bar with raised Capture FAB (modal sheet, PRD Ch.15)
- **Offline-first DB**: Items, Briefs, Goals, CompanionState, SyncChanges tables
- **Quick Capture**: Saves locally + append-only sync log (< 200ms target)
- **Today tab**: Morning Brief card, Mission card, compact timeline preview
- **Guest mode**: No account required to start (PRD Ch.3, Ch.30)
- **Theme**: Warm-neutral light/dark with time-of-day accent color
- **Localization**: English strings externalized via ARB files

## MVP build order (recommended)

Follow PRD Ch.30 scope. Suggested sprint sequence:

1. **Core loop** — Quick Capture + NL classification stub + Timeline
2. **Morning Brief** — Local placeholder brief → FastAPI LLM pipeline
3. **Calendar** — Google/Apple calendar read integration
4. **Gamification** — XP on task complete, companion reactions
5. **Reflection** — End-of-day prompt + journal entries in Timeline
6. **Sync** — Supabase auth + change-log reconciliation
7. **Notifications** — FCM morning brief + mission reminders
8. **Security** — Biometric app lock, secure token storage

## Environment setup (when backend is ready)

Create `today_app/.env` (do not commit):

```
SUPABASE_URL=
SUPABASE_ANON_KEY=
API_BASE_URL=
```

Wire these in `bootstrap.dart` via `supabase_flutter`.

## Performance targets (PRD Ch.28)

| Metric | Target |
|---|---|
| Cold start → Today screen | < 1.5s |
| Capture tap → keyboard | < 150ms |
| Capture submit → saved | < 200ms |
| Morning Brief (cached) | < 300ms |

## Related docs

- Full PRD: [`../Today-PRD.md`](../Today-PRD.md)
- MVP scope: PRD Ch.30
- Route table: PRD Ch.15
- Data model: PRD Ch.14
