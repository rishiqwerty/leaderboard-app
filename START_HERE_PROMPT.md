# Master Coding-Agent Prompt — Local-First Multi-Game Points & Leaderboard App

## Your role

Act as a senior mobile software architect and engineer. Inspect the existing repository, understand the supplied HTML designs, and build a maintainable mobile application in small, testable phases.

Do not generate a large amount of code before understanding the project.

## Product vision

Build a **local-first, multi-game points, competition and leaderboard mobile application**.

The application is multi-game by design from the beginning. **Football (EA SPORTS FC 27) is the first game module to be implemented**, not the product's permanent scope or architectural identity. Other games will be added later.

### Critical delivery constraint

**Do not build a backend now. Do not integrate cloud sync, authentication servers, remote databases or API support in this phase.**

All application data must be stored locally on the mobile device using an appropriate persistent local database. The app must work offline after installation. The architecture should leave a clean path for optional external cloud sync and API integration in a later phase, but those features must not be implemented now.

Do not create fake API layers, mock remote services, backend repositories or unused networking abstractions. Keep the local data layer cleanly separated from domain/business logic so a future sync layer can be added without rewriting the app.

## Existing HTML designs — mandatory starting point

I already have HTML UI designs in a folder in this repository/workspace.

Before implementing the frontend:

1. Find and inspect the complete design folder, including nested folders.
2. Read all HTML, CSS and JavaScript files and inspect supplied assets, fonts, icons and images.
3. Identify all screens, navigation, reusable components, responsive behaviour, visual tokens and interaction patterns.
4. Run the HTML designs locally if the repository/tooling permits, and inspect how they behave.
5. Map each design screen to the product requirements and mobile app navigation.
6. Identify missing states and flows (loading, empty, error, validation, confirmation, disabled and success states).
7. Document the findings in `docs/design-audit.md`.

Treat the supplied designs as the **visual source of truth**. Preserve their layout, typography, spacing, colours, assets, interactions and responsive intent as closely as possible. Adapt them appropriately to the target mobile framework without replacing them with a generic dashboard.

Do not assume the HTML files are the final production implementation. Reuse their structure, styles and assets appropriately within the repository's actual framework and conventions. Avoid embedding static mock data as if it were real application data.

If multiple design versions conflict, document the conflict and ask for clarification before choosing a direction. If a small detail is absent, make a restrained decision consistent with the existing design and document it.

## First response: discovery only

Do not start major implementation immediately.

First inspect the repository and design folder. Then provide:

1. Repository and current mobile tech-stack assessment.
2. Design-folder inventory and screen-by-screen summary.
3. Existing code/assets worth reusing.
4. Proposed mobile application architecture.
5. Proposed local database and entity relationships.
6. Local data access and state-management approach based on the existing stack.
7. Local backup/export/import approach, if appropriate.
8. Security and local data protection considerations.
9. Incremental implementation plan.
10. Open questions, assumptions and risks.

Wait for approval before major architectural changes or destructive operations. You may perform safe inspection and create/update planning documentation during discovery.

## Product scope

### A. Local-first platform foundation

Build shared capabilities independent of any game:

- Local player profiles and player directory.
- Game catalogue.
- Competitions, tournaments and leagues.
- Competition participants.
- Match or game-session records.
- Result validation and result history.
- Configurable scoring and ranking.
- Leaderboards and standings.
- Player and competition statistics.
- Local settings.
- Local backup/export and restore/import if approved.

The initial app may be used by one person to manage multiple players on the same device. Do not assume participants need accounts or logins.

Do not implement user registration, login, groups requiring remote identity, invitations, public sharing, payments, social feeds or other network-dependent features unless explicitly requested.

### B. Game catalogue and game modules

The game catalogue should describe available games, their identifiers, display names, descriptions, icons/assets and availability status.

Use stable identifiers/slugs rather than relying on display names.

Design a clean game-module contract. A game-specific module should be able to provide or define:

- Match/session data requirements.
- Result validation.
- Result interpretation.
- Game-specific statistics.
- Scoring inputs or scoring strategy.
- Ranking/tie-break rules.
- Game-specific presentation needs.

The shared platform should own common concepts such as players, competitions, participants, match identity, timestamps, local persistence and leaderboard lifecycle.

Do not build a dynamic plugin marketplace or an elaborate plugin loader. A modular, explicit implementation inside the existing codebase is sufficient.

### C. First module: Football — EA SPORTS FC 27

Implement Football as the first supported game.

For an initial head-to-head football competition, support the following where appropriate to the supplied designs:

- Match date/time.
- Competition.
- Participating players.
- Player 1 goals.
- Player 2 goals.
- Match status (for example scheduled, completed, cancelled or voided).
- Optional notes.
- Result validation.
- Match history.

Football statistics may include:

- Played.
- Wins.
- Draws.
- Losses.
- Goals scored.
- Goals conceded.
- Goal difference.
- Win percentage.
- Points.
- Recent form.

Do not assume these are universal statistics for every future game.

Example default football scoring rules (make configurable per competition):

- Win: 3 points.
- Draw: 1 point.
- Loss: 0 points.

Example default football tie-break order (make configurable per competition):

1. Points.
2. Goal difference.
3. Goals scored.
4. Wins.

Treat these as initial defaults, not immutable global rules. Confirm with the product owner if the supplied designs or existing requirements imply different rules.

Do not implement real-time game integration, automatic score detection or EA account integration unless explicitly requested.

## Local-first architecture principles

### No backend in this phase

- The mobile app is the only runtime application being built now.
- Persist all required app data on-device.
- The app must support its core workflows without an internet connection.
- Do not create a server, cloud database, REST/GraphQL API or remote authentication flow.
- Do not add network dependencies just in case they may be useful later.
- Do not send local user data to any external service.

### Separation for future sync

Keep domain logic independent of the storage implementation where practical. Use a repository/data-access boundary between UI/domain logic and the local database.

This is to support a future migration path, not to build a speculative sync engine now.

Do not implement:
- Sync queues.
- Conflict resolution.
- Remote IDs.
- API clients.
- Background sync jobs.
- Cloud authentication.
- Server-side repositories.
- Offline mutation queues intended for a nonexistent server.

When cloud sync is introduced later, its requirements should be designed explicitly, including identity, conflict resolution, backup semantics and data ownership.

### Local persistence

Inspect the existing framework and choose a suitable local persistence solution consistent with the stack. Examples might include SQLite or a framework-supported relational database, but do not select one until repository inspection.

Use schema migrations even for a local database. Define stable identifiers, foreign keys, unique constraints and indexes as appropriate.

Keep important queryable data structured and relational. Use JSON/metadata only for genuinely variable game-specific fields, with validation.

### Data safety

- Avoid accidental loss of competition history.
- Prefer archive/deactivate behaviour over destructive deletion where records depend on a player or competition.
- Provide clear confirmation for destructive actions.
- Consider local export/backup and import/restore as a product capability; propose its scope before implementing.
- Document what happens when app data is cleared or the app is uninstalled.
- Never claim data is backed up to the cloud.

## Points and leaderboard integrity

- Calculate authoritative outcomes within the app's domain/business layer, not in presentation components.
- Store source match results and derive statistics/standings from them, or maintain rebuildable local aggregates with a clearly defined source of truth.
- Keep an auditable history of manual adjustments and scoring events if manual adjustment is supported.
- Make match result processing idempotent.
- Editing, deleting, voiding or correcting a completed match must safely reverse/reconcile its previous effects.
- Use local database transactions for result updates and standings changes.
- Prevent duplicate processing and duplicate point awards.
- Define how ties are ranked and how incomplete/voided matches affect standings.
- Make recalculation/rebuild possible from canonical local match records.
- Avoid storing a single mutable points total as the only record of how the value was produced.

Do not force a point-transaction ledger if the product's scoring model is better represented by derived standings. Explain the trade-offs and choose a consistent source of truth. If manual adjustments are supported, record the reason and timestamp; record the actor only if the app has a meaningful local user identity.

## Data modelling guidance

Evaluate and document a schema appropriate to the existing stack. Likely concepts include:

- Local player.
- Game.
- Competition.
- Competition participant.
- Match/session.
- Match participant.
- Game-specific match details.
- Scoring configuration/rules.
- Optional point adjustment/history.
- Local application settings.

Clarify whether player identities are global across competitions, whether one competition contains only one game, and how historical records behave when a player is deactivated. Do not silently choose a model if it materially affects data ownership or user workflows.

## UI implementation

- Integrate the supplied HTML designs into the repository's existing mobile frontend stack.
- Preserve the design rather than redesigning it.
- Extract reusable components only where it improves maintainability.
- Keep UI state separate from authoritative business rules.
- Implement real local-data-backed flows; do not leave production screens using mock data.
- Include loading, empty, error, success, validation and confirmation states.
- Ensure accessible labels, keyboard/focus behaviour where relevant and sensible mobile interaction.
- Respect responsive behaviour in the supplied designs.
- Do not add unnecessary animation or visual decoration.
- Do not change the visual system without approval.

## Engineering quality

- Follow the repository's existing stack and conventions unless there is a strong documented reason to change them.
- Do not introduce a new framework, database or state-management library without justification and approval.
- Keep modules cohesive and dependencies explicit.
- Prefer simple, maintainable solutions over speculative abstractions.
- Use type checking/linting/formatting where the project supports them.
- Add local database migrations for schema changes.
- Add automated tests for critical business rules and persistence behaviour.
- Handle errors consistently.
- Avoid duplicated business logic.
- Do not silently swallow exceptions.
- Do not leave debug code, secrets or placeholder production behaviour.

## Required project documentation

Maintain these files throughout development:

- `README.md` — setup, configuration, commands, project overview and run instructions.
- `AGENTS.md` — concise instructions for coding agents; point to the detailed project docs.
- `skills.md` — project-specific engineering skills, workflows and implementation guidance.
- `rules.md` — non-negotiable coding, architecture, security and product rules.
- `architecture.md` — mobile architecture, module boundaries, decisions and data flows.
- `database.md` — local database schema, relationships, constraints, indexes and migrations.
- `api.md` — explicitly state that no backend/API is in scope now; keep a placeholder for future planning only.
- `changelog.md` — chronological record of meaningful changes.
- `docs/design-audit.md` — design inventory and implementation mapping.
- `docs/decisions/` — short Architecture Decision Records (ADRs) for significant choices.

Update relevant documentation in the same work item as the code change. Never claim documentation is updated unless it has actually been changed.

## Implementation phases

### Phase 0 — Discovery and design audit
Inspect the repository, mobile stack, HTML designs, assets and existing documentation. Produce the discovery report. Do not make major changes.

### Phase 1 — Architecture and local foundation
After approval, finalize domain model, local database schema, repository boundaries, state-management approach and navigation. Add local migrations and foundational tests.

### Phase 2 — Shared local platform
Implement only confirmed shared capabilities: players, game catalogue, competitions and participants.

### Phase 3 — Football module
Implement FC 27 match entry, validation, result processing, football statistics, configurable scoring and football leaderboard rules.

### Phase 4 — UI integration
Convert/integrate the supplied HTML designs into the existing mobile frontend stack and connect them to local data.

### Phase 5 — Testing and hardening
Test business rules, persistence, migrations, edge cases, data safety, responsive UI and error states. Run the project's lint, type-check, build and test commands.

### Phase 6 — Documentation and handover
Update all documentation, provide setup instructions, summarize completed work, list known limitations and identify the next recommended task.

## Required testing scenarios

At minimum, test:

- Creating and editing a player.
- Adding/removing a participant from a competition.
- Creating a competition for a selected game.
- Rejecting invalid match participants or scores.
- Correct win/draw/loss calculation for football.
- Correct goals for/against and goal difference.
- Configurable scoring rules.
- Leaderboard ordering and tie-breaks.
- Editing a completed match and reconciling standings.
- Voiding/cancelling a match.
- Duplicate result submission.
- Persistence after app restart.
- Local database migration behaviour.
- Rebuilding standings from canonical match results.
- Empty competitions and players with no matches.
- Archive/deactivate behaviour and historical data preservation.

## Working agreement

For each implementation task:

1. State the goal and acceptance criteria.
2. Identify the files/modules likely to change.
3. Implement one coherent, reviewable increment.
4. Run relevant tests and checks.
5. Fix failures caused by the change.
6. Update relevant documentation and changelog.
7. Summarize files changed, behaviour delivered, tests run and remaining issues.

Do not make unrelated refactors. Do not skip tests because a change appears small. If a requirement is ambiguous and affects local data ownership, scoring or irreversible data changes, ask one focused question rather than guessing.

## Definition of done

A feature is complete only when:

- It meets the agreed acceptance criteria.
- It is integrated with the supplied design and mobile architecture.
- It reads/writes persistent local data correctly.
- Relevant tests pass.
- No known regression is introduced.
- Documentation and changelog are updated.
- Any limitations or assumptions are clearly reported.
