# Agent Instructions

Read these files before making changes:

1. `START_HERE_PROMPT.md` — product vision, scope and delivery workflow.
2. `rules.md` — mandatory engineering and product constraints.
3. `skills.md` — project-specific implementation workflows.
4. `architecture.md` — current mobile architecture and module boundaries.
5. `database.md` — local data model.
6. `api.md` — future API placeholder and current out-of-scope statement.
7. `changelog.md` — recent project history.

## Mandatory behaviour

- Inspect the existing repository and supplied HTML design folder before coding.
- Follow the existing mobile stack and conventions. Do not assume a framework or database.
- Treat supplied HTML designs and assets as the visual source of truth.
- This is a local-first multi-game mobile app. Football / EA SPORTS FC 27 is the first module only.
- **No backend, cloud sync, remote authentication, API client or network integration in the current phase.**
- Persist application data locally and make core workflows work offline.
- Keep domain/business logic separated from UI and local persistence so future sync can be designed later.
- Do not build speculative sync abstractions, queues or mock remote services.
- Keep shared platform concepts game-agnostic.
- Never trust presentation-layer calculations as the source of truth.
- Write and run relevant tests.
- Update documentation and `changelog.md` in the same task.
- Avoid unrelated refactors and unapproved destructive changes.

## Before each task

Write down the intended outcome, acceptance criteria and likely files to change. If the task is materially ambiguous, ask a focused question.

## After each task

Report:
- What changed.
- Files/modules changed.
- Tests and checks run, with results.
- Documentation updated.
- Known limitations or follow-up work.
