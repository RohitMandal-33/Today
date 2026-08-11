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

## Try the core loop (offline)

```bash
flutter run
```

1. Tap the center **+** button
2. Type something like `Call mom tomorrow` or `Meeting at 3pm`
3. Confirm or change the detected type (Task / Event / Note / Reminder)
4. Save — it appears on **Today** and **Timeline**
5. On Timeline, tap the circle to complete a **task** (+10 XP), or use ⋮ to edit
6. Tap **Reflect** on Today — answer one short prompt (+15 XP, skippable)
7. Check **Journey** for level and XP progress
8. Connect **Calendar** from Today or You — events feed Morning Brief
9. Morning Brief + Mission update from open items + calendar

## MVP build order (recommended)

Follow PRD Ch.30 scope. Suggested sprint sequence:

1. ~~**Core loop** — Quick Capture + NL classification stub + Timeline~~ *(done)*
2. ~~**Morning Brief** — Local placeholder brief~~ *(done)* → FastAPI LLM pipeline next
3. ~~**Daily Reflection** — End-of-day prompt~~ *(done)*
4. ~~**Gamification** — XP on capture / complete / reflect~~ *(done)*
5. ~~**Calendar** — Google/Apple calendar read integration~~ *(done)*
6. ~~**Sync** — change-log queue + optional Supabase push~~ *(done)*
7. ~~**Notifications** — local schedule for 3 default moments~~ *(done)* → FCM later
8. **Security** — Biometric app lock, secure token storage

## Cloud sync (optional)

Sync is offline-first. Captures always write to Drift + a local change log.

Without Supabase keys, changes stay queued (see **You → Cloud Sync**).

With keys:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Then tap **Enable sync** in the You tab (anonymous auth).

Create this table in Supabase SQL editor:

```sql
create table if not exists sync_changes (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  entity_type text not null,
  entity_id text not null,
  operation text not null,
  payload jsonb,
  created_at timestamptz not null default now()
);

alter table sync_changes enable row level security;

create policy "Users manage own sync changes"
  on sync_changes for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
```

Also enable **Anonymous** sign-in under Authentication → Providers.

## Notifications

Locally scheduled (works offline). Cap: **3/day**. Quiet hours: **10pm–7am**.

| Moment | Default time | Opens |
|---|---|---|
| Morning Brief | 7:30 | `/today/brief` |
| Mission check-in | 12:00 | `/today` |
| Evening reflection | 21:00 | Reflection sheet |

Configure under **You → Notifications**. FCM remote delivery can replace/augment this later.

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
