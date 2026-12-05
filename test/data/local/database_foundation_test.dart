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
import 'package:points_table/domain/models/game_definition.dart';
import 'package:points_table/domain/models/match_record.dart';
import 'package:points_table/domain/models/player.dart';
import 'package:points_table/domain/models/validation_result.dart';
import 'package:points_table/domain/services/schedule_generator.dart';
import 'package:points_table/games/football/football_models.dart';
import 'package:points_table/games/football/football_module.dart';

void main() {
  const football = FootballModule();
  final gameRegistry = GameRegistry(const [football]);
  final detailsRegistry = LocalGameDetailsRegistry(const [
    FootballLocalDetailsAdapter(),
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

  test('seeds game catalogue with Football FC 27 active and upcoming sports', () async {
    final games = await gameRepo.listGames();
    expect(games.map((g) => g.id).toList(), [
      'football_fc27',
      'basketball',
      'badminton',
      'cricket',
    ]);
    expect(games.first.isActive, isTrue);
    expect(games.skip(1).every((g) => !g.isActive), isTrue);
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
  });

  test('enforces SQLite foreign keys, CHECK constraints, and schemaVersion v1', () async {
    expect(db.schemaVersion, 1);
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
}
