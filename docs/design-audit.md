# Design Audit

> Phase 0 Discovery completed. Supplied HTML designs and `points_table_design_system.md` are the visual source of truth.

## Design folder location
- Path: `docs/design/`

## Inventory

| File / Asset | Type | Purpose | Reuse notes |
|---|---|---|---|
| `docs/design/points_table_design_system.md` | Design spec (Markdown + YAML tokens) | Defines "Points Table — Varsity Cobalt" palette (light + dark), typography, spacing, radii, motion, voice, and component references | Directly map tokens to mobile `ThemeData` / design-token constants; explicitly notes Flutter `BackdropFilter` and `InkWell` target |
| `docs/design/home_sports_recent_games/code.html` | HTML screen prototype | Home hub: brand header, `+ New` quick action, live/recent matches summary, multi-sport directory (`Football` active; `Basketball`, `Badminton`, `Cricket` marked `Soon`) | Preserve visual layout, cards, badges, and hierarchy; bind to real local competitions/matches |
| `docs/design/tournament_overview/code.html` | HTML screen prototype | Competition Overview: summary strip (Teams/Players, Played, Stage), Live Match Spotlight card, Top-4 Standings Preview, Up Next Today list, 4-tab bottom nav | Preserve card layout, progress bar, table preview, and bottom navigation shell |
| `docs/design/points_table_leaderboard/code.html` | HTML screen prototype | Full Leaderboard: group filter chips (`All`, `Group A`, `Group B`), sort toggle (`PTS` / `GD`), full standings table (`#`, `Team`, `MP`, `W`, `D`, `GD`, `PTS` + 3-match form dots), qualification legend, Top Scorers list | Replace inline `<script>` mock array with domain-calculated standings and local database queries |
| `docs/design/knockout_bracket_chart/code.html` | HTML screen prototype | Knockout Bracket: segmented round tabs (`Quarters`, `Semis`, `Final`), match tie cards with winner/advancing highlight, scheduled times, Championship Final spotlight card | Replace inline tab script and static ties with competition knockout bracket data |
| `docs/design/match_score_entry/code.html` | HTML screen prototype | Match Scorekeeper: `LIVE`/`FT` status toggle, 2-side `+`/`-` score steppers (`Scorekeeper`), goal events strip, `Save Result` / `Reset` actions, confirmation banner, Matchday fixtures list | Replace inline `<script>` counter/toast with domain-validated score persistence and transactional standings reconciliation |

### Missing / external assets observed
- **Referenced component sticker sheets**: `points_table_design_system.md` references `@components/badge.html`, `@components/button.html`, `@components/card.html`, `@components/table.html`, and `@components/tabs.html`, which are **not present** in `docs/design/`. Canonical component markup (`data-component-id`, `data-component-type`, `data-component-variant`) is embedded inline inside the 5 HTML screens instead.
- **Fonts & icons**: The HTML files load `Plus Jakarta Sans`, `Inter`, `JetBrains Mono`, and `Material Symbols Outlined` via Google Fonts CDN. For offline-first compliance, these fonts and icons must be bundled locally inside the mobile app assets (no runtime CDN requests).
- **Images**: No raster images or custom SVGs exist in `docs/design/`; participant avatars use 2-letter monogram circles (e.g., `DU`, `CF`) and sport/UI icons use Material Symbols.
- **Prototype links**: HTML `<a href="../...">` links point to placeholder paths (`../home/Home.html`, `../tournament-overview/TournamentOverview.html`, etc.) rather than `code.html` siblings. These map 1:1 to the 5 screens above.

## Design system

- **Theme name**: Points Table — Varsity Cobalt (Light primary for pitch-side legibility, Dark palette fully specified).
- **Typography**:
  - `Plus Jakarta Sans` (500, 600, 700): `display-lg` (40/46), `display-lg-mobile` (30/36), `headline-lg` (28/34), `headline-md` (20/26), `title-md` (16/22).
  - `Inter` (400, 500, 600, 700): `body-md` (14/20), `body-sm` (12/16), `label-lg` (14/18), `label-sm` (11/14).
  - `JetBrains Mono` (500, 600, 700, `tabular-nums`): `score-lg` (36/40), `score-lg-mobile` (30/34), `mono-md` (14/18), `mono-sm` (12/16).
- **Colours (Light / Dark)**:
  - Primary: `#0037B0` / `#B7C4FF` (Primary container: `#1D4ED8`).
  - Secondary (Mint — live/win/qualification): `#006C4A` / `#68DBA9` (Container: `#82F5C1` / `#25A475`).
  - Tertiary (Amber-terracotta — draw/cutoff/accent): `#7F2500` / `#FFB59C` (Container: `#A73400`).
  - Error: `#BA1A1A` / `#FFB4AB` (Container: `#FFDAD6` / `#93000A`).
  - Surface hierarchy: Light `#F7F9FC` -> `#FFFFFF` (`surface-container-lowest`), `#F2F4F7` (`low`), `#ECEEF1` (`container`), `#E6E8EB` (`high`), `#E0E3E6` (`highest`), `#E0E1F4` (`surface-variant`); Dark `#101416` -> `#0B0F11` (`lowest`), `#191C1E` (`low`), `#1D2022` (`container`), `#272A2D` (`high`), `#323538` (`highest`).
  - Outline / Border: `#747686` & `#C4C5D7` (Light); `#8E90A0` & `#434655` (Dark).
- **Spacing**: 4px/8px rhythm (`gutter-xs: 4px`, `gutter-sm: 8px`, `gutter-md: 12px`, `gutter-lg: 16px`, `gutter-xl: 24px`, `section: 24px`, `page-margin: 16px`).
- **Border/radius**: `sm: 4px`, `DEFAULT: 8px` (buttons/steppers/inputs), `md: 12px` (cards/tables/match nodes), `lg: 16px` (hero cards), `full: 9999px` (pills/chips/avatars/nav indicator).
- **Elevation & Depth**: Crisp glassmorphism — translucent sticky top bar (`80%` opacity + `backdrop-blur-md`), 1px `outline-variant` borders, subtle shadow on primary buttons and top-level cards.
- **Responsive breakpoints**: Mobile-first fluid grid designed around `390px` viewport width with `16px` horizontal margins and fixed bottom navigation (`pb-24` clearance on main scroll area).
- **Motion**: Mechanical scoreboard feedback (`state-change: 100ms ease-out`, `surface-enter: 180ms cubic-bezier(0.2, 0, 0, 1)`, `surface-exit: 120ms cubic-bezier(0.3, 0, 1, 1)`), respecting reduced-motion settings.

## Screens

### 1. Home — Sports & Recent Games (`docs/design/home_sports_recent_games/code.html`)
- **Components**: Glassmorphic top app bar (`Points Table / Scoreboards & Knockouts`, `+ New` pill button); `Recent games` section (1 primary cobalt featured live/recent match card with `Tournament` and `Enter Score` CTAs + 1 compact completed match row); `Choose a sport` 2-column grid (`Football` full-width active card with `Live` pill and `2 tournaments · 8 teams` summary; `Basketball`, `Badminton`, `Cricket` marked `Soon`). No bottom navigation bar.
- **Navigation**: `+ New` -> Quick Score Entry / Match creation; `Tournament` or `Football` card -> Competition List / Active Tournament Overview; `Enter Score` -> Scorekeeper.
- **Local data needs**: Active and upcoming games from `games` catalogue, active competition counts and participant counts per game, most recent live/completed matches across competitions.
- **Missing states to add**: Empty state when no matches exist yet (first-run prompt to create a competition or log a match); empty state when no competitions exist under Football; loading/error states; navigation to Player Directory & App Settings.

### 2. Tournament Overview (`docs/design/tournament_overview/code.html`)
- **Components**: Top shell (`←` back to Home, competition title + subtitle `Football · Points Table`, `+` quick log button); 3-column summary strip (`Teams`, `Played`, `Stage`); `Live on pitch` spotlight card (progress bar, goal scorer minutes, `Update Score`); `Points table` top-4 preview (`#`, `Team`, `MP`, `GD`, `PTS`, `Full table` link); `Up next today` upcoming fixtures (`View bracket` link); 4-tab bottom nav (`Overview` active, `Table`, `Matches`, `Bracket`).
- **Local data needs**: Selected competition metadata, participant count, completed/total match count, live match (if any), top 4 sorted standings rows, upcoming scheduled matches.
- **Missing states to add**: State when no match is currently live (hide or show next scheduled match); empty state when fewer than 4 participants or 0 matches exist; competition switcher/menu; loading/error states.

### 3. Points Table & Leaderboard (`docs/design/points_table_leaderboard/code.html`)
- **Components**: Shared top shell & 4-tab bottom nav (`Table` active); group filter chips (`All (N)`, `Group A`, `Group B`); sort toggle button (`PTS` / `GD`); interactive standings table (`#`, `Team` + 3-dot recent form, `MP`, `W`, `D`, `GD`, `PTS`); qualification legend + scoring rule summary (`Top 4 qualify...`, `W=3 · D=1`); `Top scorers` card list.
- **Local data needs**: Competition scoring config, group definitions (if grouped), derived standings rows (sorted deterministically with tie-breaks), recent form list per participant, top scorers (if goal-scorer attribution is enabled).
- **Missing states to add**: Single-table mode (hide group chips if competition has no groups); display/detail access for `L` (Losses), `GF`, `GA`, and `Win %`; empty table state before any matches are played; loading/error states.

### 4. Knockout Bracket Chart (`docs/design/knockout_bracket_chart/code.html`)
- **Components**: Shared top shell & 4-tab bottom nav (`Bracket` active); segmented round tabs (`Quarters`, `Semis`, `Final`); round match tie cards showing match label, venue/time or `FT · Advances` mint header, two participants with scores or `-`, and winner highlight; Championship Final hero card with trophy icon and `Open Scorekeeper` CTA.
- **Local data needs**: Knockout rounds/stages, bracket ties with parent/feeder match references (`Winner QF1 vs QF2`), participant details, match statuses and scores.
- **Missing states to add**: Dynamic round tabs based on bracket size (e.g., Semis+Final for 4 teams, or hidden/disabled state for pure league competitions without knockout); draw/extra-time/penalties tie-breaker display for knockout matches; empty/unseeded bracket state; tap-to-score tie action.

### 5. Match Score Entry (`docs/design/match_score_entry/code.html`)
- **Components**: Shared top shell & 4-tab bottom nav (`Matches` active); `Scorekeeper` card with `Matchday / Pitch` metadata, `LIVE` / `FT` status toggle, two-column Home/Away score cards with `-` / `+` tactile steppers, goal events strip, `Save Result` primary button, `Reset` secondary button, inline confirmation banner; `Matchday N fixtures` selectable list.
- **Local data needs**: Selected match, participants, current scores, match status, match notes/date, fixtures list grouped/filtered by matchday/round.
- **Missing states to add**: `Scheduled`, `Cancelled`, and `Voided` match status controls; confirmation dialog before resetting, editing an already completed match, or voiding a match; duplicate-submission disable/lock while saving; validation errors (e.g., negative scores, knockout match ending in a draw without tie-breaker); create new match / fixture flow; match notes and date/time fields; error toast/banner.

## Screen-to-feature mapping

| Screen | Product module | Local data needs | Implementation status |
|---|---|---|---|
| `home_sports_recent_games` | Platform Hub + Game Catalogue | `games`, recent `matches`, competition/participant counts | Design audited; pending implementation |
| `tournament_overview` | Competitions + Football Module | `competitions`, live/scheduled `matches`, top-4 standings | Design audited; pending implementation |
| `points_table_leaderboard` | Standings Engine + Football Stats | Derived standings, scoring config, recent form, optional scorers | Design audited; pending implementation |
| `knockout_bracket_chart` | Competitions (Knockout Stage) | Bracket `matches`, stage rounds, winner advancement | Design audited; pending implementation |
| `match_score_entry` | Match Lifecycle + Football Validation | `matches`, `match_participants`, `football_match_details`, transactional standings update | Design audited; pending implementation |
| *(Gap)* Players Directory & Profile | Shared Platform Core | `players` CRUD + archive/reactivate | Needs screen matching Varsity Cobalt tokens |
| *(Gap)* Competition Setup & Rules | Shared Platform Core + Game Config | `competitions`, `competition_participants`, scoring/tie-break rules | Needs screen matching Varsity Cobalt tokens |
| *(Gap)* Sport Competitions List | Shared Platform Core | List/create/archive competitions for a selected game | Needs screen matching Varsity Cobalt tokens |
| *(Gap)* Settings & Local Backup | Platform Settings | `app_settings` (theme light/dark/system), JSON export/import | Needs screen matching Varsity Cobalt tokens |

## Confirmed decisions (Phase 1)

1. **Players vs. Teams in FC 27**: Global local `Player` profiles can be managed in the directory or entered inline directly on the Tournament Creation screen, with optional per-competition club/team `display_alias`.
2. **Competition Formats (`League`, `Groups + Knockout`, `Knockout`)**: Decided per competition on the Tournament Creation screen; the `Bracket` tab and group filter chips adapt to the chosen competition format.
3. **Football Statistics Columns**: Compact table preserves `MP`, `W`, `D`, `GD`, `PTS` + 3-dot recent form; full stats (`L`, `GF`, `GA`, `Win %`) are computed in the domain layer and shown on participant detail tap.
4. **Live Status (`LIVE`) & Top Scorers**: `in_progress` (`LIVE`) is supported alongside `scheduled`, `completed`, `cancelled`, `voided`. Top Scorers derives from player goals scored (`GF`) for 1v1 competitions and supports optional goal-event attribution when enabled.
5. **Supporting Management Screens & Local Backup**: Players Directory, Competition Creation/Setup, Competitions List, and Settings with Local JSON Backup Export/Restore are included from the start using Varsity Cobalt tokens.
