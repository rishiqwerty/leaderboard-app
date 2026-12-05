# ADR-0003: Canonical Match Records with Transactional Derived Standings

- Status: Accepted
- Date: 2026-12-04
- Decision owners: Product Owner & Mobile Engineering

## Context
Standings and leaderboards must never drift when a completed match is edited, voided, cancelled, or saved twice (idempotency). Presentation components must never compute authoritative points. We must decide whether to maintain standings via incremental point-ledger mutations, pure on-read derivation, or canonical records + transactional rebuildable snapshots.

## Options considered
1. **Incremental mutable standings (`points += 3`)**: High risk of drift, duplicate awards, and complex reversal logic on match edits or voids.
2. **Pure on-read computation only**: Accurate and simple for small tournaments, though slightly heavier if rendering Home/overview summaries across many competitions.
3. **Canonical match records + transactional derived `standings_snapshots` (hybrid)**: `matches`, `match_participants`, `football_match_details`, and `point_adjustments` are the single authoritative source of truth; standings are computed purely in the domain layer and written atomically to `standings_snapshots` inside the same SQLite transaction whenever a match or adjustment changes.

## Decision
Propose **Canonical Match Records + Transactional Rebuildable `standings_snapshots`**:
- Official standings only include `completed` matches (plus auditable `point_adjustments`).
- Any match save, edit, status change (`voided`/`cancelled`), or manual adjustment runs inside a Drift transaction and recomputes that competition's full standings deterministically from canonical records.
- `RebuildStandingsUseCase` can regenerate `standings_snapshots` at any time.

## Consequences
- Eliminates duplicate-submission point bugs and makes match edits/voids trivially reversible and consistent.
- Keeps reads instant for Overview and Points Table screens while preserving a pure-Dart, testable source of truth.
- Slightly more work per write (recomputing a competition's standings on save), which is negligible for local mobile tournaments (typically 4–32 participants).
