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
- [ ] Knockout bracket progression service (auto-advance winners from Quarters -> Semis -> Final, handle edits/voids to feeder matches safely)
- [ ] Match creation, edit, cancel, and void workflows with confirmation dialogs
- [ ] Optional goal-scorer / goal-minute attribution or 1v1 Top Scorers aggregation
- [ ] Manual point adjustment audit log workflow (with mandatory reason)

### Phase 4 — Visual UI Integration (HTML Designs as Source of Truth)
- [ ] **Home** (`home_sports_recent_games`) — glassmorphic header, `+ New`, featured live/recent match card, compact recent row, `Choose a sport` directory (`Football` live; `Basketball`, `Badminton`, `Cricket` soon)
- [ ] **Tournament Overview** (`tournament_overview`) — summary strip (`Teams`/`Players`, `Played`, `Stage`), `Live on pitch` card, Top-4 `Points table` preview, `Up next today` fixtures, 4-tab bottom nav
- [ ] **Points Table & Leaderboard** (`points_table_leaderboard`) — group filter chips (`All`, `Group A`, `Group B`), `PTS`/`GD` sort toggle, standings table with 3-dot form indicators, qualification legend, participant full-stats detail sheet (`L`, `GF`, `GA`, `Win %`), `Top scorers` section
- [ ] **Knockout Bracket** (`knockout_bracket_chart`) — segmented round tabs (`Quarters`, `Semis`, `Final`), tie cards with `FT · Advances` highlight, Championship Final spotlight card, format-aware empty/league-only state
- [ ] **Match Score Entry** (`match_score_entry`) — `Scorekeeper` with `LIVE`/`FT` (+ `Void`/`Cancel`) controls, `+`/`-` score steppers, penalty shootout tie-break inputs for knockout draws, `Save Result` / `Reset`, inline toast, selectable fixtures list
- [ ] Loading, empty, validation, error, duplicate-submit guard, and confirmation states across all screens

### Phase 5 & 6 — Hardening, Verification & Release Readiness
- [ ] Database migration tests (`v1 -> v2` if schema evolves) & full end-to-end widget/integration tests for all required scenarios
- [ ] Responsive & dark-mode visual verification on device
- [ ] Release APK / App Bundle verification & final documentation/handover
