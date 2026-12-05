# ADR-0002: Explicit Static GameModule Contract for Multi-Game Support

- Status: Accepted
- Date: 2026-12-04
- Decision owners: Product Owner & Mobile Engineering

## Context
The application is a multi-game platform by design, with Football (EA SPORTS FC 27) as the first module and future games (e.g., Basketball, Badminton, Cricket) planned later. Shared platform entities (`Player`, `Competition`, `Match`, `AppSettings`) must remain game-agnostic, while avoiding speculative dynamic plugin loaders or marketplace infrastructure.

## Options considered
1. **Football-specific core entities with conditionals (`if game == football`)**: Fast initially, but couples shared tables and UI to goals/wins/draws/losses and breaks when adding set-based or run-rate games.
2. **Dynamic runtime plugin loader**: Over-engineered and unnecessary when all games ship inside the app bundle.
3. **Explicit compile-time `GameModule` interface + static `GameRegistry`**: Clean Dart contract separating shared lifecycle from game-specific validation, scoring, statistics, and tie-breakers.

## Decision
Propose a compile-time `GameModule` interface registered in a static `GameRegistry`. Each game module provides:
- `GameDefinition` metadata (stable `id` slug, display name, availability status).
- Default `ScoringConfig` and tie-break order.
- Match-detail validation and result interpretation.
- Deterministic standings and statistics calculation.
- Game-specific display formatters.

Shared tables (`matches`, `match_participants`) store zero game-specific columns; Football stores its score/period data in `football_match_details`.

## Consequences
- Adding Basketball, Badminton, or Cricket later requires implementing a new `GameModule` and extension table without altering shared match/competition infrastructure.
- Keeps the codebase simple, statically typed, and easy to unit test.
