# Changelog

All notable project changes should be recorded here in reverse chronological order.

## Unreleased

### Added
- **Phase 3 & 4 — Football Match Lifecycle, 9-Player Knockout Modes & Full UI Integration**:
  - Added Drift schema `v2` migration (`TableMigration(matches)`) expanding `matches.stage` to support `play_in` and `round_of_16` with an automated `v1 → v2` migration test.
  - Implemented 9-player Knockout strategies in `ScheduleGenerator` and `CreateCompetitionScreen`: (1) Change to League mode, (2) Play-In match to decide #8 before Quarter-Finals, and (3) 8-player Quarter-Finals where the highest-scoring QF winner faces the Extra Player in a Wildcard match before Semi-Finals.
  - Implemented `KnockoutProgressionPlanner` (`lib/domain/services/knockout_progression_planner.dart`) wired into `DriftMatchRepository` transactions for automatic winner advancement, Groups+KO seeding, and downstream edit/void protection.
  - Built 4-tab `CompetitionWorkspaceScreen` (`OverviewTab`, `PointsTableTab`, `ScorekeeperTab`, `KnockoutBracketTab`) and upgraded `HomeScreen` with `Recent games` live/completed cards matching `docs/design/`.
  - Added manual point adjustments with mandatory audit reason and full participant stats modal (`L`, `GF`, `GA`, `GD`, `Win %`).
  - Added `knockout_progression_test.dart`, `v1 → v2` migration test, and `phase3_phase4_screens_test.dart`.

### Added (Earlier)
- **Phase 2 — Shared Local Platform & Management Screens**:
  - Added pure-Dart `ScheduleGenerator` (`lib/domain/services/schedule_generator.dart`) supporting round-robin `league`, `groups_knockout`, and seeded `knockout` brackets with automatic round-1 bye advancement.
  - Extended `CompetitionRepository` / `DriftCompetitionRepository` to atomically create competitions, inline new players, participants, generated matches, initial game details, and zeroed standings snapshots in one SQLite transaction.
  - Added shared Varsity Cobalt UI widgets (`GlassAppBar`, `GlassCircleButton`, `ParticipantAvatar`, `StatusPill`) in `lib/ui/widgets/`.
  - Implemented `HomeScreen`, `PlayersScreen`, `CompetitionsListScreen`, `CreateCompetitionScreen` (with inline player entry, club/team alias, format selector, and scoring rules), and `SettingsScreen` (Light/Dark/System theme toggle + local JSON backup export/share/copy & file/paste restore).
  - Added `file_picker` (`13.4.1`) and `share_plus` (`13.3.1`) for on-device backup file workflows.
  - Added `schedule_generator_test.dart`, `phase2_screens_test.dart`, and transactional fixture creation persistence tests.
- Created `PROGRESS.md` checklist tracking already-built foundations and upcoming phases.
- **Phase 1 — Flutter & Local-First Foundation**:
  - Bootstrapped Flutter project (`points_table`) with Android and iOS targets and bundled `Plus Jakarta Sans`, `Inter`, and `JetBrains Mono` fonts plus `material_symbols_icons` for offline use.
  - Added Varsity Cobalt light and dark design tokens and theme (`lib/ui/theme/`).
  - Implemented pure-Dart domain models, repository interfaces, and compile-time `GameModule` contract (`lib/domain/`).
  - Implemented Football / EA SPORTS FC 27 module (`lib/games/football/`) with validation, knockout tie-break checks, configurable W/D/L scoring, deterministic tie-breakers, recent form, and `Win %`.
  - Implemented Drift SQLite schema v1 (`lib/data/local/`), indexes, constraints, game catalogue seeding, concrete repositories, transactional standings rebuild/reconciliation, and local JSON backup export/restore.
  - Added Riverpod providers and `GoRouter` app shell (`lib/app/`).
  - Added unit, persistence, backup, constraint, and widget smoke tests (`test/`).
- **Phase 0 — Discovery & Design Audit**:
  - Completed HTML design audit in `docs/design-audit.md`.
  - Added accepted ADRs in `docs/decisions/` (`0001`–`0003`).

### Changed
- Updated `architecture.md`, `database.md`, `docs/design-audit.md`, `PROGRESS.md`, and `README.md` with Phase 1 and Phase 2 deliverables and setup commands.

### Fixed
- Placed the 5- and 9-player Knockout 3-option card directly below the format selector in `CreateCompetitionScreen` and added a mandatory confirmation bottom sheet on submit so users always see and confirm their choice (Change to League / Play-In / Best-Winner vs Extra).
- Generalized Play-In & Best-Winner Knockout scheduling and progression to support both 5-player and 9-player brackets.
- Filtered automatic Round-1 Bye placeholders out of `ScorekeeperTab` fixtures, rendered bye advancements cleanly as `AUTO-ADVANCES` in `KnockoutBracketTab`, and kept the just-saved match selected in `ScorekeeperTab` after saving.
- Wrapped `HomeScreen` header rows and `CreateCompetitionScreen` sport `DropdownButtonFormField` with overflow guards (`Expanded`/`Flexible`, `isExpanded: true`) to prevent 390px mobile viewport overflows.

### Tests
- `flutter analyze`: 0 issues found.
- `flutter test`: 24/24 tests passed (`schedule_generator_test.dart`, `knockout_progression_test.dart`, `football_module_test.dart`, `database_foundation_test.dart`, `phase2_screens_test.dart`, `phase3_phase4_screens_test.dart`, `widget_test.dart`).
