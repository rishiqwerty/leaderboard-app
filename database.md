# Local Database Design

> Status: **Accepted (Phase 4+)** — Schema v5 implemented in Drift with v1→v2, v2→v3, v3→v4, and v4→v5 migrations.

## Scope

This document covers the on-device SQLite database (`drift`) only. There is no remote database or backend in the current phase.

## Design principles

- Relational integrity enforced with `PRAGMA foreign_keys = ON`, `CHECK` constraints, and `UNIQUE` indexes.
- Stable local UUIDv4 primary keys for user-created records and stable slug IDs for built-in game catalogue entries.
- Game-agnostic shared entities (`players`, `games`, `competitions`, `competition_participants`, `matches`, `match_participants`).
- Game-specific match details isolated in extension tables (`football_match_details`, etc.) — zero football columns on `matches`.
- Versioned Drift migrations for all schema changes.
- Historical records protected via archive/soft-deactivation flags (`is_archived`, `status`) rather than cascading destructive deletes.
- Canonical match records + validated adjustments are the source of truth; standings are deterministically derived and rebuildable.

## Proposed entity relationship overview

```text
games (1) ────────< competitions (N)
                         │
                         ├────< competition_participants (N) >──── players (1)
                         │               │
                         │               └────< point_adjustments (N)
                         │
                         └────< matches (N)
                                     │
                                     ├────< match_participants (2..N) >──── competition_participants
                                     │
                                     ├──── (0..1) football_match_details
                                     │
                                     └────< [optional] football_goal_events
```

## Proposed tables

### 1. `games` (Shared catalogue)
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PRIMARY KEY | Stable slug: `'football_team'`, `'football_fc27'`, `'tekken'`, `'wwe'`, `'custom_1v1'`, `'basketball'`, `'badminton'`, `'cricket'` |
| `name` | TEXT | NOT NULL | Display name (`'Football'`, `'Football (Digital)'`, `'Fighting 1v1'`, `'Wrestling 1v1'`, `'Custom 1v1 Game'`, `'Basketball'`, etc.) |
| `subtitle` | TEXT | NOT NULL | e.g. `'Team Squads · Goals & Assists'`, `'Football (Digital) · Solo Control'` |
| `icon_key` | TEXT | NOT NULL | Local icon key (`'sports_soccer'`, etc.) |
| `status` | TEXT | NOT NULL CHECK (`status IN ('active','coming_soon','disabled')`) | Controls availability on Home |
| `sort_order` | INTEGER | NOT NULL DEFAULT 0 | Display ordering |

### 2. `players` (Global local player directory)
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PRIMARY KEY | UUIDv4 |
| `display_name` | TEXT | NOT NULL | Player or team display name |
| `short_code` | TEXT | NOT NULL | 2–3 uppercase chars for circular monogram (`'DU'`, `'CF'`) |
| `badge_color_key` | TEXT | NOT NULL | Design token color key (`'primary'`, `'secondary'`, `'tertiary'`, `'error'`, `'variant'`) |
| `avatar_key` | TEXT | NULLABLE | Optional key for bundled predefined profile image (`'striker'`, `'gamer'`, etc.); `NULL` renders monogram |
| `is_archived` | INTEGER (BOOL) | NOT NULL DEFAULT 0 | Archive instead of hard delete to preserve match history |
| `created_at` | INTEGER | NOT NULL | UTC epoch millis |
| `updated_at` | INTEGER | NOT NULL | UTC epoch millis |

### 3. `competitions`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PRIMARY KEY | UUIDv4 |
| `game_id` | TEXT | NOT NULL REFERENCES `games(id)` ON DELETE RESTRICT | One game per competition |
| `name` | TEXT | NOT NULL | e.g. `'Northside 7s Cup'`, `'Weekend FC 27 League'` |
| `format` | TEXT | NOT NULL CHECK (`format IN ('league','groups_knockout','knockout')`) | Competition format |
| `status` | TEXT | NOT NULL CHECK (`status IN ('draft','active','completed','archived')`) | Lifecycle status |
| `qualification_cutoff` | INTEGER | NULLABLE CHECK (`qualification_cutoff IS NULL OR qualification_cutoff >= 1`) | e.g. `4` for "Top 4 qualify" badge |
| `scoring_config_json` | TEXT | NOT NULL | Validated JSON for game-specific scoring/tie-breaks, knockout rules, and `scoreLockHours` (default `12`) |
| `completed_at` | INTEGER | NULLABLE | UTC epoch millis when tournament completed (used for score lock) |
| `created_at` | INTEGER | NOT NULL | UTC epoch millis |
| `updated_at` | INTEGER | NOT NULL | UTC epoch millis |

### 4. `competition_participants`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PRIMARY KEY | UUIDv4 |
| `competition_id` | TEXT | NOT NULL REFERENCES `competitions(id)` ON DELETE CASCADE | Owning competition |
| `player_id` | TEXT | NOT NULL REFERENCES `players(id)` ON DELETE RESTRICT | Blocks hard-deleting players with competition history |
| `display_alias` | TEXT | NULLABLE | Optional per-competition club/team name (e.g., `'Real Madrid'`) |
| `group_label` | TEXT | NULLABLE | e.g. `'A'`, `'B'` for grouped tournaments |
| `seed` | INTEGER | NULLABLE | Optional bracket seed |
| `status` | TEXT | NOT NULL CHECK (`status IN ('active','withdrawn')`) | Preserves past matches if withdrawn |
| `joined_at` | INTEGER | NOT NULL | UTC epoch millis |

Unique constraint: `UNIQUE(competition_id, player_id)`.

### 5. `matches` (Game-agnostic match/session header)
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PRIMARY KEY | UUIDv4 |
| `competition_id` | TEXT | NOT NULL REFERENCES `competitions(id)` ON DELETE CASCADE | Owning competition |
| `stage` | TEXT | NOT NULL CHECK (`stage IN ('league','group','play_in','round_of_16','quarter_final','semi_final','final')`) | Stage in competition |
| `round_number` | INTEGER | NOT NULL DEFAULT 1 | Matchday or knockout round index |
| `match_label` | TEXT | NULLABLE | e.g. `'Matchday 4'`, `'QF 1'` |
| `venue_label` | TEXT | NULLABLE | e.g. `'Pitch 1'` |
| `bracket_slot` | INTEGER | NULLABLE | Position inside knockout round |
| `feeder_match1_id` | TEXT | NULLABLE REFERENCES `matches(id)` ON DELETE SET NULL | Knockout progression source 1 |
| `feeder_match2_id` | TEXT | NULLABLE REFERENCES `matches(id)` ON DELETE SET NULL | Knockout progression source 2 |
| `status` | TEXT | NOT NULL CHECK (`status IN ('scheduled','in_progress','completed','cancelled','voided')`) | Match lifecycle state |
| `scheduled_at` | INTEGER | NULLABLE | UTC epoch millis |
| `played_at` | INTEGER | NULLABLE | UTC epoch millis when completed |
| `notes` | TEXT | NULLABLE | Optional user notes |
| `version` | INTEGER | NOT NULL DEFAULT 1 | Optimistic concurrency / idempotency guard |
| `created_at` | INTEGER | NOT NULL | UTC epoch millis |
| `updated_at` | INTEGER | NOT NULL | UTC epoch millis |

### 6. `match_participants`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PRIMARY KEY | UUIDv4 |
| `match_id` | TEXT | NOT NULL REFERENCES `matches(id)` ON DELETE CASCADE | Owning match |
| `competition_participant_id` | TEXT | NOT NULL REFERENCES `competition_participants(id)` ON DELETE RESTRICT | Participant in competition |
| `slot` | INTEGER | NOT NULL CHECK (`slot >= 1`) | `1` = Home / Side 1, `2` = Away / Side 2 |
| `outcome` | TEXT | NULLABLE CHECK (`outcome IS NULL OR outcome IN ('win','draw','loss')`) | Derived by domain module on completion |
| `points_awarded` | REAL | NULLABLE | Derived points snapshot for fast audit |

Unique constraints:
- `UNIQUE(match_id, competition_participant_id)` (prevents playing self)
- `UNIQUE(match_id, slot)` (prevents duplicate slot assignment)

### 7. `football_match_details` (Shared head-to-head score extension)
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `match_id` | TEXT | PRIMARY KEY REFERENCES `matches(id)` ON DELETE CASCADE | 1:1 with `matches` for head-to-head score games (`football_team`, `football_fc27`, `tekken`, `wwe`, `custom_1v1`) |
| `side1_goals` | INTEGER | NOT NULL DEFAULT 0 CHECK (`side1_goals >= 0`) | Home / Player 1 goals |
| `side2_goals` | INTEGER | NOT NULL DEFAULT 0 CHECK (`side2_goals >= 0`) | Away / Player 2 goals |
| `period_label` | TEXT | NULLABLE | e.g. `'1st Half'`, `'2nd Half'`, `'FT'`, `'AET'`, `'PENS'` |
| `minute_mark` | INTEGER | NULLABLE CHECK (`minute_mark IS NULL OR minute_mark >= 0`) | e.g. `38` for `LIVE · 38'` |
| `penalties_side1` | INTEGER | NULLABLE CHECK (`penalties_side1 IS NULL OR penalties_side1 >= 0`) | Optional knockout tie-break |
| `penalties_side2` | INTEGER | NULLABLE CHECK (`penalties_side2 IS NULL OR penalties_side2 >= 0`) | Optional knockout tie-break |
| `updated_at` | INTEGER | NOT NULL | UTC epoch millis |

### 8. `point_adjustments` (Auditable manual overrides)
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PRIMARY KEY | UUIDv4 |
| `competition_id` | TEXT | NOT NULL REFERENCES `competitions(id)` ON DELETE CASCADE | Owning competition |
| `competition_participant_id` | TEXT | NOT NULL REFERENCES `competition_participants(id)` ON DELETE RESTRICT | Adjusted participant |
| `points_delta` | REAL | NOT NULL | Positive or negative adjustment |
| `reason` | TEXT | NOT NULL | Mandatory audit reason |
| `created_at` | INTEGER | NOT NULL | UTC epoch millis |

### 9. `standings_snapshots` (Rebuildable derived cache)
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `competition_id` | TEXT | NOT NULL REFERENCES `competitions(id)` ON DELETE CASCADE | Composite PK `(competition_id, competition_participant_id)` |
| `competition_participant_id` | TEXT | NOT NULL REFERENCES `competition_participants(id)` ON DELETE CASCADE | |
| `rank` | INTEGER | NOT NULL | Deterministic computed rank |
| `played` | INTEGER | NOT NULL DEFAULT 0 | `MP` |
| `wins` | INTEGER | NOT NULL DEFAULT 0 | `W` |
| `draws` | INTEGER | NOT NULL DEFAULT 0 | `D` |
| `losses` | INTEGER | NOT NULL DEFAULT 0 | `L` |
| `points` | REAL | NOT NULL DEFAULT 0 | `PTS` |
| `recent_form_json` | TEXT | NOT NULL DEFAULT '[]' | Last N outcomes e.g. `["W","W","D","W","W"]` |
| `game_stats_json` | TEXT | NOT NULL DEFAULT '{}' | Validated game-specific stats (`gf`, `ga`, `gd`, `winPct`) |
| `rebuilt_at` | INTEGER | NOT NULL | UTC epoch millis |

### 10. `app_settings`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `key` | TEXT | PRIMARY KEY | e.g. `'theme_mode'`, `'last_competition_id'` |
| `value` | TEXT | NOT NULL | Setting value (no secrets stored here) |
| `updated_at` | INTEGER | NOT NULL | UTC epoch millis |

### 11. `competition_squad_members` (Schema v4)
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PRIMARY KEY | UUIDv4 |
| `competition_id` | TEXT | NOT NULL REFERENCES `competitions(id)` ON DELETE CASCADE | Owning competition (`UNIQUE(competition_id, player_id)` prevents a player joining two teams) |
| `competition_participant_id` | TEXT | NOT NULL REFERENCES `competition_participants(id)` ON DELETE CASCADE | Owning team participant slot |
| `player_id` | TEXT | NOT NULL REFERENCES `players(id)` ON DELETE RESTRICT | Squad player from local directory |
| `role_label` | TEXT | NULLABLE | e.g. `'Captain'` |
| `joined_at` | INTEGER | NOT NULL | UTC epoch millis |

### 12. `match_goal_events` (Schema v4)
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PRIMARY KEY | UUIDv4 |
| `match_id` | TEXT | NOT NULL REFERENCES `matches(id)` ON DELETE CASCADE | Owning match (`UNIQUE(match_id, scorer_player_id)`) |
| `competition_id` | TEXT | NOT NULL REFERENCES `competitions(id)` ON DELETE CASCADE | Owning competition |
| `competition_participant_id` | TEXT | NOT NULL REFERENCES `competition_participants(id)` ON DELETE CASCADE | Owning team |
| `scorer_player_id` | TEXT | NOT NULL REFERENCES `players(id)` ON DELETE RESTRICT | Player who scored or assisted |
| `goals` | INTEGER | NOT NULL DEFAULT 0 CHECK (`goals >= 0`) | Goals scored in this match |
| `assists` | INTEGER | NOT NULL DEFAULT 0 CHECK (`assists >= 0`) | Assists in this match |
| `updated_at` | INTEGER | NOT NULL | UTC epoch millis |

## Indexes

- `idx_competitions_game_status` on `competitions(game_id, status)`
- `idx_comp_participants_comp` on `competition_participants(competition_id, group_label)`
- `idx_matches_comp_stage_round` on `matches(competition_id, stage, round_number, status)`
- `idx_matches_updated` on `matches(updated_at DESC)` (for Home "Recent games")
- `idx_match_participants_cp` on `match_participants(competition_participant_id)`
- `idx_standings_comp_rank` on `standings_snapshots(competition_id, rank)`
- `idx_squad_members_cp` on `competition_squad_members(competition_participant_id)`
- `idx_goal_events_comp_player` on `match_goal_events(competition_id, scorer_player_id)`

## Migrations & data retention

- **Migrations**: Managed via Drift's `schemaVersion` (`4`) and `MigrationStrategy(onCreate, onUpgrade)`.
  - `v1 → v2`: Uses `TableMigration(matches)` to expand `matches.stage` CHECK constraint to include `'play_in'` and `'round_of_16'` while preserving all existing matches and dependent child rows. Tested in `database_foundation_test.dart`.
  - `v2 → v3`: Adds `competitions.completed_at` (`INTEGER NULL`) via `m.addColumn(competitions, competitions.completedAt)` to support configurable post-completion score locking.
  - `v3 → v4`: Creates `competition_squad_members` and `match_goal_events` tables plus `idx_squad_members_cp` and `idx_goal_events_comp_player` indexes, and seeds `football_team`, `football_fc27` (`Football (Digital)`), `tekken` (`Fighting 1v1`), `wwe` (`Wrestling 1v1`), and `custom_1v1`.
- **Deletion vs. archiving**:
  - Deleting a player who has participated in any competition is blocked by `ON DELETE RESTRICT`; the UI offers **Archive Player** (`is_archived = 1`), preserving all historical matches and standings.
  - Deleting a competition with completed matches requires explicit confirmation or defaults to **Archive** (`status = 'archived'`).
- **Uninstall / App Data Clear**: All data resides in the device's app-private SQLite database file. Uninstalling the app or clearing app storage permanently deletes local data unless the user exports a local backup file first. No cloud backup is performed or claimed.

## Confirmed modelling decisions

1. **Player identity & FC 27 representation**: Players are global local `Player` records that can also be created inline during Tournament Creation, with an optional per-competition `display_alias` (club/team label) on `competition_participants`.
2. **Competition formats**: Selected per competition on the Tournament Creation screen (`league`, `groups_knockout`, or `knockout`).
3. **Top scorers (`football_goal_events`)**: Optional per-goal scorer attribution table; for 1v1 FC 27 player tournaments without goal-event breakdown, Top Scorers derives cleanly from player goals scored (`GF`).
4. **Local backup/export/import**: Included from the start via versioned local JSON export and validated restore/import.
