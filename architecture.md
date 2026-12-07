# Mobile Application Architecture

> Status: **Proposed (Phase 0 Discovery)** — Pending product owner approval before implementation. No backend is in scope for the current phase.

## Product direction

A local-first, multi-game points, competition, and leaderboard mobile application. Football (EA SPORTS FC 27) is the first game module to be implemented. Future games (such as Basketball, Badminton, and Cricket shown as "Soon" in the Home design) will implement the explicit game-module contract without rewriting shared platform capabilities.

## Current delivery boundary

- Mobile application only.
- Persistent on-device SQLite storage.
- Offline-first core workflows (all fonts and icons bundled locally; zero runtime CDN or network dependencies).
- **No backend, remote database, API integration, cloud sync, or remote authentication.**
- Future sync/API support is a later phase and is not to be implemented now.

## Existing & target stack

### Repository inspection findings
- Current repository contains project documentation (`AGENTS.md`, `START_HERE_PROMPT.md`, `rules.md`, `skills.md`, `architecture.md`, `database.md`, `api.md`, `changelog.md`) and HTML/CSS/JS UI prototypes in `docs/design/`. No mobile source code exists yet.
- Locally available tooling detected:
  - **Flutter 3.47.2** (stable) / **Dart 3.13.2**
  - **Android SDK 36.0.0** & `adb` (Android licenses pending acceptance)
  - **Node.js v22.22.2** (`expo` and `react-native` CLIs not installed)
  - **Xcode**: Command Line Tools only (full Xcode + CocoaPods required for iOS builds)
- `docs/design/points_table_design_system.md` explicitly targets Flutter patterns (`BackdropFilter`, `InkWell`).

### Proposed stack (awaiting approval)
- **Mobile framework**: **Flutter** (`3.47.x`)
- **Language**: **Dart** (`3.13.x`, null-safe, strict linting)
- **Navigation**: **`go_router`** (shell route for the 4-tab competition workspace: Overview, Table, Matches, Bracket; top-level routes for Home, Sport Competitions, Players, Competition Setup, Settings)
- **State management**: **`flutter_riverpod`** (or lightweight `Provider`/`ChangeNotifier` DI; Riverpod recommended for explicit async loading/error/data states and test overrides)
- **Local database**: **SQLite via `drift`** (type-safe SQL, foreign keys, transactions, reactive streams, versioned migrations, and in-memory VM testing)
- **Test tooling**: **`flutter_test`** + `drift` in-memory SQLite (`NativeDatabase.memory()`)
- **Build/release tooling**: Standard Flutter CLI (`flutter analyze`, `flutter test`, `flutter build apk` / `flutter build ios`)

## Architectural goals

- Shared, game-agnostic platform capabilities (players, game catalogue, competitions, participants, match lifecycle, settings).
- Explicit game-specific modules behind a simple, statically registered `GameModule` contract.
- Strict visual fidelity to `docs/design/` ("Varsity Cobalt" design system, light + dark palettes, bundled typography & Material Symbols).
- Authoritative business rules, validation, scoring, and tie-breaks in the pure Dart domain layer — never in UI widgets.
- Transactional, idempotent local result processing with rebuildable standings.
- Clean repository boundaries so future optional cloud sync can be designed later without rewriting domain or UI code.

## Logical layers

```text
┌──────────────────────────────────────────────────────────┐
│ Presentation Layer (lib/features/*, lib/ui/*)            │
│  Screens, Varsity Cobalt Theme, Widgets, ViewControllers │
└───────────────────────────┬──────────────────────────────┘
                            │ depends on interfaces/use-cases
┌───────────────────────────▼──────────────────────────────┐
│ Domain Layer (lib/domain/*, lib/games/*)                 │
│  Entities, Scoring/Tie-Break Rules, Validators,          │
│  GameModule Contract, Football (FC 27) Module, Ports     │
└───────────────────────────┬──────────────────────────────┘
                            │ implemented by
┌───────────────────────────▼──────────────────────────────┐
│ Local Data Layer (lib/data/local/*)                      │
│  Drift SQLite DB, Migrations, Transactions,              │
│  Repositories, Local JSON Export/Import, AppSettings     │
└──────────────────────────────────────────────────────────┘
```

### 1. Presentation (`lib/ui/`, `lib/features/`)
- Design tokens (`VarsityCobaltTheme`, spacing, radii, typography) derived directly from `docs/design/points_table_design_system.md`.
- Screens mapped 1:1 from `docs/design/`:
  - `HomeScreen` (`home_sports_recent_games`)
  - `CompetitionShell` with 4-tab bottom bar (`tournament_overview`, `points_table_leaderboard`, `match_score_entry`, `knockout_bracket_chart`)
  - Supporting CRUD/management flows (Players Directory, Sport Competitions List, Create/Configure Competition, Settings & Backup).
- Models explicit `loading`, `empty`, `error`, `validation`, `confirmation`, and `success` states.

### 2. Domain (`lib/domain/`, `lib/games/`)
- **Shared core**:
  - `Player`, `GameDefinition`, `Competition`, `CompetitionParticipant`, `MatchRecord`, `MatchParticipant`, `PointAdjustment`, `ScoringConfig`, `AppSettings`.
  - Use cases / services for managing players (create/edit/archive), competitions, participants, and match lifecycle (`scheduled` -> `in_progress` -> `completed` / `cancelled` / `voided`).
- **Game-module contract (`GameModule`)**:
  - Explicit Dart interface in `lib/domain/games/game_module.dart` registered in a simple static `GameRegistry` (no dynamic plugin loader).
  - Each `GameModule` defines:
    1. `GameDefinition` (stable `id` slug, display name, description, icon, availability status, supported competition formats).
    2. Default `ScoringConfig` and `TieBreakRule` list.
    3. Match detail serialization & validation (`validateDetails(MatchRecord, details)`).
    4. Result interpretation (winner/loser/draw determination).
    5. Standings & statistics calculation (`computeStandings(competition, participants, completedMatches, adjustments)`).
    6. Game-specific summary formatting (e.g., `"2 - 1"`, `"+8"`, `"W=3 · D=1"`).
- **Head-to-head & team game modules (`lib/games/football/`)**:
  - Generalized `HeadToHeadScoreModule` powers active presets registered in `GameRegistry`:
    - `football_team` (`Football` — multi-player squads per team via `competition_squad_members` + optional per-player goal & assist tracking via `match_goal_events`).
    - `football_fc27` (`Football (Digital)` — digital solo-control football preserving legacy slug compatibility).
    - `tekken` (`Fighting 1v1` — 1v1 fighting rounds & brackets), `wwe` (`Wrestling 1v1` — 1v1 pro wrestling & brackets), and `custom_1v1` (`Custom 1v1 Game` with configurable `customGameName` and `scoreUnit` in `scoring_config_json`).
  - Supports head-to-head scores (`side1Goals`, `side2Goals`), optional match minute/period label (`LIVE · 38'`, `FT`), configurable W/D/L points (default `3 / 1 / 0`), configurable tie-breaks (default: Points -> Goal Difference -> Goals Scored -> Wins -> Display Name), recent form (`W`/`D`/`L`), and `Win %`.

### 3. Local data (`lib/data/local/`)
- `AppDatabase` (Drift SQLite) with `PRAGMA foreign_keys = ON` and schema migrations.
- Concrete repository implementations (`DriftPlayerRepository`, `DriftCompetitionRepository`, `DriftMatchRepository`, `DriftSettingsRepository`).
- Transactional unit-of-work wrapper ensuring match saves/edits/voids and standings snapshot updates succeed or roll back atomically.
- Optional local JSON backup export & validated restore/import service (no network involvement).

## Result and leaderboard lifecycle

1. **Create match**: Created as `scheduled` (or `in_progress`) with 2 distinct `CompetitionParticipant` entries in the same competition. Validation prevents duplicate/self-matches or non-participants.
2. **Live / score entry**: User updates score steppers (`>= 0`) and toggles `LIVE` (`in_progress`) or `FT` (`completed`). While `in_progress`, scores are persisted locally without affecting official completed standings (UI clearly labels `LIVE`).
3. **Complete / save result**:
   - Domain validator checks participant validity, non-negative integer scores, and (for knockout matches) tie-resolution if draws are disallowed.
   - Inside a single SQLite transaction:
     - Upserts `matches` (status `completed`, `played_at`, optimistic `version` check) and `football_match_details`.
     - Recomputes competition standings deterministically from **all** canonical `completed` matches + `point_adjustments` for that competition.
     - Updates `standings_snapshots` (if cached) and advances knockout bracket slots if applicable.
4. **Edit or void a completed match**:
   - Requires explicit user confirmation in UI.
   - Inside a single SQLite transaction, updates the match score or transitions status to `voided` / `cancelled`, then **rebuilds standings from canonical completed matches** so previous points/goals/GD are cleanly reversed without drift.
5. **Duplicate processing prevention**:
   - Submit button disables while saving; match updates check `version` / existing `match_id` and compute standings idempotently from canonical rows (never incrementing running totals blindly).
6. **Full rebuild**:
   - A `RebuildStandingsUseCase` can recompute any competition's standings from scratch from `matches`, `football_match_details`, and `point_adjustments` at any time.

## Future integration boundary

Potential future work only (out of scope now):
- Cloud backup/sync.
- Remote identity and account linking.
- API access.
- Multi-device conflict resolution.

UUIDs are used for local primary keys and timestamps (`created_at`, `updated_at`) are recorded cleanly so future sync design has stable local identifiers, without adding remote IDs, sync queues, or conflict machinery now.

## Architecture decisions

Proposed ADRs recorded in `docs/decisions/`:
- [0001-mobile-stack-flutter-drift.md](file:///Users/rishavsharma/Documents/projects/leaderboard/docs/decisions/0001-mobile-stack-flutter-drift.md)
- [0002-multi-game-module-contract.md](file:///Users/rishavsharma/Documents/projects/leaderboard/docs/decisions/0002-multi-game-module-contract.md)
- [0003-canonical-matches-derived-standings.md](file:///Users/rishavsharma/Documents/projects/leaderboard/docs/decisions/0003-canonical-matches-derived-standings.md)
