import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:points_table/data/local/app_database.dart';
import 'package:points_table/data/local/game_details_adapter.dart';
import 'package:points_table/data/local/repositories/drift_backup_repository.dart';
import 'package:points_table/data/local/repositories/drift_competition_repository.dart';
import 'package:points_table/data/local/repositories/drift_game_repository.dart';
import 'package:points_table/data/local/repositories/drift_match_repository.dart';
import 'package:points_table/data/local/repositories/drift_player_repository.dart';
import 'package:points_table/data/local/repositories/drift_settings_repository.dart';
import 'package:points_table/domain/games/game_module.dart';
import 'package:points_table/domain/models/app_settings.dart';
import 'package:points_table/domain/models/competition.dart';
import 'package:points_table/domain/models/football_events.dart';
import 'package:points_table/domain/models/game_definition.dart';
import 'package:points_table/domain/models/match_record.dart';
import 'package:points_table/domain/models/player.dart';
import 'package:points_table/domain/models/validation_result.dart';
import 'package:points_table/domain/services/knockout_progression_planner.dart';
import 'package:points_table/domain/services/schedule_generator.dart';
import 'package:points_table/domain/services/tournament_winner_service.dart';
import 'package:points_table/games/football/football_models.dart';
import 'package:points_table/games/football/football_module.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

void main() {
  const footballTeam = FootballTeamModule();
  const football = FootballModule();
  const tekken = TekkenModule();
  const wwe = WweModule();
  const custom1v1 = Custom1v1Module();
  final gameRegistry = GameRegistry(const [
    footballTeam,
    football,
    tekken,
    wwe,
    custom1v1,
  ]);
  final detailsRegistry = LocalGameDetailsRegistry(const [
    FootballLocalDetailsAdapter(gameId: FootballTeamModule.gameSlug),
    FootballLocalDetailsAdapter(gameId: FootballModule.gameSlug),
    FootballLocalDetailsAdapter(gameId: TekkenModule.gameSlug),
    FootballLocalDetailsAdapter(gameId: WweModule.gameSlug),
    FootballLocalDetailsAdapter(gameId: Custom1v1Module.gameSlug),
  ]);
  final now = DateTime.utc(2026, 12, 4, 18);

  late AppDatabase db;
  late DriftGameRepository gameRepo;
  late DriftPlayerRepository playerRepo;
  late DriftCompetitionRepository compRepo;
  late DriftMatchRepository matchRepo;
  late DriftSettingsRepository settingsRepo;
  late DriftBackupRepository backupRepo;

  void bindRepos(AppDatabase database) {
    db = database;
    gameRepo = DriftGameRepository(db);
    playerRepo = DriftPlayerRepository(db);
    compRepo = DriftCompetitionRepository(db, detailsRegistry);
    matchRepo = DriftMatchRepository(db, detailsRegistry);
    settingsRepo = DriftSettingsRepository(db);
    backupRepo = DriftBackupRepository(db, gameRegistry, matchRepo);
  }

  setUp(() {
    bindRepos(AppDatabase.inMemory());
  });

  tearDown(() async {
    await db.close();
  });

  test('seeds game catalogue with Football, 1v1 digital presets, and upcoming sports', () async {
    final games = await gameRepo.listGames();
    expect(games.map((g) => g.id).toList(), [
      'football_team',
      'football_fc27',
      'tekken',
      'wwe',
      'card_games',
      'custom_1v1',
      'basketball',
      'badminton',
      'cricket',
    ]);
    expect(games.take(6).every((g) => g.isActive), isTrue);
    expect(games.skip(6).every((g) => !g.isActive), isTrue);
  });

  test('player CRUD, archive behavior, and history protection', () async {
    final player = Player(
      id: 'p1',
      displayName: 'Dorm United',
      shortCode: 'DU',
      badgeColorKey: BadgeColorKey.primary,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    await playerRepo.savePlayer(player);
    await playerRepo.savePlayer(player.copyWith(displayName: 'Dorm Utd'));

    var active = await playerRepo.listPlayers();
    expect(active.single.displayName, 'Dorm Utd');

    // Archive hides from default list while keeping record intact.
    await playerRepo.setArchived('p1', archived: true);
    expect(await playerRepo.listPlayers(), isEmpty);
    expect((await playerRepo.listPlayers(includeArchived: true)).length, 1);

    // Unarchive & attach to competition -> hard delete must be rejected.
    await playerRepo.setArchived('p1', archived: false);
    await compRepo.createCompetitionWithParticipants(
      competition: Competition(
        id: 'c1',
        gameId: FootballModule.gameSlug,
        name: 'Weekend Cup',
        format: CompetitionFormat.league,
        status: CompetitionStatus.active,
        scoringConfigJson: football.defaultScoringConfigJson(),
        createdAt: now,
        updatedAt: now,
      ),
      newPlayersToCreate: const [],
      participants: [
        CompetitionParticipant(
          id: 'cp1',
          competitionId: 'c1',
          playerId: 'p1',
          status: ParticipantStatus.active,
          joinedAt: now,
        ),
      ],
    );

    await expectLater(
      () => playerRepo.deletePlayerIfUnused('p1'),
      throwsA(isA<DomainValidationException>()),
    );
  });

  test('empty competition standings, match lifecycle, edit reconciliation, voiding, and version guard', () async {
    final p1 = Player(
      id: 'p1',
      displayName: 'Ali',
      shortCode: 'AL',
      badgeColorKey: BadgeColorKey.primary,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    final p2 = Player(
      id: 'p2',
      displayName: 'Sam',
      shortCode: 'SA',
      badgeColorKey: BadgeColorKey.secondary,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );

    await compRepo.createCompetitionWithParticipants(
      competition: Competition(
        id: 'c1',
        gameId: FootballModule.gameSlug,
        name: 'FC 27 League',
        format: CompetitionFormat.league,
        status: CompetitionStatus.active,
        scoringConfigJson: football.defaultScoringConfigJson(),
        createdAt: now,
        updatedAt: now,
      ),
      newPlayersToCreate: [p1, p2],
      participants: [
        CompetitionParticipant(
          id: 'cp1',
          competitionId: 'c1',
          playerId: 'p1',
          status: ParticipantStatus.active,
          joinedAt: now,
        ),
        CompetitionParticipant(
          id: 'cp2',
          competitionId: 'c1',
          playerId: 'p2',
          status: ParticipantStatus.active,
          joinedAt: now,
        ),
      ],
    );

    // Rebuild empty competition -> 0 played for all participants.
    await matchRepo.rebuildCompetitionStandings(
      competitionId: 'c1',
      gameModule: football,
    );
    var standings = await compRepo.listStandings('c1');
    expect(standings.length, 2);
    expect(standings.every((s) => s.played == 0 && s.points == 0), isTrue);

    // Save completed match (Ali 3 - 1 Sam).
    final match = MatchRecord(
      id: 'm1',
      competitionId: 'c1',
      stage: MatchStage.league,
      roundNumber: 1,
      status: MatchStatus.completed,
      playedAt: now,
      version: 1,
      createdAt: now,
      updatedAt: now,
    );
    const matchParticipants = [
      MatchParticipant(
        id: 'mp1',
        matchId: 'm1',
        competitionParticipantId: 'cp1',
        slot: 1,
      ),
      MatchParticipant(
        id: 'mp2',
        matchId: 'm1',
        competitionParticipantId: 'cp2',
        slot: 2,
      ),
    ];

    await matchRepo.saveMatchWithDetails(
      match: match,
      participants: matchParticipants,
      details: FootballMatchDetails(
        matchId: 'm1',
        side1Goals: 3,
        side2Goals: 1,
        updatedAt: now,
      ),
      gameModule: football,
    );

    standings = await compRepo.listStandings('c1');
    expect(standings.first.competitionParticipantId, 'cp1');
    expect(standings.first.points, 3);
    expect(standings.first.gameStats['gd'], 2);

    // Stale expectedVersion prevents duplicate/conflicting overwrite.
    await expectLater(
      () => matchRepo.saveMatchWithDetails(
        match: match,
        participants: matchParticipants,
        details: FootballMatchDetails(
          matchId: 'm1',
          side1Goals: 0,
          side2Goals: 2,
          updatedAt: now,
        ),
        gameModule: football,
        expectedVersion: 99,
      ),
      throwsA(isA<ConcurrencyException>()),
    );

    // Edit completed match to Sam 2 - 0 Ali -> standings reverse and reconcile cleanly.
    await matchRepo.saveMatchWithDetails(
      match: match,
      participants: matchParticipants,
      details: FootballMatchDetails(
        matchId: 'm1',
        side1Goals: 0,
        side2Goals: 2,
        updatedAt: now.add(const Duration(minutes: 5)),
      ),
      gameModule: football,
      expectedVersion: 1,
    );

    standings = await compRepo.listStandings('c1');
    expect(standings.first.competitionParticipantId, 'cp2');
    expect(standings.first.points, 3);
    expect(standings.last.points, 0);

    // Voiding match removes its points and goals from standings.
    await matchRepo.transitionMatchStatus(
      matchId: 'm1',
      nextStatus: MatchStatus.voided,
      gameModule: football,
      notes: 'Disconnected match',
    );
    standings = await compRepo.listStandings('c1');
    expect(standings.every((s) => s.played == 0 && s.points == 0), isTrue);

    // Removing participant who has a match record is rejected.
    await expectLater(
      () => compRepo.removeParticipantIfNoMatches('cp1'),
      throwsA(isA<DomainValidationException>()),
    );
  });

  test('persists across database reopen and round-trips local JSON backup', () async {
    final tempDir = await Directory.systemTemp.createTemp('points_table_test_');
    addTearDown(() => tempDir.delete(recursive: true));
    final dbFile = File(p.join(tempDir.path, 'test.sqlite'));

    await db.close();
    bindRepos(AppDatabase(NativeDatabase(dbFile)));

    await settingsRepo.setThemeMode(AppThemeMode.dark);
    await settingsRepo.setAccentPreset(AppAccentPreset.pitchEmerald);
    await compRepo.createCompetitionWithParticipants(
      competition: Competition(
        id: 'c-persist',
        gameId: FootballModule.gameSlug,
        name: 'Northside 7s Cup',
        format: CompetitionFormat.groupsKnockout,
        status: CompetitionStatus.active,
        qualificationCutoff: 4,
        scoringConfigJson: football.defaultScoringConfigJson(),
        createdAt: now,
        updatedAt: now,
      ),
      newPlayersToCreate: [
        Player(
          id: 'p-du',
          displayName: 'Dorm Utd',
          shortCode: 'DU',
          badgeColorKey: BadgeColorKey.primary,
          isArchived: false,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      participants: [
        CompetitionParticipant(
          id: 'cp-du',
          competitionId: 'c-persist',
          playerId: 'p-du',
          groupLabel: 'A',
          status: ParticipantStatus.active,
          joinedAt: now,
        ),
      ],
    );

    final backupJson = await backupRepo.exportToJson();

    // Close and reopen file database to verify restart persistence.
    await db.close();
    bindRepos(AppDatabase(NativeDatabase(dbFile)));

    expect((await settingsRepo.loadSettings()).themeMode, AppThemeMode.dark);
    expect((await compRepo.findById('c-persist'))?.name, 'Northside 7s Cup');

    // Invalid backup payload must fail without wiping existing data.
    await expectLater(
      () => backupRepo.restoreFromJson('{"backupVersion": 999}'),
      throwsA(isA<DomainValidationException>()),
    );
    expect((await compRepo.findById('c-persist'))?.name, 'Northside 7s Cup');

    // Restore into a fresh in-memory database and verify restored data + standings.
    await db.close();
    bindRepos(AppDatabase.inMemory());
    final summary = await backupRepo.restoreFromJson(backupJson);
    expect(summary.playersCount, 1);
    expect(summary.competitionsCount, 1);
    expect((await compRepo.findById('c-persist'))?.name, 'Northside 7s Cup');
    expect((await settingsRepo.loadSettings()).themeMode, AppThemeMode.dark);
    expect(
      (await settingsRepo.loadSettings()).accentPreset,
      AppAccentPreset.pitchEmerald,
    );
  });

  test('enforces SQLite foreign keys, CHECK constraints, and schemaVersion v5', () async {
    expect(db.schemaVersion, 5);
    final fkResult = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fkResult.data['foreign_keys'], 1);

    await expectLater(
      () => db.customStatement(
        "INSERT INTO competitions (id, game_id, name, format, status, scoring_config_json, created_at, updated_at) "
        "VALUES ('bad-comp', 'nonexistent_game', 'Bad', 'league', 'active', '{}', 0, 0)",
      ),
      throwsA(anything),
    );

    await expectLater(
      () => db.customStatement(
        "INSERT INTO competitions (id, game_id, name, format, status, scoring_config_json, created_at, updated_at) "
        "VALUES ('bad-fmt', 'football_fc27', 'Bad', 'invalid_format', 'active', '{}', 0, 0)",
      ),
      throwsA(anything),
    );
  });

  test('atomically creates competition, inline players, fixtures, details, and initial standings', () async {
    const generator = ScheduleGenerator();
    var idCounter = 0;
    final comp = Competition(
      id: 'c-gen',
      gameId: FootballModule.gameSlug,
      name: 'Generated Cup',
      format: CompetitionFormat.league,
      status: CompetitionStatus.active,
      scoringConfigJson: football.defaultScoringConfigJson(),
      createdAt: now,
      updatedAt: now,
    );
    final players = [
      Player(
        id: 'pg-1',
        displayName: 'Player One',
        shortCode: 'PO',
        badgeColorKey: BadgeColorKey.primary,
        isArchived: false,
        createdAt: now,
        updatedAt: now,
      ),
      Player(
        id: 'pg-2',
        displayName: 'Player Two',
        shortCode: 'PT',
        badgeColorKey: BadgeColorKey.secondary,
        isArchived: false,
        createdAt: now,
        updatedAt: now,
      ),
      Player(
        id: 'pg-3',
        displayName: 'Player Three',
        shortCode: 'P3',
        badgeColorKey: BadgeColorKey.tertiary,
        isArchived: false,
        createdAt: now,
        updatedAt: now,
      ),
    ];
    final cps = [
      for (var i = 0; i < players.length; i++)
        CompetitionParticipant(
          id: 'cpg-${i + 1}',
          competitionId: comp.id,
          playerId: players[i].id,
          seed: i + 1,
          status: ParticipantStatus.active,
          joinedAt: now,
        ),
    ];
    final generated = generator.generate(
      competition: comp,
      participants: cps,
      idFactory: () => 'gen-${++idCounter}',
      now: now,
    );

    await compRepo.createCompetitionWithParticipants(
      competition: comp,
      newPlayersToCreate: players,
      participants: cps,
      generatedMatches: generated,
      gameModule: football,
    );

    final matches = await matchRepo.listCompetitionMatches(comp.id);
    expect(matches.length, 3);
    final details = await db.select(db.footballMatchDetailsTable).get();
    expect(details.length, 3);
    final standings = await compRepo.listStandings(comp.id);
    expect(standings.length, 3);
    expect(standings.every((s) => s.played == 0), isTrue);
  });

  test('migrates v1 SQLite database to v2 preserving existing matches and enabling play_in/round_of_16', () async {
    final tempDir = await Directory.systemTemp.createTemp('points_table_mig_');
    addTearDown(() => tempDir.delete(recursive: true));
    final dbFile = File(p.join(tempDir.path, 'v1.sqlite'));

    // Build an explicit v1 schema manually and seed rows before opening AppDatabase v2.
    final raw = sql.sqlite3.open(dbFile.path);
    raw.execute('''
      PRAGMA user_version = 1;
      CREATE TABLE games (
        id TEXT PRIMARY KEY NOT NULL,
        name TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        status TEXT NOT NULL CHECK (status IN ('active', 'coming_soon', 'disabled')),
        sort_order INTEGER NOT NULL DEFAULT 0
      );
      CREATE TABLE players (
        id TEXT PRIMARY KEY NOT NULL,
        display_name TEXT NOT NULL,
        short_code TEXT NOT NULL,
        badge_color_key TEXT NOT NULL,
        is_archived INTEGER NOT NULL DEFAULT 0 CHECK (is_archived IN (0, 1)),
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE competitions (
        id TEXT PRIMARY KEY NOT NULL,
        game_id TEXT NOT NULL REFERENCES games(id) ON DELETE RESTRICT,
        name TEXT NOT NULL,
        format TEXT NOT NULL CHECK (format IN ('league', 'groups_knockout', 'knockout')),
        status TEXT NOT NULL CHECK (status IN ('draft', 'active', 'completed', 'archived')),
        qualification_cutoff INTEGER,
        scoring_config_json TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE competition_participants (
        id TEXT PRIMARY KEY NOT NULL,
        competition_id TEXT NOT NULL REFERENCES competitions(id) ON DELETE CASCADE,
        player_id TEXT NOT NULL REFERENCES players(id) ON DELETE RESTRICT,
        display_alias TEXT,
        group_label TEXT,
        seed INTEGER,
        status TEXT NOT NULL CHECK (status IN ('active', 'withdrawn')),
        joined_at INTEGER NOT NULL,
        UNIQUE(competition_id, player_id)
      );
      CREATE TABLE matches (
        id TEXT PRIMARY KEY NOT NULL,
        competition_id TEXT NOT NULL REFERENCES competitions(id) ON DELETE CASCADE,
        stage TEXT NOT NULL CHECK (stage IN ('league', 'group', 'quarter_final', 'semi_final', 'final')),
        round_number INTEGER NOT NULL DEFAULT 1,
        match_label TEXT,
        venue_label TEXT,
        bracket_slot INTEGER,
        feeder_match1_id TEXT,
        feeder_match2_id TEXT,
        status TEXT NOT NULL CHECK (status IN ('scheduled', 'in_progress', 'completed', 'cancelled', 'voided')),
        scheduled_at INTEGER,
        played_at INTEGER,
        notes TEXT,
        version INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE match_participants (
        id TEXT PRIMARY KEY NOT NULL,
        match_id TEXT NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
        competition_participant_id TEXT NOT NULL REFERENCES competition_participants(id) ON DELETE RESTRICT,
        slot INTEGER NOT NULL CHECK (slot >= 1),
        outcome TEXT CHECK (outcome IS NULL OR outcome IN ('win', 'draw', 'loss')),
        points_awarded REAL,
        UNIQUE(match_id, competition_participant_id),
        UNIQUE(match_id, slot)
      );
      CREATE TABLE football_match_details (
        match_id TEXT PRIMARY KEY NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
        side1_goals INTEGER NOT NULL DEFAULT 0 CHECK (side1_goals >= 0),
        side2_goals INTEGER NOT NULL DEFAULT 0 CHECK (side2_goals >= 0),
        period_label TEXT,
        minute_mark INTEGER,
        penalties_side1 INTEGER,
        penalties_side2 INTEGER,
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE point_adjustments (
        id TEXT PRIMARY KEY NOT NULL,
        competition_id TEXT NOT NULL REFERENCES competitions(id) ON DELETE CASCADE,
        competition_participant_id TEXT NOT NULL REFERENCES competition_participants(id) ON DELETE RESTRICT,
        points_delta REAL NOT NULL,
        reason TEXT NOT NULL,
        created_at INTEGER NOT NULL
      );
      CREATE TABLE standings_snapshots (
        competition_id TEXT NOT NULL REFERENCES competitions(id) ON DELETE CASCADE,
        competition_participant_id TEXT NOT NULL REFERENCES competition_participants(id) ON DELETE CASCADE,
        rank INTEGER NOT NULL,
        played INTEGER NOT NULL DEFAULT 0,
        wins INTEGER NOT NULL DEFAULT 0,
        draws INTEGER NOT NULL DEFAULT 0,
        losses INTEGER NOT NULL DEFAULT 0,
        points REAL NOT NULL DEFAULT 0,
        recent_form_json TEXT NOT NULL DEFAULT '[]',
        game_stats_json TEXT NOT NULL DEFAULT '{}',
        rebuilt_at INTEGER NOT NULL,
        PRIMARY KEY (competition_id, competition_participant_id)
      );
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY NOT NULL,
        value TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      );
      INSERT INTO games VALUES ('football_fc27', 'Football', 'EA SPORTS FC 27', 'sports_soccer', 'active', 1);
      INSERT INTO players VALUES ('p1', 'Player 1', 'P1', 'primary', 0, 1, 1);
      INSERT INTO players VALUES ('p2', 'Player 2', 'P2', 'secondary', 0, 1, 1);
      INSERT INTO competitions VALUES ('c1', 'football_fc27', 'V1 Cup', 'league', 'active', NULL, '{}', 1, 1);
      INSERT INTO competition_participants VALUES ('cp1', 'c1', 'p1', NULL, NULL, 1, 'active', 1);
      INSERT INTO competition_participants VALUES ('cp2', 'c1', 'p2', NULL, NULL, 2, 'active', 1);
      INSERT INTO matches VALUES ('m1', 'c1', 'league', 1, 'MD 1', NULL, NULL, NULL, NULL, 'completed', NULL, 1, NULL, 1, 1, 1);
      INSERT INTO match_participants VALUES ('mp1', 'm1', 'cp1', 1, 'win', 3);
      INSERT INTO match_participants VALUES ('mp2', 'm1', 'cp2', 2, 'loss', 0);
      INSERT INTO football_match_details VALUES ('m1', 2, 0, 'FT', NULL, NULL, NULL, 1);
    ''');
    raw.close();

    await db.close();
    bindRepos(AppDatabase(NativeDatabase(dbFile)));

    final existingMatch = await matchRepo.findMatchById('m1');
    expect(existingMatch?.matchLabel, 'MD 1');
    final existingParts = await matchRepo.listMatchParticipants('m1');
    expect(existingParts.length, 2);

    // Verify new v2 stages (play_in, round_of_16) are now permitted by CHECK constraint.
    await matchRepo.saveMatchWithDetails(
      match: MatchRecord(
        id: 'm-playin',
        competitionId: 'c1',
        stage: MatchStage.playIn,
        roundNumber: 1,
        matchLabel: 'Play-In',
        status: MatchStatus.scheduled,
        version: 1,
        createdAt: now,
        updatedAt: now,
      ),
      participants: const [
        MatchParticipant(
          id: 'mp-pi-1',
          matchId: 'm-playin',
          competitionParticipantId: 'cp1',
          slot: 1,
        ),
        MatchParticipant(
          id: 'mp-pi-2',
          matchId: 'm-playin',
          competitionParticipantId: 'cp2',
          slot: 2,
        ),
      ],
      details: FootballMatchDetails(
        matchId: 'm-playin',
        side1Goals: 0,
        side2Goals: 0,
        updatedAt: now,
      ),
      gameModule: football,
    );

    expect((await matchRepo.findMatchById('m-playin'))?.stage, MatchStage.playIn);
  });

  test('locks scores 12h after tournament completion while allowing name edits', () async {
    var currentClock = DateTime.utc(2026, 12, 5, 12, 0);
    final clockedMatchRepo = DriftMatchRepository(
      db,
      detailsRegistry,
      const KnockoutProgressionPlanner(),
      const TournamentWinnerService(),
      () => currentClock,
    );

    final p1 = Player(
      id: 'pl-1',
      displayName: 'Alpha',
      shortCode: 'AL',
      badgeColorKey: BadgeColorKey.primary,
      isArchived: false,
      createdAt: currentClock,
      updatedAt: currentClock,
    );
    final p2 = Player(
      id: 'pl-2',
      displayName: 'Beta',
      shortCode: 'BE',
      badgeColorKey: BadgeColorKey.secondary,
      isArchived: false,
      createdAt: currentClock,
      updatedAt: currentClock,
    );
    final comp = Competition(
      id: 'c-lock',
      gameId: FootballModule.gameSlug,
      name: 'Lock Cup',
      format: CompetitionFormat.league,
      status: CompetitionStatus.active,
      scoringConfigJson: football.defaultScoringConfigJson()
        ..['scoreLockHours'] = 12,
      createdAt: currentClock,
      updatedAt: currentClock,
    );
    final cps = [
      CompetitionParticipant(
        id: 'cpl-1',
        competitionId: comp.id,
        playerId: p1.id,
        status: ParticipantStatus.active,
        joinedAt: currentClock,
      ),
      CompetitionParticipant(
        id: 'cpl-2',
        competitionId: comp.id,
        playerId: p2.id,
        status: ParticipantStatus.active,
        joinedAt: currentClock,
      ),
    ];

    await compRepo.createCompetitionWithParticipants(
      competition: comp,
      newPlayersToCreate: [p1, p2],
      participants: cps,
    );

    final match = MatchRecord(
      id: 'ml-1',
      competitionId: comp.id,
      stage: MatchStage.league,
      roundNumber: 1,
      status: MatchStatus.completed,
      playedAt: currentClock,
      version: 1,
      createdAt: currentClock,
      updatedAt: currentClock,
    );
    const parts = [
      MatchParticipant(
        id: 'mpl-1',
        matchId: 'ml-1',
        competitionParticipantId: 'cpl-1',
        slot: 1,
      ),
      MatchParticipant(
        id: 'mpl-2',
        matchId: 'ml-1',
        competitionParticipantId: 'cpl-2',
        slot: 2,
      ),
    ];

    await clockedMatchRepo.saveMatchWithDetails(
      match: match,
      participants: parts,
      details: FootballMatchDetails(
        matchId: 'ml-1',
        side1Goals: 2,
        side2Goals: 0,
        updatedAt: currentClock,
      ),
      gameModule: football,
    );

    final completedComp = (await compRepo.findById(comp.id))!;
    expect(completedComp.status, CompetitionStatus.completed);
    expect(completedComp.completedAt, currentClock);

    // 11 hours later: score edit still allowed.
    currentClock = currentClock.add(const Duration(hours: 11));
    await clockedMatchRepo.saveMatchWithDetails(
      match: match,
      participants: parts,
      details: FootballMatchDetails(
        matchId: 'ml-1',
        side1Goals: 3,
        side2Goals: 1,
        updatedAt: currentClock,
      ),
      gameModule: football,
    );

    // 12 hours + 5 minutes after completion: score update blocked.
    currentClock = completedComp.completedAt!.add(const Duration(hours: 12, minutes: 5));
    await expectLater(
      () => clockedMatchRepo.saveMatchWithDetails(
        match: match,
        participants: parts,
        details: FootballMatchDetails(
          matchId: 'ml-1',
          side1Goals: 0,
          side2Goals: 1,
          updatedAt: currentClock,
        ),
        gameModule: football,
      ),
      throwsA(isA<DomainValidationException>()),
    );

    // Editing tournament name still works after scores are locked.
    await compRepo.updateCompetition(
      completedComp.copyWith(name: 'Renamed Lock Cup', updatedAt: currentClock),
    );
    expect((await compRepo.findById(comp.id))?.name, 'Renamed Lock Cup');
  });

  test('Team Football squads, goal/assist logging, validation & backup round-trip', () async {
    final p1 = Player(
      id: 'pt1',
      displayName: 'Atul',
      shortCode: 'AT',
      badgeColorKey: BadgeColorKey.primary,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    final p2 = Player(
      id: 'pt2',
      displayName: 'Karan',
      shortCode: 'KA',
      badgeColorKey: BadgeColorKey.secondary,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    final p3 = Player(
      id: 'pt3',
      displayName: 'Sagar',
      shortCode: 'SA',
      badgeColorKey: BadgeColorKey.tertiary,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    final p4 = Player(
      id: 'pt4',
      displayName: 'Faiz',
      shortCode: 'FA',
      badgeColorKey: BadgeColorKey.variant,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );

    final comp = Competition(
      id: 'comp-team-1',
      gameId: FootballTeamModule.gameSlug,
      name: 'Pitch 5s Cup',
      format: CompetitionFormat.league,
      status: CompetitionStatus.active,
      scoringConfigJson: footballTeam.defaultScoringConfigJson(),
      createdAt: now,
      updatedAt: now,
    );
    final cp1 = CompetitionParticipant(
      id: 'cpt1',
      competitionId: comp.id,
      playerId: p1.id,
      displayAlias: 'Northside FC',
      seed: 1,
      status: ParticipantStatus.active,
      joinedAt: now,
    );
    final cp2 = CompetitionParticipant(
      id: 'cpt2',
      competitionId: comp.id,
      playerId: p3.id,
      displayAlias: 'Southside United',
      seed: 2,
      status: ParticipantStatus.active,
      joinedAt: now,
    );
    final squads = [
      SquadMember(
        id: 'sm1',
        competitionId: comp.id,
        competitionParticipantId: cp1.id,
        playerId: p1.id,
        roleLabel: 'Captain',
        joinedAt: now,
      ),
      SquadMember(
        id: 'sm2',
        competitionId: comp.id,
        competitionParticipantId: cp1.id,
        playerId: p2.id,
        joinedAt: now,
      ),
      SquadMember(
        id: 'sm3',
        competitionId: comp.id,
        competitionParticipantId: cp2.id,
        playerId: p3.id,
        roleLabel: 'Captain',
        joinedAt: now,
      ),
      SquadMember(
        id: 'sm4',
        competitionId: comp.id,
        competitionParticipantId: cp2.id,
        playerId: p4.id,
        joinedAt: now,
      ),
    ];
    final matches = const ScheduleGenerator().generate(
      competition: comp,
      participants: [cp1, cp2],
      idFactory: () => 'tm-${comp.id}-${DateTime.now().microsecondsSinceEpoch}',
      now: now,
    );
    final match = matches.single.match;
    final matchParts = matches.single.participants;

    await compRepo.createCompetitionWithParticipants(
      competition: comp,
      newPlayersToCreate: [p1, p2, p3, p4],
      participants: [cp1, cp2],
      squadMembers: squads,
      generatedMatches: matches,
      gameModule: footballTeam,
    );

    final loadedProfiles = await compRepo.listParticipants(comp.id);
    expect(loadedProfiles.first.squadMembers.map((e) => e.displayName), ['Atul', 'Karan']);
    expect(loadedProfiles.first.primaryLabel, 'Northside FC');

    final completedMatch = MatchRecord(
      id: match.id,
      competitionId: comp.id,
      stage: match.stage,
      roundNumber: match.roundNumber,
      matchLabel: match.matchLabel,
      status: MatchStatus.completed,
      playedAt: now,
      version: match.version,
      createdAt: match.createdAt,
      updatedAt: now,
    );

    // Reject logged goals exceeding team match goals.
    await expectLater(
      () => matchRepo.saveMatchWithDetails(
        match: completedMatch,
        participants: matchParts,
        details: FootballMatchDetails(
          matchId: match.id,
          side1Goals: 1,
          side2Goals: 0,
          updatedAt: now,
        ),
        gameModule: footballTeam,
        goalEvents: [
          MatchGoalEvent(
            id: 'ge-bad',
            matchId: match.id,
            competitionId: comp.id,
            competitionParticipantId: cp1.id,
            scorerPlayerId: p1.id,
            goals: 2,
            assists: 0,
            updatedAt: now,
          ),
        ],
      ),
      throwsA(isA<DomainValidationException>()),
    );

    // Save valid 2-1 score with goals + assists.
    await matchRepo.saveMatchWithDetails(
      match: completedMatch,
      participants: matchParts,
      details: FootballMatchDetails(
        matchId: match.id,
        side1Goals: 2,
        side2Goals: 1,
        updatedAt: now,
      ),
      gameModule: footballTeam,
      goalEvents: [
        MatchGoalEvent(
          id: 'ge1',
          matchId: match.id,
          competitionId: comp.id,
          competitionParticipantId: cp1.id,
          scorerPlayerId: p1.id,
          goals: 2,
          assists: 0,
          updatedAt: now,
        ),
        MatchGoalEvent(
          id: 'ge2',
          matchId: match.id,
          competitionId: comp.id,
          competitionParticipantId: cp1.id,
          scorerPlayerId: p2.id,
          goals: 0,
          assists: 1,
          updatedAt: now,
        ),
      ],
    );

    final goalStats = await matchRepo.watchCompetitionPlayerGoalStats(comp.id).first;
    expect(goalStats.length, 2);
    expect(goalStats.first.playerId, p1.id);
    expect(goalStats.first.goals, 2);
    expect(goalStats[1].playerId, p2.id);
    expect(goalStats[1].assists, 1);

    // Backup export + restore preserves squads and goal events.
    final jsonBackup = await backupRepo.exportToJson();
    final restoreSummary = await backupRepo.restoreFromJson(jsonBackup);
    expect(restoreSummary.playersCount, 4);
    expect(restoreSummary.competitionsCount, 1);
    final restoredStats =
        await matchRepo.watchCompetitionPlayerGoalStats(comp.id).first;
    expect(restoredStats.first.goals, 2);
  });

  test('Tekken, WWE, and Custom 1v1 presets use shared engine with custom metadata', () {
    final customComp = Competition(
      id: 'c-custom',
      gameId: Custom1v1Module.gameSlug,
      name: 'Friday Arcade',
      format: CompetitionFormat.league,
      status: CompetitionStatus.active,
      scoringConfigJson: const FootballScoringConfig(
        customGameName: 'Mortal Kombat 1',
        scoreUnit: 'Rounds',
      ).toJson(),
      createdAt: now,
      updatedAt: now,
    );
    expect(custom1v1.displayTitleFor(customComp), 'Mortal Kombat 1');
    expect(custom1v1.scoreUnitFor(customComp), 'Rounds');
    expect(tekken.defaultScoreUnit, 'Rounds');
    expect(wwe.defaultTiebreakerLabel, 'Overtime');

    const cardModule = CardGameModule();
    final cardComp = Competition(
      id: 'c-card',
      gameId: CardGameModule.gameSlug,
      name: 'Friday Poker Night',
      format: CompetitionFormat.league,
      status: CompetitionStatus.active,
      scoringConfigJson: const FootballScoringConfig(
        customGameName: 'Poker',
        scoreUnit: 'Hands',
      ).toJson()
        ..['scoreMode'] = 'points_table'
        ..['lowestWins'] = true,
      createdAt: now,
      updatedAt: now,
    );
    expect(cardModule.displayTitleFor(cardComp), 'Poker');
    expect(cardModule.scoreUnitFor(cardComp), 'Hands');
    expect(cardComp.isPointsTableOnly, isTrue);
    expect(cardComp.isLowestScoreWins, isTrue);
    expect(cardModule.definition.supportedFormats, [CompetitionFormat.league]);
  });

  test('migrates v4 SQLite database to v5 adding nullable player avatar_key and preserves avatarKey across backup', () async {
    final tempDir = await Directory.systemTemp.createTemp('points_table_v4_mig_');
    addTearDown(() => tempDir.delete(recursive: true));
    final dbFile = File(p.join(tempDir.path, 'v4.sqlite'));

    final raw = sql.sqlite3.open(dbFile.path);
    raw.execute('''
      PRAGMA user_version = 4;
      CREATE TABLE games (
        id TEXT PRIMARY KEY NOT NULL,
        name TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        status TEXT NOT NULL CHECK (status IN ('active', 'coming_soon', 'disabled')),
        sort_order INTEGER NOT NULL DEFAULT 0
      );
      CREATE TABLE players (
        id TEXT PRIMARY KEY NOT NULL,
        display_name TEXT NOT NULL,
        short_code TEXT NOT NULL,
        badge_color_key TEXT NOT NULL,
        is_archived INTEGER NOT NULL DEFAULT 0 CHECK (is_archived IN (0, 1)),
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE competitions (
        id TEXT PRIMARY KEY NOT NULL,
        game_id TEXT NOT NULL REFERENCES games(id) ON DELETE RESTRICT,
        name TEXT NOT NULL,
        format TEXT NOT NULL CHECK (format IN ('league', 'groups_knockout', 'knockout')),
        status TEXT NOT NULL CHECK (status IN ('draft', 'active', 'completed', 'archived')),
        qualification_cutoff INTEGER,
        scoring_config_json TEXT NOT NULL,
        completed_at INTEGER,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE competition_participants (
        id TEXT PRIMARY KEY NOT NULL,
        competition_id TEXT NOT NULL REFERENCES competitions(id) ON DELETE CASCADE,
        player_id TEXT NOT NULL REFERENCES players(id) ON DELETE RESTRICT,
        display_alias TEXT,
        group_label TEXT,
        seed INTEGER,
        status TEXT NOT NULL CHECK (status IN ('active', 'withdrawn')),
        joined_at INTEGER NOT NULL,
        UNIQUE(competition_id, player_id)
      );
      CREATE TABLE competition_squad_members (
        id TEXT PRIMARY KEY NOT NULL,
        competition_id TEXT NOT NULL REFERENCES competitions(id) ON DELETE CASCADE,
        competition_participant_id TEXT NOT NULL REFERENCES competition_participants(id) ON DELETE CASCADE,
        player_id TEXT NOT NULL REFERENCES players(id) ON DELETE RESTRICT,
        role_label TEXT,
        joined_at INTEGER NOT NULL,
        UNIQUE(competition_id, player_id)
      );
      CREATE TABLE matches (
        id TEXT PRIMARY KEY NOT NULL,
        competition_id TEXT NOT NULL REFERENCES competitions(id) ON DELETE CASCADE,
        stage TEXT NOT NULL CHECK (stage IN ('league', 'group', 'play_in', 'round_of_16', 'quarter_final', 'semi_final', 'final')),
        round_number INTEGER NOT NULL DEFAULT 1,
        match_label TEXT,
        venue_label TEXT,
        bracket_slot INTEGER,
        feeder_match1_id TEXT,
        feeder_match2_id TEXT,
        status TEXT NOT NULL CHECK (status IN ('scheduled', 'in_progress', 'completed', 'cancelled', 'voided')),
        scheduled_at INTEGER,
        played_at INTEGER,
        notes TEXT,
        version INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE match_participants (
        id TEXT PRIMARY KEY NOT NULL,
        match_id TEXT NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
        competition_participant_id TEXT NOT NULL REFERENCES competition_participants(id) ON DELETE RESTRICT,
        slot INTEGER NOT NULL CHECK (slot >= 1),
        outcome TEXT CHECK (outcome IS NULL OR outcome IN ('win', 'draw', 'loss')),
        points_awarded REAL,
        UNIQUE(match_id, competition_participant_id),
        UNIQUE(match_id, slot)
      );
      CREATE TABLE match_goal_events (
        id TEXT PRIMARY KEY NOT NULL,
        match_id TEXT NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
        competition_id TEXT NOT NULL REFERENCES competitions(id) ON DELETE CASCADE,
        competition_participant_id TEXT NOT NULL REFERENCES competition_participants(id) ON DELETE CASCADE,
        scorer_player_id TEXT NOT NULL REFERENCES players(id) ON DELETE RESTRICT,
        goals INTEGER NOT NULL DEFAULT 0 CHECK (goals >= 0),
        assists INTEGER NOT NULL DEFAULT 0 CHECK (assists >= 0),
        updated_at INTEGER NOT NULL,
        UNIQUE(match_id, scorer_player_id)
      );
      CREATE TABLE football_match_details (
        match_id TEXT PRIMARY KEY NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
        side1_goals INTEGER NOT NULL DEFAULT 0 CHECK (side1_goals >= 0),
        side2_goals INTEGER NOT NULL DEFAULT 0 CHECK (side2_goals >= 0),
        period_label TEXT,
        minute_mark INTEGER CHECK (minute_mark IS NULL OR minute_mark >= 0),
        penalties_side1 INTEGER CHECK (penalties_side1 IS NULL OR penalties_side1 >= 0),
        penalties_side2 INTEGER CHECK (penalties_side2 IS NULL OR penalties_side2 >= 0),
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE point_adjustments (
        id TEXT PRIMARY KEY NOT NULL,
        competition_id TEXT NOT NULL REFERENCES competitions(id) ON DELETE CASCADE,
        competition_participant_id TEXT NOT NULL REFERENCES competition_participants(id) ON DELETE RESTRICT,
        points_delta REAL NOT NULL,
        reason TEXT NOT NULL,
        created_at INTEGER NOT NULL
      );
      CREATE TABLE standings_snapshots (
        competition_id TEXT NOT NULL REFERENCES competitions(id) ON DELETE CASCADE,
        competition_participant_id TEXT NOT NULL REFERENCES competition_participants(id) ON DELETE CASCADE,
        rank INTEGER NOT NULL,
        played INTEGER NOT NULL DEFAULT 0,
        wins INTEGER NOT NULL DEFAULT 0,
        draws INTEGER NOT NULL DEFAULT 0,
        losses INTEGER NOT NULL DEFAULT 0,
        points REAL NOT NULL DEFAULT 0,
        recent_form_json TEXT NOT NULL DEFAULT '[]',
        game_stats_json TEXT NOT NULL DEFAULT '{}',
        rebuilt_at INTEGER NOT NULL,
        PRIMARY KEY (competition_id, competition_participant_id)
      );
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY NOT NULL,
        value TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      );
      INSERT INTO players (id, display_name, short_code, badge_color_key, is_archived, created_at, updated_at)
      VALUES ('p-old', 'Legacy Player', 'LP', 'primary', 0, 1000, 1000);
    ''');
    raw.close();

    final migratedDb = AppDatabase(NativeDatabase(dbFile));
    addTearDown(() async => migratedDb.close());
    final migPlayerRepo = DriftPlayerRepository(migratedDb);
    final migMatchRepo = DriftMatchRepository(migratedDb, detailsRegistry);
    final migBackupRepo = DriftBackupRepository(migratedDb, gameRegistry, migMatchRepo);

    final loaded = await migPlayerRepo.findById('p-old');
    expect(loaded, isNotNull);
    expect(loaded!.avatarKey, isNull);

    await migPlayerRepo.savePlayer(loaded.copyWith(avatarKey: 'striker'));
    final updated = await migPlayerRepo.findById('p-old');
    expect(updated!.avatarKey, 'striker');

    final jsonPayload = await migBackupRepo.exportToJson();
    await migPlayerRepo.savePlayer(updated.copyWith(clearAvatarKey: true));
    expect((await migPlayerRepo.findById('p-old'))!.avatarKey, isNull);

    await migBackupRepo.restoreFromJson(jsonPayload);
    expect((await migPlayerRepo.findById('p-old'))!.avatarKey, 'striker');
  });
}
