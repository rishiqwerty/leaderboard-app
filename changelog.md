# Changelog

All notable project changes should be recorded here in reverse chronological order.

## Unreleased

## 1.1.0+2 — Play Store Release

### Added
- **App-Wide Button System & Knockout Bracket / Chart Redesign**:
  - Updated [varsity_cobalt_theme.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/ui/theme/varsity_cobalt_theme.dart) with cohesive `filledButtonTheme`, `elevatedButtonTheme`, `outlinedButtonTheme`, `textButtonTheme`, `segmentedButtonTheme`, and `chipTheme` geometry (`VarsityCobaltRadii.md` / `VarsityCobaltRadii.standard`, zero elevation, hairline borders).
  - Redesigned [knockout_bracket_tab.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/competition_workspace/tabs/knockout_bracket_tab.dart) with SportsEye underline stage tabs, left-accented bracket tie cards (`_BracketTieCard`), a Royal Cobalt gradient Final spotlight banner (`_FinalSpotlightCard`), round column headers (`_ChartColumnHeader`), subtle dot-grid backdrop, smooth rounded-elbow connectors (`_BracketConnectorsPainter`), and left-accented chart match nodes (`_ChartMatchNode`).
- **Create Tournament & Quick Match Redesign (`CreateCompetitionScreen`)**:
  - Updated [create_competition_screen.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/competitions/create_competition_screen.dart) with structured SportsEye section cards (`_CreateSectionCard` for Sport & Identity, Cricket Rules, Format & Scoring, and Participants), unified filled input fields (`_inputDecoration`), color-dot badge swatches (`_BadgeColorSwatchRow`), a left-accented knockout warning card, and a unified grouped Player/Match Roster panel.
- **Homepage & Choose a Sport Redesign (`HomeScreen`)**:
  - Updated [home_screen.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/home/home_screen.dart) with a Cobalt gradient hero match card (`_FeaturedRecentMatchCard`), left-accented tournament progress cards (`_TournamentSummaryCard`), and stacked 2-team left-accent recent match history rows (`_CompactRecentMatchRow`) showing `LIVE`, `FT`, or `UP` status, player/team crests, and scores.
  - Redesigned the **Choose a sport** section (`_FeaturedArenaTile`, `_FieldMotifPainter`, `_SportDirectoryPanel`, `_SportDirectoryRow`) with a 2-column Football & Cricket arena spotlight featuring subtle custom-painted pitch/crease linework and a unified grouped directory card for Console, 1v1 & Tabletop modes.
  - Removed coming-soon game listings (`basketball`, `badminton`) altogether from the seeded database catalogue and Home selector.
- **Tournament & Game Overview Redesign (`OverviewTab`)**:
  - Redesigned [overview_tab.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/competition_workspace/tabs/overview_tab.dart) with a Royal Cobalt top banner and overlapping elevated Hero Match / Champion card displaying centered stage metadata, crests, prominent scoreline, and live status dot.
  - Added underline section tabs (`Summary`, `Stats`, `Line-Ups` / `Players`, `Fixtures`), matchup/leader filter pills, animated dual-sided comparison stat bars (`Table Points`, `Win Rate`, `Scored`, `Conceded`, Cricket `Runs` / `Run Rate`), and left-accent match cards across Dark, Light, Pitch Black, and Monet themes.
- **Cricket Support (`CricketModule`, `CricketScorekeeperCard`, `PointsTableTab`, `AppDatabase` v6)**:
  - Activated **Cricket** (`cricket`, `cricket_match_details` table in SQLite v6 + backup export/import) supporting both standalone **Quick Matches** (2-tab Scorecard + Overview) and **Tournaments** (League, Groups + KO, Knockout with Win/Tie/Loss rules and **Net Run Rate (NRR)** standings including All-Out quota calculation and Top Run Scorers / Top Wicket Takers leaderboards).
  - Added flexible Cricket scoring modes inside [cricket_scorekeeper_view.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/competition_workspace/widgets/cricket_scorekeeper_view.dart): **Simple** (score & overs with optional toggle between team-as-a-whole and individual batters/fielders) and **Advanced** (full batting & bowling scorecards), **All Overs / Per Over / Ball-by-Ball** entry, optional **Extras** (`Off` / `All Together` / `Specify Type` breakdown for `Wd`, `Nb`, `B`, `Lb`, `Pen`), animated interactive **Coin Toss** ([cricket_coin_toss_dialog.dart](file:///Users/rishavsharma/Documents/projects/leaderboard/lib/features/competition_workspace/widgets/cricket_coin_toss_dialog.dart)) announcing winner & bat/bowl choice before play starts (or direct "Who bats first?"), and **Super Over** knockout tiebreakers.
- **Homepage Redesign & Component Design System (`HomeScreen`, `CompetitionsListScreen`, `surface_card.dart`, `status_pill.dart`, `animated_entrance.dart`)**:
  - Added reusable design-system components in `lib/ui/widgets/surface_card.dart` (`SectionHeader`, `SurfaceCard`, `TournamentProgressBar`, `AppEmptyStateCard`, `AppLoadingCard`), enhanced `StatusPill` (`showDot`, optional icon), and ensured `AnimatedScoreDigit` and `TactileScale` honor `MediaQuery.disableAnimationsOf(context)`.
  - Refined `HomeScreen` header alignment (`36px` optical rhythm across logo, `GlassCircleButton` actions, and prominent `New` CTA), redesigned the featured match hero card (`FULL TIME` / `LIVE` / `UPCOMING` status, animated central score digits, clear result summary, primary/secondary actions), upgraded `Your tournaments` cards with animated progress bars, format labels, status pills, and live/next/winner DB context, balanced `Choose a sport` cards into aligned 2-column rows (`LIVE` vs dimmed `SOON`), and organized older matches under `Recent match history`.
- **Points-Table-Only Card Games Mode (`CardGameModule`, `CreateCompetitionScreen`, `PointsTableTab`, `OverviewTab`)**:
  - Replaced tournament/knockout/1v1 fixture setup for **Card Games** (`card_games`) with a pure **Points Table** mode (`scoreMode: 'points_table'`, `supportedFormats: [CompetitionFormat.league]`), hiding Knockout, Groups + KO, and Win/Draw/Loss rules while adding a **Highest / Lowest Score Wins** toggle (e.g., Rummy vs Callbreak/Poker).
  - Updated `ScheduleGenerator`, `TournamentWinnerService`, `CompetitionWorkspaceScreen`, `PointsTableTab`, and `card_round_sheet.dart` so Card Games use a 2-tab workspace (`Overview` + `Points Table`), batch round-by-round point entry (`Log Round Scores`), round history undo (`deletePointAdjustmentsByIds`), and `End Game & Crown Winner`.
- **Asset Size Optimization (`assets/avatars/*.webp`, `assets/tournament_logos/*.webp`)**:
  - Converted the 13 bundled 256x256 PNG avatar and tournament logo images (`~1.03 MB` total) to quality-90 WebP (`~117 KB` total) with no loss in visual sharpness.

### Fixed
- **Live Competition Stats Reactivity (`DriftCompetitionRepository.watchCompetitionStats`)**:
  - Updated `watchCompetitionStats` in `lib/data/local/repositories/drift_competition_repository.dart` to react to updates across `competitions`, `competition_participants`, and `matches` so Home and tournament list progress bars (`completed/total`) refresh immediately when match scores are saved.
- **Round-1 Bye Knockout Progression (`KnockoutProgressionPlanner`, `KnockoutBracketTab`, `CompetitionWorkspaceScreen`)**:
  - Updated `KnockoutProgressionPlanner` so automatic Round-1 Bye slots (`status == cancelled && notes == 'Bye'`) resolve their advancing seed instead of returning `null` and clearing downstream Semi-Final/Quarter-Final participants on the first match save.
  - Added automatic one-shot Bye reconciliation when opening an affected knockout workspace, and excluded Bye placeholders from the playable `decided` denominator in `KnockoutBracketTab`.
- **Generalized Non-Power-of-Two Knockout Options (`ScheduleGenerator`, `KnockoutProgressionPlanner`, `CreateCompetitionScreen`)**:
  - Extended Knockout strategy selection (`League Mode`, `Play-In match(es)`, `Top-Scoring Winner vs Extra`, `Round-1 Byes`) from only 5 and 9 entrants to **all non-power-of-two participant counts `>= 3`** (including `3, 6, 7, 10–15`).
  - Added multi-Play-In bracket generation (with optional Direct Seed #1 chooser for `7` / `15`) and Extra Qualifier wildcard progression across opening round-of-16 / quarter-final / semi-final brackets, plus game-aware labels (`teams`, `fighters`, `wrestlers`, `players`, `goals`, `rounds`, `points`, and custom score units) across all active games (`Football`, `Football (Digital)`, `Fighting 1v1`, `Wrestling 1v1`, `Custom 1v1 Game`).
- **Required Input Warnings (`CreateCompetitionScreen`)**:
  - Added inline `errorText` validation on required tournament inputs (`Tournament Name`, `Win pts`, `Draw pts`, `Loss pts`, `Qualification Cutoff`, `New player name`, `Team Name`, `Add squad player`, and `Edit team & squad` modal inputs) alongside inline minimum-participants feedback, auto-scroll to top fields on error, and SnackBar warnings.
- **Scorekeeper Player Goals Decrement Sync (`ScorekeeperTab`)**:
  - Reducing a squad player's goals via the `G -` stepper now symmetrically decrements the team's actual match score (`_homeGoals` / `_awayGoals`), keeping logged player goals and team score aligned.
- **Knockout Chart Pan & Zoom Inside Swipeable Workspace Tabs**:
  - Updated `CompetitionWorkspaceScreen` and `KnockoutBracketTab` (`onChartModeChanged`) so the outer workspace `PageView` switches to `NeverScrollableScrollPhysics` while `KnockoutBracketTab` is in interactive `Chart` mode, preventing horizontal tab-swiping from intercepting `InteractiveViewer` chart panning while preserving tab swiping across `Overview`, `Table`, `Matches`, and `Bracket -> Rounds`.

### Added
- **Material You / Dynamic Color (Monet) Support**:
  - Added `dynamic_color` (`2.1.0`) and defaulted `AppAccentPreset` to `AppAccentPreset.monet` (`Dynamic (Monet)`) in `lib/domain/models/app_settings.dart`, `lib/app/app.dart` (`DynamicColorBuilder`), `lib/ui/theme/varsity_cobalt_theme.dart`, and `lib/features/settings/settings_screen.dart`.
  - Applies Android 12+ wallpaper-derived primary/tertiary/surface palette while preserving semantic live/win greens (`secondary`) and custom dark surface options (`Pitch Black`, `Midnight Turf`), falling back cleanly to `Varsity Cobalt` on unsupported platforms.
- **Tournament Logos (Creation, Lists & Workspace)**:
  - Bundled 5 predefined tournament crest logos under `assets/tournament_logos/` (`trophy`, `shield`, `star`, `flame`, `bolt`) with `PredefinedTournamentLogo` and `Competition.copyWithLogo` in `lib/domain/models/competition.dart` (persisted via `scoringConfigJson['logoKey']` / `['customLogoPath']`, automatically preserved across backups).
  - Created `TournamentLogo`, `TournamentLogoInlineSelector`, and `TournamentLogoPickerSheet` in `lib/ui/widgets/tournament_logo.dart` supporting both predefined crests and persistent on-device custom image upload via `file_picker`.
  - Integrated tournament logo selection into `CreateCompetitionScreen`, `CompetitionsListScreen`, and `CompetitionWorkspaceScreen` (`GlassAppBar.titleLeading` & Edit tournament dialog), and displayed logos on `HomeScreen`, `CompetitionsListScreen`, and `CompetitionWorkspaceScreen`.
- **Predefined Player Profile Images (Players Directory & Avatars)**:
  - Bundled 8 offline predefined sports/gaming profile avatar PNGs under `assets/avatars/` (`striker`, `gamer`, `champion`, `lion`, `ninja`, `knight`, `falcon`, `wolf`) with `PredefinedPlayerAvatar` definitions in `lib/domain/models/player.dart`.
  - Added Drift schema `v5` migration (`players.avatar_key` nullable text column) with `v4 → v5` upgrade test and JSON backup/restore persistence in `DriftBackupRepository`.
  - Updated `ParticipantAvatar` and all participant surfaces (`HomeScreen`, `PlayersScreen`, `CreateCompetitionScreen`, `OverviewTab`, `PointsTableTab`, `ScorekeeperTab`, `KnockoutBracketTab`) to render selected predefined profile images or fall back to 2-letter monogram circles.
  - Added quick avatar tap + `Change profile image` menu sheet (`_openAvatarPicker`) and inline profile image selector inside `_openPlayerEditor` in `PlayersScreen`.
- **Phase 3 & 4 — Football Match Lifecycle, 9-Player Knockout Modes & Full UI Integration**:
  - Added Drift schema `v2` migration (`TableMigration(matches)`) expanding `matches.stage` to support `play_in` and `round_of_16` with an automated `v1 → v2` migration test.
  - Implemented 9-player Knockout strategies in `ScheduleGenerator` and `CreateCompetitionScreen`: (1) Change to League mode, (2) Play-In match to decide #8 before Quarter-Finals, and (3) 8-player Quarter-Finals where the highest-scoring QF winner faces the Extra Player in a Wildcard match before Semi-Finals.
  - Implemented `KnockoutProgressionPlanner` (`lib/domain/services/knockout_progression_planner.dart`) wired into `DriftMatchRepository` transactions for automatic winner advancement, Groups+KO seeding, and downstream edit/void protection.
  - Built 4-tab `CompetitionWorkspaceScreen` (`OverviewTab`, `PointsTableTab`, `ScorekeeperTab`, `KnockoutBracketTab`) and upgraded `HomeScreen` with `Recent games` live/completed cards matching `docs/design/`.
  - Added manual point adjustments with mandatory audit reason and full participant stats modal (`L`, `GF`, `GA`, `GD`, `Win %`).
  - Added zoomable/pannable Knockout `Chart` view (`InteractiveViewer` + `CustomPaint` orthogonal tree connectors) with dramatic player-path highlighting (`Rounds` / `Chart` toggle in `KnockoutBracketTab`).
  - Added `TournamentWinnerService`, `ConfettiBurstOverlay`, and `OverviewTab` Winner Trophy card + celebratory confetti whenever entering or finishing a completed tournament.
  - Added Drift schema `v3` (`competitions.completed_at`), configurable post-completion score lock (`scoreLockHours`, default `12h`) in `CreateCompetitionScreen` & `DriftMatchRepository`, and persistent `Edit tournament name` support even after scores lock.
  - Brightened dark-mode text/surface tokens (`#F4F6FA` / `#D5DAE8`), added explicit theme styles for inputs/dialogs/segmented buttons/lists, and added 4 selectable color presets (`Varsity Cobalt`, `Pitch Emerald`, `Crimson Derby`, `Floodlight Amber`) in `SettingsScreen`.
  - Added a `1 hour` (`1h`) post-completion score-lock option in `CreateCompetitionScreen` alongside `12h`, `24h`, `48h`, and `Never`.
  - Added smooth `CustomTransitionPage` fade + slide route transitions in `lib/app/router.dart`, directional `AnimatedSwitcher` tab transitions in `CompetitionWorkspaceScreen`, and a floating translucent glass bottom tab bar (`BackdropFilter`, `extendBody: true`, and bottom scroll clearance across workspace tabs).
  - Added Groups + Knockout stage selector (`Final only (Top 2)`, `Semi-Finals (Top 4)`, `Quarter-Finals (Top 8)`) gated by participant count in `CreateCompetitionScreen`, plus `Final only` (`cutoff = 2`) bracket creation and seeding in `ScheduleGenerator` and `KnockoutProgressionPlanner`.
  - Renamed the active EA SPORTS FC 27 sport display name to `Football (Digital)` (`EA SPORTS FC 27 · Solo Control`) across `FootballModule`, `AppDatabase` seed/migration, Home, Workspace headers, and Winner Prompts while keeping `football_fc27` backwards compatible.
  - Expanded Settings customization (`AppSettings`, `DriftSettingsRepository`, `AppAppearanceExtension`): 7 accent color presets, dark canvas styles (`Varsity Slate`, `Pitch Black`, `Midnight Turf`), adjustable glass/blur strength slider, toggleable top/bottom bar edge style (`Soft Blur` default vs `Line Border`), 4 confetti styles (`Classic Shower`, `Trophy Cannon`, `Gold Shimmer`, `Off`), and 3 winner card designs (`Trophy Hero`, `Champion Podium`, `Minimal Ticket`).
  - Added live post-completion score-lock countdown timers (`ScoreLockCountdownText`) in `OverviewTab` and `ScorekeeperTab`.
  - Updated Home's featured recent match card so completed tournament final matches (across League, Groups + KO, and Knockout) resolve `TournamentWinnerService`, hide action buttons, show a compact `Winner: <Player> · <Score>` trophy footer, and navigate straight to the tournament workspace on card tap.
  - Added `CupertinoPage` iOS-style page-turn transitions in `lib/app/router.dart`, interactive swipeable `PageView` workspace tabs (`BouncingScrollPhysics`) in `CompetitionWorkspaceScreen`, common borderless `Soft Blur` styling for both top `GlassAppBar` and floating bottom bar, and progressive 3-band blur + opacity feathering in `GlassAppBar` so scrolled content dissolves cleanly into the header.
  - Enabled `extendBodyBehindAppBar: true` with vertical frosted gradient fade in `GlassAppBar` (so scrolled content blends under the soft-blurred top bar) and tuned translucent frosted sheen + specular highlight in the floating workspace bottom tab bar (`floatingGlassOpacity`).
  - Updated `ScorekeeperTab` post-save UX so saving a result hides `+`/`-` steppers, `Save Result`, and `Reset` and displays `Edit` + `Next Match` controls; tapping `Edit` re-enables steppers, `Save Result`, and `Reset`.
  - Updated `ParticipantProfile` so `displayName` always highlights the player's name (`player.displayName`) alongside `teamLabel` (`displayAlias`), and rolled out `ParticipantNameLabel` across Home, Overview, Points Table, Scorekeeper, Knockout Bracket, and Winner Chart Prompts so club/team labels display cleanly below each player name.
  - Added `PointsTableApp` persistent `GoRouter` state so theme/color changes in Settings preserve the active route.
  - Added purposeful UI motion (`lib/ui/widgets/animated_entrance.dart`: `StaggeredEntrance`, `AnimatedScoreDigit`, `TactileScale`) across Home, Overview cards, and Scorekeeper steppers.
  - Added offline-safe `WinnerPromptBuilder` (`lib/domain/services/winner_prompt_builder.dart`) and sticky-action `WinnerPromptSheet` (`lib/features/competition_workspace/widgets/winner_prompt_sheet.dart`) unlocked only after tournament completion (`winner != null`), allowing style/aspect-ratio selection, custom instructions, live preview, clipboard copy, and native share.
  - Added a `Shuffle` action in `CreateCompetitionScreen` (visible once >=2 players are added) to randomize participant/seed order and rebalance Group A/B assignments.
  - Added `knockout_progression_test.dart`, `winner_prompt_builder_test.dart`, `v1 → v2` migration test, 12h score-lock test, dark-mode widget coverage, and `phase3_phase4_screens_test.dart`.

### Added (Earlier)
- **Phase 2 — Shared Local Platform & Management Screens**:
  - Added pure-Dart `ScheduleGenerator` (`lib/domain/services/schedule_generator.dart`) supporting round-robin `league`, `groups_knockout`, and seeded `knockout` brackets with automatic round-1 bye advancement.
  - Extended `CompetitionRepository` / `DriftCompetitionRepository` to atomically create competitions, inline new players, participants, generated matches, initial game details, and zeroed standings snapshots in one SQLite transaction.
  - Added shared Varsity Cobalt UI widgets (`GlassAppBar`, `GlassCircleButton`, `ParticipantAvatar`, `StatusPill`) in `lib/ui/widgets/`.
  - Implemented `HomeScreen`, `PlayersScreen`, `CompetitionsListScreen`, `CreateCompetitionScreen` (with inline player entry, club/team alias, format selector, and scoring rules), and `SettingsScreen` (Light/Dark/System theme toggle + local JSON backup export/share/copy & file/paste restore).
  - Added `file_picker` (`13.4.1`) and `share_plus` (`13.3.1`) for on-device backup file workflows.
  - Added `schedule_generator_test.dart`, `phase2_screens_test.dart`, and transactional fixture creation persistence tests.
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

### Added
- **Play Store Privacy Policy**: Added offline-first Privacy Policy pages in `docs/index.html`, `docs/privacy-policy.html`, and `docs/PRIVACY_POLICY.md` (with `docs/.nojekyll` for clean GitHub Pages `/docs` serving), documenting local-only SQLite storage, zero telemetry/network access, and user-initiated backup/share handling for Google Play Console Beta/Production.
- **Release Signing & Store Assets**: Added `android/key.properties.example`, `.gitignore` rules for `android/key.properties`/`*.jks`/`*.keystore`/`*.p12`, conditional release keystore loading in `android/app/build.gradle.kts` (safe debug fallback locally), and `docs/store/play_store_icon_512.png` (`512x512` Google Play hi-res icon).
- **App Logo & Launcher Icons**: Added the trophy & ascending bars emblem as the Android (adaptive + `<monochrome>` themed + `roundIcon` + mipmaps) and iOS launcher icon (`assets/images/app_logo.png`), updated the Android launcher label to `"Points Table"`, and integrated the logo into the `HomeScreen` `GlassAppBar` header matching light and dark themes.
- **Double-Back Exit Guard**: Wrapped `HomeScreen` with `PopScope` so a single system back press prompts `"Press back again to exit"` cleanly via SnackBar and exits only on a second back press within 2 seconds.
- **Multi-Player Team Football (`football_team`)**: Added real Football team squads (`CompetitionSquadMembers` in schema v4) and optional per-player match goal & assist tallying (`MatchGoalEvents`) with domain validation (`logged <= team goals/assists`), team squad builder & editor in `CreateCompetitionScreen`, team-focused `ScorekeeperTab` goal/assist steppers, and a canonical `Top scorers & assists` leaderboard in `PointsTableTab`.
- **Generic 1v1 Digital Sports Engine & Presets**: Generalized `FootballModule` into `HeadToHeadScoreModule` powering active presets `Football (Digital)` (`football_fc27`, preserving legacy data), `Fighting 1v1` (`tekken`), `Wrestling 1v1` (`wwe`), and `Custom 1v1 Game` (`custom_1v1` with custom game title & score unit), with adaptive scorekeeper tiebreaker/unit labels and Home sport cards (`iconForGameKey`).
- **Existing-Player Team Label Editing**: Added inline editing (`Edit team / label`) for any selected participant — including existing local players picked from quick chips — directly inside `CreateCompetitionScreen`.

### Changed
- Updated active game preset display names (`Football (Digital)`, `Fighting 1v1`, `Wrestling 1v1`), form hints, and added a Play Store policy-compliant store listing draft (`docs/store/play_store_listing.md`) removing third-party trademarks.
- Updated Android `namespace`/`applicationId` (`com.rishiqwerty.points_table`), Kotlin `MainActivity` package path, iOS `PRODUCT_BUNDLE_IDENTIFIER` (`com.rishiqwerty.pointsTable`), and Privacy Policy metadata to `com.rishiqwerty.points_table`.
- Enabled R8 code minification (`isMinifyEnabled = true`), Android resource shrinking (`isShrinkResources = true`), and native library Deflate compression (`packaging.jniLibs.useLegacyPackaging = true`) in `android/app/build.gradle.kts` + `android/app/proguard-rules.pro`, reducing standalone `arm64-v8a` release APK size from `22.6 MB` (`216 MB` debug APK) down to `11.0 MB`.
- Added `GlassAppBar.nestedTabTopPadding` (`MediaQuery.paddingOf(context).top + 28dp`) and applied it uniformly across `OverviewTab`, `PointsTableTab`, `ScorekeeperTab`, and `KnockoutBracketTab` so competition workspace content starts lower and cleanly clears the top bar and scroll-blend fade zone.
- Updated `architecture.md`, `database.md`, `docs/design-audit.md`, `PROGRESS.md`, and `README.md` with Phase 1–4 deliverables, schema v4 multi-player squads/goal events, generalized 1v1 game presets, and setup commands.

### Fixed
- Fixed top-bar scroll cutoff seam in `GlassAppBar` (`Soft Blur`) by replacing clipped `BackdropFilter` bands on the soft-blur path with `SoftHeaderScrollBlend` (`ShaderMask` with `BlendMode.dstIn` dissolving scrolling body content seamlessly below the header subtitle) paired with a smooth top-to-bottom `GlassAppBar` surface mist gradient across all extended-app-bar screens.
- Fixed highlighted `STAGE` summary strip contrast in `OverviewTab` (switching `isHighlighted` text & label from `scheme.onPrimary` to `Colors.white`) and replaced Home's `'Scoreboards & Knockouts'` subtitle truncation with `'Local scoreboards'` plus League champion summary (`Winner: <Champion> · <X pts>`).
- Fixed initial top-bar overlap across standalone `extendBodyBehindAppBar: true` routes (`HomeScreen`, `SettingsScreen`, `CreateCompetitionScreen`, `PlayersScreen`, `CompetitionsListScreen`) by using `GlassAppBar.screenTopPadding(context)` (`statusBar + barHeight + gutterMd`) instead of the outer `Scaffold` context's status-bar-only padding, and set `GlassAppBar.barHeight = 76` for reliable header clearance on scaled fonts.
- Wrapped the `Knockout tie — Penalties` row label in `Expanded` inside `ScorekeeperTab` to prevent horizontal overflow on narrow (390px) viewports.
- Placed the 5- and 9-player Knockout 3-option card directly below the format selector in `CreateCompetitionScreen` and added a mandatory confirmation bottom sheet on submit so users always see and confirm their choice (Change to League / Play-In / Best-Winner vs Extra).
- Generalized Play-In & Best-Winner Knockout scheduling and progression to support both 5-player and 9-player brackets.
- Filtered automatic Round-1 Bye placeholders out of `ScorekeeperTab` fixtures, rendered bye advancements cleanly as `AUTO-ADVANCES` in `KnockoutBracketTab`, and kept the just-saved match selected in `ScorekeeperTab` after saving.
- Wrapped `HomeScreen` header rows and `CreateCompetitionScreen` sport `DropdownButtonFormField` with overflow guards (`Expanded`/`Flexible`, `isExpanded: true`) to prevent 390px mobile viewport overflows.
- Fixed remaining dark-mode contrast issues where hero cards (`HomeScreen`, `OverviewTab`, `KnockoutBracketTab`) rendered near-white text on light pastel `scheme.primary` (now switched to deep `scheme.primaryContainer` + `Colors.white` in dark mode), added explicit `chipTheme`, `radioTheme`, `textButtonTheme`, and `outlinedButtonTheme` in `VarsityCobaltTheme`, and ensured `color: scheme.onSurface` / `onSurfaceVariant` on `PointsTableTab`, `ScorekeeperTab`, and `OverviewTab` typography spans.

### Tests
- `flutter analyze`: 0 issues found.
- `flutter test`: 37/37 tests passed (`schedule_generator_test.dart`, `knockout_progression_test.dart`, `winner_prompt_builder_test.dart`, `football_module_test.dart`, `database_foundation_test.dart`, `phase2_screens_test.dart`, `phase3_phase4_screens_test.dart`, `widget_test.dart`).
