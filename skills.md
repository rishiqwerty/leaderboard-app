# Project Skills and Engineering Playbook

These are project-specific implementation practices. They do not prescribe a framework; inspect the existing repository first.

## 1. Repository reconnaissance
- Inspect repository structure, existing README and manifests.
- Identify the mobile framework, language, navigation, state management, database and test framework.
- Inspect all supplied HTML/CSS/JS designs and assets.
- Identify existing patterns before adding dependencies.
- Do not overwrite working code without understanding it.

## 2. Design-to-mobile implementation
- Inventory each HTML screen and related styles, scripts, fonts and assets.
- Preserve the visual language, layout and interaction intent.
- Map screens to mobile routes, components, data and user actions.
- Reuse provided assets.
- Replace sample data with persistent local data.
- Implement loading, empty, error, validation, success and confirmation states.
- Check mobile responsiveness and accessibility.
- Record gaps and deviations in `docs/design-audit.md`.

## 3. Local-first mobile architecture
- The current product is a mobile app with on-device persistence.
- Core workflows must work offline.
- No backend, remote database, API integration, cloud sync or remote auth in this phase.
- Do not create mock network services or unused API clients.
- Keep UI, domain/business logic and persistence concerns appropriately separated.
- Use repository/data-access boundaries where useful, without speculative sync machinery.
- Document how app data is stored and what happens on uninstall/data clear.

## 4. Domain modelling
Keep separate:
- Player: a participant in games/competitions.
- Game: a supported game definition.
- Competition: league/tournament/season.
- CompetitionParticipant: a player's membership in a competition.
- Match/Session: a common event record.
- Game-specific details: fields/rules owned by one game module.

Do not assume all participants have accounts. Do not assume all games are team-based or use the same match format.

## 5. Multi-game module skill
Shared core must not assume football-specific concepts. A game module may define:
- Game-specific data schema.
- Validation.
- Result processing.
- Statistics.
- Scoring strategy.
- Ranking/tie-break strategy.
- UI-specific data presentation.

Use explicit interfaces/service contracts suitable for the current stack. Avoid speculative plugin loaders and dynamic module systems.

## 6. Local persistence and migrations
- Inspect the current stack and choose a suitable local database.
- Use schema migrations.
- Add appropriate foreign keys, unique constraints, checks and indexes.
- Keep important queryable data structured.
- Use validated structured metadata only for genuinely variable attributes.
- Think through archive, deletion and historical record behaviour.
- Test persistence after app restart and migration behaviour.

## 7. Scoring and leaderboard
- Define one authoritative source of truth for results and standings.
- Calculate outcomes in the domain/business layer, not UI components.
- Ensure result processing is idempotent.
- Reconcile standings when a match changes or is voided.
- Use database transactions for related writes.
- Support deterministic sorting and documented tie-breaks.
- Make aggregates rebuildable from canonical local results.
- Record manual corrections with reason and timestamp.
- Choose ledger, derived standings or hybrid based on actual requirements; document the decision.

## 8. Frontend skill
- Follow existing framework and component conventions.
- Keep domain calculations out of presentation components.
- Use typed local data contracts where supported.
- Model loading, empty, error and success states.
- Prevent duplicate form submissions.
- Validate for UX while retaining domain validation.
- Ensure accessible labels and focus/keyboard behaviour where relevant.
- Do not silently substitute mock data for local database failures.

## 9. Testing
Prioritize:
- Domain services and scoring.
- Result validation.
- Leaderboard ordering and tie-breaks.
- Match edits, voiding and recalculation.
- Duplicate submissions/idempotency.
- Local persistence and migrations.
- Data retention/archive behaviour.
- Critical mobile user journeys.

Use the existing test framework. Do not add another without a clear reason.

## 10. Documentation
For each meaningful change:
- Update relevant architecture, database, API-scope or setup documentation.
- Add a dated changelog entry.
- Record significant trade-offs as ADRs.
- Keep docs accurate and remove stale instructions.

## 11. Security and privacy
- Do not send local user data to external services.
- Never commit secrets or real user data.
- Use platform-appropriate secure storage for genuinely sensitive local secrets, not as a substitute for a database.
- Do not log sensitive data.
- If local database encryption is considered, explain the threat model and trade-offs before adding dependencies.

## 12. Change discipline
- Make small, reviewable changes.
- Avoid unrelated refactors.
- Run formatting, linting, type checking, tests and build checks available in the repository.
- Report checks that could not be run and why.
