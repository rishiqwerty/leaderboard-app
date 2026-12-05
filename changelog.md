# Changelog

All notable project changes should be recorded here in reverse chronological order.

## Unreleased

### Added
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
- Updated `architecture.md`, `database.md`, `docs/design-audit.md`, and `README.md` with approved Phase 1 decisions, setup commands, and verified toolchain details.

### Fixed
- Not applicable.

### Tests
- `flutter analyze`: 0 issues found.
- `flutter test`: 10/10 tests passed (`football_module_test.dart`, `database_foundation_test.dart`, `widget_test.dart`).
