# Build Progress & Feature Checklist

Tracks what has already been built and what remains across the local-first multi-game **Points Table** mobile app.

> Last updated: 2026-12-05

---

## Already Built

### Phase 0 — Discovery & Design Audit
- [x] Repository & local toolchain audit (`Flutter 3.47.2`, `Dart 3.13.2`, `Android SDK 36.0.0`)
- [x] Complete audit of `docs/design/` HTML prototypes & Varsity Cobalt design system ([docs/design-audit.md](file:///Users/rishavsharma/Documents/projects/leaderboard/docs/design-audit.md))
- [x] Architecture & database documentation ([architecture.md](file:///Users/rishavsharma/Documents/projects/leaderboard/architecture.md), [database.md](file:///Users/rishavsharma/Documents/projects/leaderboard/database.md))
- [x] Architecture Decision Records (`docs/decisions/0001`–`0003`)

### Phase 1 — Architecture & Local-First Foundation
- [x] Flutter app bootstrapped (`android`, `ios`) in [pubspec.yaml](file:///Users/rishavsharma/Documents/projects/leaderboard/pubspec.yaml)
- [x] Offline bundled fonts (`Plus Jakarta Sans`, `Inter`, `JetBrains Mono`) & Material Symbols icons
- [x] Varsity Cobalt light & dark theme tokens ([lib/ui/theme/](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/ui/theme/varsity_cobalt_theme.dart))
- [x] Game-agnostic domain models (`Player`, `GameDefinition`, `Competition`, `CompetitionParticipant`, `MatchRecord`, `MatchParticipant`, `StandingRow`, `PointAdjustment`, `AppSettings`)
- [x] Compile-time `GameModule` contract & static `GameRegistry` ([game_module.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/domain/games/game_module.dart))
- [x] Football / EA SPORTS FC 27 module (`football_fc27`) — validation, configurable W/D/L scoring, deterministic tie-breakers, recent form, `Win %`, knockout penalty tie-break checks ([football_module.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/games/football/football_module.dart))
- [x] Drift SQLite database (`schemaVersion = 1`), `PRAGMA foreign_keys = ON`, `CHECK`/`UNIQUE` constraints, indexes, & default game catalogue seeding (`Football`, `Basketball`, `Badminton`, `Cricket`) ([app_database.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/data/local/app_database.dart))
- [x] Drift repositories with transactional standings rebuild & edit/void reconciliation
- [x] Local JSON backup export & validated restore service ([drift_backup_repository.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/data/local/repositories/drift_backup_repository.dart))
- [x] Riverpod DI wiring & `GoRouter` entry shell ([lib/app/](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/app/app.dart))
- [x] Automated unit, persistence, constraint, backup, and smoke tests (10/10 passing)

---

## To Be Built

### Phase 2 — Shared Core Services & Management Workflows
- [x] Fixture & schedule generator (round-robin league, group stage, and knockout bracket seeding/advancement) ([schedule_generator.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/domain/services/schedule_generator.dart))
- [x] Competition Creation & Rules Configuration screen (choose sport, format: `League` / `Groups + Knockout` / `Knockout`, W/D/L points, qualification cutoff, and inline manual player entry) ([create_competition_screen.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/competitions/create_competition_screen.dart))
- [x] Players Directory screen (create, edit, monogram badge/color picker, archive/reactivate, safe delete if unused) ([players_screen.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/players/players_screen.dart))
- [x] Competitions List screen per sport (view active/archived tournaments, archive/restore, match counts) ([competitions_list_screen.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/competitions/competitions_list_screen.dart))
- [x] Settings & Local Backup screen (Light/Dark/System theme toggle, export JSON backup file / copy JSON, restore/import JSON backup file or paste with validation & confirmation) ([settings_screen.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/settings/settings_screen.dart))
- [x] Phase 2 Platform Home Hub connecting Sports Catalogue, Tournaments, Players, and Settings ([home_screen.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/home/home_screen.dart))

### Phase 3 — Football (EA SPORTS FC 27) Match & Bracket Logic
- [x] Knockout bracket progression service (`KnockoutProgressionPlanner`) — auto-advances Play-In, Quarters, Semis, Final, Groups+KO seeding, and protects completed downstream matches on edits/voids
- [x] 5- and 9-player Knockout decision rules (Change to League / Play-In for #4 or #8 / Knockout + Top-Scoring Winner vs Extra Player) with inline banner and mandatory confirmation sheet
- [x] Match score entry, edit reconciliation, cancel, and void workflows with confirmation dialogs
- [x] Top Scorers leaderboard aggregation from player goals scored (`GF`)
- [x] Manual point adjustment audit log workflow (with mandatory reason)

### Phase 4 — Visual UI Integration (HTML Designs as Source of Truth)
- [x] **Home** (`home_sports_recent_games`) — glassmorphic header, `+ New`, featured live/recent match card, compact recent row, `Choose a sport` directory (`Football` live; `Basketball`, `Badminton`, `Cricket` soon) ([home_screen.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/home/home_screen.dart))
- [x] **Tournament Overview** (`tournament_overview`) — Winner Trophy card, celebratory confetti on completion, post-completion `Generate Winner Chart Prompt` modal (`WinnerPromptBuilder` + `WinnerPromptSheet`), summary strip (`Players`, `Played`, `Stage`), `Live on pitch` card, Top-4 `Points table` preview, `Up next` fixtures, floating translucent glass 4-tab bottom nav ([overview_tab.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/competition_workspace/tabs/overview_tab.dart))
- [x] **Points Table & Leaderboard** (`points_table_leaderboard`) — group filter chips (`All`, `Group A`, `Group B`), `PTS`/`GD` sort toggle, standings table with 3-dot form indicators, qualification legend, participant full-stats detail sheet (`L`, `GF`, `GA`, `Win %`), `Top scorers` section ([points_table_tab.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/competition_workspace/tabs/points_table_tab.dart))
- [x] **Knockout Bracket** (`knockout_bracket_chart`) — `Rounds` / zoomable `Chart` toggle (`InteractiveViewer`), orthogonal bracket connectors, dramatic player-path highlighting, segmented round tabs, Championship Final spotlight card ([knockout_bracket_tab.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/competition_workspace/tabs/knockout_bracket_tab.dart))
- [x] **Match Score Entry** (`match_score_entry`) — `Scorekeeper` with `Live`/`FT`, `Void`/`Cancel` controls, `+`/`-` score steppers with animated digits, knockout penalty shootout tie-breaks, configurable post-completion score lock (`1h` / `12h` / `24h` / `48h` / `Never` while tournament name stays editable), `Save Result` / `Reset`, inline toast, selectable fixtures list ([scorekeeper_tab.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/competition_workspace/tabs/scorekeeper_tab.dart))
- [x] High-contrast Dark Mode text & widget theme styling (`chipTheme`, `radioTheme`, `textButtonTheme`, `outlinedButtonTheme`, `primaryContainer` dark hero cards) + user-selectable color theme presets in Settings (`Varsity Cobalt`, `Pitch Emerald`, `Crimson Derby`, `Floodlight Amber`)
- [x] Micro-animations (`StaggeredEntrance`, `AnimatedScoreDigit`, `TactileScale`), `GoRouter` page transitions & directional workspace tab animations, floating translucent glass bottom tab bar, and tournament creation `Shuffle` button to randomize participant/group order
- [x] Loading, empty, validation, error, duplicate-submit guard, and confirmation states across all screens

### Phase 5 & 6 — Hardening, Verification & Release Readiness
- [x] Database migrations (`v1 → v2 → v3`) & 29 automated unit/persistence/widget tests passing
- [ ] Responsive & dark-mode visual walkthrough on physical device
- [ ] Release APK / App Bundle (`--release`) verification & final store checklist
