# Project Rules

## Product rules
1. This is a local-first multi-game mobile application.
2. Football / EA SPORTS FC 27 is the first implemented game, not the only supported game.
3. Shared platform modules must remain game-agnostic.
4. Game-specific statistics, match formats, scoring and tie-breakers belong to game modules or competition configuration.
5. Do not implement future games until requested; design sensible extension points only.
6. Participants do not need login accounts in the current local-only product.
7. Do not assume every game uses goals, wins/draws/losses, teams or the same match format.
8. Do not add unrequested product features.

## Current delivery boundary
1. No backend or server.
2. No cloud sync.
3. No remote database.
4. No API clients or API integration.
5. No remote authentication.
6. No speculative sync queues, conflict resolution or mock network services.
7. All app data is stored locally on the device.
8. Core workflows must work offline.
9. Future cloud/API support is a later phase and must be explicitly planned then.

## Design rules
1. Supplied HTML designs and assets are the visual source of truth.
2. Inspect the complete design folder before frontend implementation.
3. Do not replace the design with a generic template.
4. Reuse provided assets, fonts, styles and interaction patterns.
5. Document design gaps and deviations.

## Architecture rules
1. Inspect the existing mobile stack before proposing replacements.
2. Prefer existing framework, local database and conventions.
3. Keep UI, domain logic and persistence appropriately separated.
4. Use explicit module boundaries and simple contracts.
5. Avoid speculative abstractions and unnecessary plugin infrastructure.
6. Do not put football-only fields on generic match/session entities without a documented reason.
7. Important data must have appropriate local relational integrity.
8. All local schema changes require migrations.

## Data and scoring rules
1. Business rules are authoritative in the domain/business layer.
2. Do not calculate authoritative points only in UI components.
3. Define a canonical source of truth for results and standings.
4. Result processing must be idempotent.
5. Match edits and voiding must reconcile standings correctly.
6. Important manual changes must be auditable.
7. Tie-break rules must be deterministic and documented.
8. Protect historical competition records from accidental deletion.

## Code quality rules
1. Follow existing code style and naming.
2. Prefer small, readable, testable changes.
3. Avoid duplicated business logic.
4. Do not silently swallow errors.
5. Do not leave debug statements or fake network behaviour.
6. Add tests for business-critical behaviour.
7. Do not make unrelated refactors.

## Documentation rules
1. Update architecture/database docs when relevant.
2. Keep `api.md` clear that API/backend is out of scope until a later phase.
3. Update `changelog.md` for every meaningful feature, fix or architectural change.
4. Keep `README.md` setup instructions accurate.
5. Record important architectural decisions in `docs/decisions/`.
