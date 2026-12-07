# Local-First Multi-Game Points & Leaderboard App

A local-first mobile application for managing players, competitions, match results, points, statistics, and leaderboards across multiple games.

**Football (EA SPORTS FC 27)** is the first game module. Additional games (such as Basketball, Badminton, and Cricket shown in the UI designs) will be implemented later behind the shared game-module contract.

## Current project status

- **Phase 0 (Discovery & Design Audit)**: Completed and approved.
- **Phase 1 (Architecture & Local Foundation)**: Completed — Flutter app bootstrapped with Varsity Cobalt theme & bundled fonts, pure-Dart domain core & `GameModule` contract, Football (`football_fc27`) scoring/standings module, Drift SQLite database (migrated to v2), repositories, local JSON backup/restore, and foundational tests.
- **Phase 2 (Shared Local Platform)**: Completed — `ScheduleGenerator` (`league`, `groups_knockout`, `knockout`), Platform Home Hub, Players Directory, Competitions List, Create Tournament (with inline player entry, rules config, and 9-player knockout options), and Settings / Local JSON Backup Export & Restore.
- **Phase 3 & 4 (Football Module & UI Integration)**: Completed — `KnockoutProgressionPlanner` (including 9-player Play-In & Best-QF-Winner vs Extra Player modes), 4-tab Competition Workspace (`Overview`, `Table`, `Matches`, `Bracket`), and full `Home` screen aligned with `docs/design/`.
- **Next**: Phase 5 & 6 — Dark-mode/device visual walkthrough and release APK/App Bundle verification.

## Current product scope

- Mobile app only (Flutter).
- On-device persistent SQLite storage (`drift` + `sqlite3`).
- Offline-first core workflows (fonts and Material Symbols icons bundled locally).
- **No backend, cloud sync, API integration, or remote authentication in this phase.**

## Design source

Supplied HTML designs and "Varsity Cobalt" design system in `docs/design/` are the visual source of truth. See [docs/design-audit.md](file:///Users/rishavsharma/Documents/projects/leaderboard/docs/design-audit.md).

## Getting started

### Local prerequisites
- Flutter `3.47.x` / Dart `3.13.x`
- For Android device/emulator builds: Android SDK (`flutter doctor --android-licenses`)
- For iOS App Store builds: macOS with full Xcode and CocoaPods

### Commands
```bash
# Install dependencies
flutter pub get

# Regenerate Drift database code after schema changes
dart run build_runner build --delete-conflicting-outputs

# Static analysis
flutter analyze

# Run unit, persistence, and widget tests
flutter test

# Run the app on a connected device/emulator
flutter run

# Build compact split release APKs (~11 MB for arm64-v8a)
flutter build apk --release --split-per-abi

# Build Android App Bundle (.aab) for Google Play (uses android/key.properties if present)
flutter build appbundle --release
```

## Documentation

- [START_HERE_PROMPT.md](file:///Users/rishavsharma/Documents/projects/leaderboard/START_HERE_PROMPT.md) — full coding-agent task and product requirements.
- [AGENTS.md](file:///Users/rishavsharma/Documents/projects/leaderboard/AGENTS.md) — instructions for coding agents.
- [skills.md](file:///Users/rishavsharma/Documents/projects/leaderboard/skills.md) — engineering playbook.
- [rules.md](file:///Users/rishavsharma/Documents/projects/leaderboard/rules.md) — mandatory project rules.
- [architecture.md](file:///Users/rishavsharma/Documents/projects/leaderboard/architecture.md) — mobile architecture and module boundaries.
- [database.md](file:///Users/rishavsharma/Documents/projects/leaderboard/database.md) — local SQLite database design.
- [api.md](file:///Users/rishavsharma/Documents/projects/leaderboard/api.md) — explicitly deferred backend/API scope.
- [docs/design-audit.md](file:///Users/rishavsharma/Documents/projects/leaderboard/docs/design-audit.md) — complete HTML design audit and screen-to-feature mapping.
- [docs/index.html](file:///Users/rishavsharma/Documents/projects/leaderboard/docs/index.html), [docs/privacy-policy.html](file:///Users/rishavsharma/Documents/projects/leaderboard/docs/privacy-policy.html) & [docs/PRIVACY_POLICY.md](file:///Users/rishavsharma/Documents/projects/leaderboard/docs/PRIVACY_POLICY.md) — Play Store offline-first privacy policy pages (GitHub Pages `/docs` entry point).
- [PROGRESS.md](file:///Users/rishavsharma/Documents/projects/leaderboard/PROGRESS.md) — feature checklist tracking built vs. upcoming work.
- [docs/decisions/](file:///Users/rishavsharma/Documents/projects/leaderboard/docs/decisions/README.md) — Architecture Decision Records (ADRs).
- [changelog.md](file:///Users/rishavsharma/Documents/projects/leaderboard/changelog.md) — project history.
