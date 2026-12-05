# ADR-0001: Mobile Stack — Flutter and Local SQLite via Drift

- Status: Accepted
- Date: 2026-12-04
- Decision owners: Product Owner & Mobile Engineering

## Context
The repository currently contains documentation and HTML UI designs (`docs/design/`), with no initialized mobile codebase. The product requires an offline-first, local-first multi-game leaderboard mobile app with relational integrity, migrations, transactions, and high visual fidelity to the "Points Table — Varsity Cobalt" design system.

Local environment inspection found Flutter `3.47.2` / Dart `3.13.2` and Android SDK `36.0.0` installed (while Expo and React Native CLIs are not installed). Additionally, `docs/design/points_table_design_system.md` explicitly notes Flutter `BackdropFilter` and `InkWell` patterns as the target UI primitives.

## Options considered
1. **Flutter (Dart) + Drift (SQLite) + Riverpod + GoRouter**: Native-compiled mobile UI, matches installed toolchain and design system notes, type-safe relational SQLite with migrations, transactions, and fast in-memory VM testing.
2. **React Native / Expo + SQLite**: Requires installing Expo/RN toolchains and does not align with the design system's Flutter widget notes.
3. **Pure `sqflite` without Drift**: Lower abstraction, but requires hand-written SQL strings, manual stream invalidation, and boilerplate migration/mapping code.

## Decision
Propose **Flutter (`3.47.x`)** with **Drift (`sqlite3`)** for local relational persistence, **`flutter_riverpod`** for dependency injection/state management, and **`go_router`** for declarative navigation.

## Consequences
- Aligns with the already-installed Flutter/Dart toolchain and design system specification.
- Enables pure-Dart domain logic and fast, deterministic unit/persistence tests using `NativeDatabase.memory()` without needing an emulator for business-rule verification.
- Requires accepting Android SDK licenses for Android device/emulator runs, and full Xcode + CocoaPods installation when iOS builds are needed.
