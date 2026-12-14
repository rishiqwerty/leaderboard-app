import 'package:flutter_test/flutter_test.dart';
import 'package:points_table/data/local/app_database.dart';
import 'package:points_table/data/local/game_details_adapter.dart';
import 'package:points_table/data/local/repositories/drift_competition_repository.dart';
import 'package:points_table/data/local/repositories/drift_match_repository.dart';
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
  const generator = ScheduleGenerator();
  final detailsRegistry = LocalGameDetailsRegistry(const [
    FootballLocalDetailsAdapter(),
  ]);
  final now = DateTime.utc(2026, 12, 5, 11);

  test('9-player Play-In mode (Option 2) advances Play-In winner into QF 1', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final compRepo = DriftCompetitionRepository(db, detailsRegistry);
    final matchRepo = DriftMatchRepository(db, detailsRegistry);

    final players = [
      for (var i = 1; i <= 9; i++)
        Player(
          id: 'p-$i',
          displayName: 'Player $i',
          shortCode: 'P$i',
          badgeColorKey: BadgeColorKey.primary,
          isArchived: false,
          createdAt: now,
          updatedAt: now,
        ),
    ];
    final cps = [
      for (var i = 0; i < 9; i++)
        CompetitionParticipant(
          id: 'cp-${i + 1}',
          competitionId: 'c-pi',
          playerId: players[i].id,
          seed: i + 1,
          status: ParticipantStatus.active,
          joinedAt: now,
        ),
    ];

    final scoring = football.defaultScoringConfigJson()
      ..['knockoutConfig'] = const KnockoutBracketConfig(
        nineStrategy: KnockoutNineStrategy.playInForEighth,
        playInParticipant1Id: 'cp-8',
        playInParticipant2Id: 'cp-9',
      ).toJson();

    final comp = Competition(
      id: 'c-pi',
      gameId: FootballModule.gameSlug,
      name: 'Nine Play-In Cup',
      format: CompetitionFormat.knockout,
      status: CompetitionStatus.active,
      scoringConfigJson: scoring,
      createdAt: now,
      updatedAt: now,
    );

    var idSeq = 0;
    final generated = generator.generate(
      competition: comp,
      participants: cps,
      idFactory: () => 'm-${++idSeq}',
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
    final playIn = matches.firstWhere((m) => m.stage == MatchStage.playIn);
    final qf1 = matches.firstWhere((m) => m.matchLabel == 'QF 1');

    expect((await matchRepo.listMatchParticipants(qf1.id)).length, 1);

    // Complete Play-In: cp-9 beats cp-8 (3 - 1) -> cp-9 advances into QF 1 slot 2.
    final piParts = await matchRepo.listMatchParticipants(playIn.id);
    await matchRepo.saveMatchWithDetails(
      match: MatchRecord(
        id: playIn.id,
        competitionId: comp.id,
        stage: playIn.stage,
        roundNumber: playIn.roundNumber,
        matchLabel: playIn.matchLabel,
        bracketSlot: playIn.bracketSlot,
        status: MatchStatus.completed,
        playedAt: now,
        version: playIn.version,
        createdAt: playIn.createdAt,
        updatedAt: now,
      ),
      participants: piParts,
      details: FootballMatchDetails(
        matchId: playIn.id,
        side1Goals: 1,
        side2Goals: 3,
        updatedAt: now,
      ),
      gameModule: football,
    );

    final updatedQf1Parts = await matchRepo.listMatchParticipants(qf1.id);
    expect(updatedQf1Parts.length, 2);
    expect(
      updatedQf1Parts.firstWhere((p) => p.slot == 2).competitionParticipantId,
      'cp-9',
    );
  });

  test('9-player Best-QF-Winner vs Extra mode (Option 3) routes highest scorer to Wildcard and advances cleanly', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final compRepo = DriftCompetitionRepository(db, detailsRegistry);
    final matchRepo = DriftMatchRepository(db, detailsRegistry);

    final players = [
      for (var i = 1; i <= 9; i++)
        Player(
          id: 'p-$i',
          displayName: 'Player $i',
          shortCode: 'P$i',
          badgeColorKey: BadgeColorKey.secondary,
          isArchived: false,
          createdAt: now,
          updatedAt: now,
        ),
    ];
    final cps = [
      for (var i = 0; i < 9; i++)
        CompetitionParticipant(
          id: 'cp-${i + 1}',
          competitionId: 'c-bw',
          playerId: players[i].id,
          seed: i + 1,
          status: ParticipantStatus.active,
          joinedAt: now,
        ),
    ];

    final scoring = football.defaultScoringConfigJson()
      ..['knockoutConfig'] = const KnockoutBracketConfig(
        nineStrategy: KnockoutNineStrategy.bestWinnerVsExtra,
        extraParticipantId: 'cp-9',
      ).toJson();

    final comp = Competition(
      id: 'c-bw',
      gameId: FootballModule.gameSlug,
      name: 'Nine Wildcard Cup',
      format: CompetitionFormat.knockout,
      status: CompetitionStatus.active,
      scoringConfigJson: scoring,
      createdAt: now,
      updatedAt: now,
    );

    var idSeq = 0;
    final generated = generator.generate(
      competition: comp,
      participants: cps,
      idFactory: () => 'bw-${++idSeq}',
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
    final qfs = matches.where((m) => m.stage == MatchStage.quarterFinal).toList()
      ..sort((a, b) => a.bracketSlot!.compareTo(b.bracketSlot!));
    final wildcard = matches.firstWhere((m) => m.stage == MatchStage.playIn);
    final sf1 = matches.firstWhere((m) => m.matchLabel == 'SF 1');
    final sf2 = matches.firstWhere((m) => m.matchLabel == 'SF 2');

    // Complete QF 1 (1-0), QF 2 (2-1), QF 3 (5-1 -> most goals!), QF 4 (1-0).
    final scores = [(1, 0), (2, 1), (5, 1), (1, 0)];
    for (var i = 0; i < 4; i++) {
      final qf = qfs[i];
      final parts = await matchRepo.listMatchParticipants(qf.id);
      await matchRepo.saveMatchWithDetails(
        match: MatchRecord(
          id: qf.id,
          competitionId: comp.id,
          stage: qf.stage,
          roundNumber: qf.roundNumber,
          matchLabel: qf.matchLabel,
          bracketSlot: qf.bracketSlot,
          status: MatchStatus.completed,
          playedAt: now,
          version: qf.version,
          createdAt: qf.createdAt,
          updatedAt: now,
        ),
        participants: parts,
        details: FootballMatchDetails(
          matchId: qf.id,
          side1Goals: scores[i].$1,
          side2Goals: scores[i].$2,
          updatedAt: now,
        ),
        gameModule: football,
      );
    }

    // QF 3 winner (cp-3, 5 goals) should face Extra (cp-9) in Wildcard!
    final wcParts = await matchRepo.listMatchParticipants(wildcard.id);
    expect(wcParts.length, 2);
    expect(wcParts.firstWhere((p) => p.slot == 1).competitionParticipantId, 'cp-3');
    expect(wcParts.firstWhere((p) => p.slot == 2).competitionParticipantId, 'cp-9');

    // SF 1 should already have cp-1 and cp-2; SF 2 slot 1 awaits Wildcard winner, slot 2 has cp-4.
    final sf1Parts = await matchRepo.listMatchParticipants(sf1.id);
    expect(sf1Parts.length, 2);
    final sf2PartsBefore = await matchRepo.listMatchParticipants(sf2.id);
    expect(sf2PartsBefore.length, 1);
    expect(sf2PartsBefore.single.slot, 2);
    expect(sf2PartsBefore.single.competitionParticipantId, 'cp-4');

    // Extra player (cp-9) wins Wildcard 2-0 -> advances into SF 2 slot 1!
    final wcLatest = (await matchRepo.findMatchById(wildcard.id))!;
    await matchRepo.saveMatchWithDetails(
      match: MatchRecord(
        id: wcLatest.id,
        competitionId: comp.id,
        stage: wcLatest.stage,
        roundNumber: wcLatest.roundNumber,
        matchLabel: wcLatest.matchLabel,
        bracketSlot: wcLatest.bracketSlot,
        status: MatchStatus.completed,
        playedAt: now,
        version: wcLatest.version,
        createdAt: wcLatest.createdAt,
        updatedAt: now,
      ),
      participants: wcParts,
      details: FootballMatchDetails(
        matchId: wcLatest.id,
        side1Goals: 0,
        side2Goals: 2,
        updatedAt: now,
      ),
      gameModule: football,
    );

    final sf2PartsAfter = await matchRepo.listMatchParticipants(sf2.id);
    expect(sf2PartsAfter.length, 2);
    expect(
      sf2PartsAfter.firstWhere((p) => p.slot == 1).competitionParticipantId,
      'cp-9',
    );

    // Changing QF 3 winner after Wildcard is already completed must be blocked cleanly.
    final qf3Latest = (await matchRepo.findMatchById(qfs[2].id))!;
    final qf3Parts = await matchRepo.listMatchParticipants(qf3Latest.id);
    await expectLater(
      () => matchRepo.saveMatchWithDetails(
        match: MatchRecord(
          id: qf3Latest.id,
          competitionId: comp.id,
          stage: qf3Latest.stage,
          roundNumber: qf3Latest.roundNumber,
          matchLabel: qf3Latest.matchLabel,
          bracketSlot: qf3Latest.bracketSlot,
          status: MatchStatus.completed,
          playedAt: now,
          version: qf3Latest.version,
          createdAt: qf3Latest.createdAt,
          updatedAt: now,
        ),
        participants: qf3Parts,
        details: FootballMatchDetails(
          matchId: qf3Latest.id,
          side1Goals: 0,
          side2Goals: 1,
          updatedAt: now,
        ),
        gameModule: football,
      ),
      throwsA(isA<DomainValidationException>()),
    );
  });

  test('5-player Best-SF-Winner vs Extra mode (Option 3) routes top SF scorer vs Extra into Final', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final compRepo = DriftCompetitionRepository(db, detailsRegistry);
    final matchRepo = DriftMatchRepository(db, detailsRegistry);

    final players = [
      for (var i = 1; i <= 5; i++)
        Player(
          id: 'p5-$i',
          displayName: 'Five $i',
          shortCode: 'F$i',
          badgeColorKey: BadgeColorKey.primary,
          isArchived: false,
          createdAt: now,
          updatedAt: now,
        ),
    ];
    final cps = [
      for (var i = 0; i < 5; i++)
        CompetitionParticipant(
          id: 'cp5-${i + 1}',
          competitionId: 'c5-bw',
          playerId: players[i].id,
          seed: i + 1,
          status: ParticipantStatus.active,
          joinedAt: now,
        ),
    ];

    final scoring = football.defaultScoringConfigJson()
      ..['knockoutConfig'] = const KnockoutBracketConfig(
        nineStrategy: KnockoutNineStrategy.bestWinnerVsExtra,
        extraParticipantId: 'cp5-5',
      ).toJson();

    final comp = Competition(
      id: 'c5-bw',
      gameId: FootballModule.gameSlug,
      name: 'Five Wildcard Cup',
      format: CompetitionFormat.knockout,
      status: CompetitionStatus.active,
      scoringConfigJson: scoring,
      createdAt: now,
      updatedAt: now,
    );

    var idSeq = 0;
    final generated = generator.generate(
      competition: comp,
      participants: cps,
      idFactory: () => 'm5-${++idSeq}',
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
    final sfs = matches.where((m) => m.stage == MatchStage.semiFinal).toList()
      ..sort((a, b) => a.bracketSlot!.compareTo(b.bracketSlot!));
    final wildcard = matches.firstWhere((m) => m.stage == MatchStage.playIn);
    final finalMatch = matches.firstWhere((m) => m.stage == MatchStage.finalRound);

    // SF 1: cp5-1 beats cp5-4 (4-1 -> highest scorer); SF 2: cp5-2 beats cp5-3 (1-0).
    final sfScores = [(4, 1), (1, 0)];
    for (var i = 0; i < 2; i++) {
      final sf = sfs[i];
      final parts = await matchRepo.listMatchParticipants(sf.id);
      await matchRepo.saveMatchWithDetails(
        match: MatchRecord(
          id: sf.id,
          competitionId: comp.id,
          stage: sf.stage,
          roundNumber: sf.roundNumber,
          matchLabel: sf.matchLabel,
          bracketSlot: sf.bracketSlot,
          status: MatchStatus.completed,
          playedAt: now,
          version: sf.version,
          createdAt: sf.createdAt,
          updatedAt: now,
        ),
        participants: parts,
        details: FootballMatchDetails(
          matchId: sf.id,
          side1Goals: sfScores[i].$1,
          side2Goals: sfScores[i].$2,
          updatedAt: now,
        ),
        gameModule: football,
      );
    }

    final wcParts = await matchRepo.listMatchParticipants(wildcard.id);
    expect(wcParts.length, 2);
    expect(wcParts.firstWhere((p) => p.slot == 1).competitionParticipantId, 'cp5-1');
    expect(wcParts.firstWhere((p) => p.slot == 2).competitionParticipantId, 'cp5-5');

    // SF 2 winner (cp5-2) goes straight to Final slot 2 while Wildcard winner takes Final slot 1.
    final finalParts = await matchRepo.listMatchParticipants(finalMatch.id);
    expect(finalParts.length, 1);
    expect(finalParts.single.slot, 2);
    expect(finalParts.single.competitionParticipantId, 'cp5-2');
  });

  test('7-fighter Tekken Best-Winner mode runs Extra Qualifier then Wildcard into Final', () async {
    const tekken = TekkenModule();
    final tekkenRegistry = LocalGameDetailsRegistry(const [
      FootballLocalDetailsAdapter(gameId: TekkenModule.gameSlug),
    ]);
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final compRepo = DriftCompetitionRepository(db, tekkenRegistry);
    final matchRepo = DriftMatchRepository(db, tekkenRegistry);
    const generator = ScheduleGenerator();
    final now = DateTime.utc(2026, 12, 15, 10);

    final players = [
      for (var i = 1; i <= 7; i++)
        Player(
          id: 'tf-$i',
          displayName: 'Fighter $i',
          shortCode: 'F$i',
          badgeColorKey: BadgeColorKey.primary,
          isArchived: false,
          createdAt: now,
          updatedAt: now,
        ),
    ];
    final cps = [
      for (var i = 0; i < 7; i++)
        CompetitionParticipant(
          id: 'tcp-${i + 1}',
          competitionId: 'c7-tk',
          playerId: players[i].id,
          seed: i + 1,
          status: ParticipantStatus.active,
          joinedAt: now,
        ),
    ];

    final scoring = tekken.defaultScoringConfigJson()
      ..['knockoutConfig'] = const KnockoutBracketConfig(
        nineStrategy: KnockoutNineStrategy.bestWinnerVsExtra,
        extraParticipantId: 'tcp-7',
      ).toJson();

    final comp = Competition(
      id: 'c7-tk',
      gameId: TekkenModule.gameSlug,
      name: 'Tekken 7 Cup',
      format: CompetitionFormat.knockout,
      status: CompetitionStatus.active,
      scoringConfigJson: scoring,
      createdAt: now,
      updatedAt: now,
    );

    var idSeq = 0;
    final generated = generator.generate(
      competition: comp,
      participants: cps,
      idFactory: () => 'mt-${++idSeq}',
      now: now,
    );

    await compRepo.createCompetitionWithParticipants(
      competition: comp,
      newPlayersToCreate: players,
      participants: cps,
      generatedMatches: generated,
      gameModule: tekken,
    );

    final matches = await matchRepo.listCompetitionMatches(comp.id);
    final extraPlayIn =
        matches.firstWhere((m) => m.matchLabel == 'Extra Play-In 1');
    final extraQualifier =
        matches.firstWhere((m) => m.matchLabel == 'Extra Qualifier');
    final wildcard =
        matches.firstWhere((m) => m.matchLabel?.startsWith('Wildcard') == true);
    final sfs = matches.where((m) => m.stage == MatchStage.semiFinal).toList()
      ..sort((a, b) => a.bracketSlot!.compareTo(b.bracketSlot!));

    // Complete Extra Play-In 1 (slot 2 cp-6 wins 3-1) -> enters Extra Qualifier vs tcp-7.
    await matchRepo.saveMatchWithDetails(
      match: MatchRecord(
        id: extraPlayIn.id,
        competitionId: comp.id,
        stage: extraPlayIn.stage,
        roundNumber: extraPlayIn.roundNumber,
        matchLabel: extraPlayIn.matchLabel,
        bracketSlot: extraPlayIn.bracketSlot,
        status: MatchStatus.completed,
        playedAt: now,
        version: extraPlayIn.version,
        createdAt: extraPlayIn.createdAt,
        updatedAt: now,
      ),
      participants: await matchRepo.listMatchParticipants(extraPlayIn.id),
      details: FootballMatchDetails(
        matchId: extraPlayIn.id,
        side1Goals: 1,
        side2Goals: 3,
        updatedAt: now,
      ),
      gameModule: tekken,
    );

    final eqParts = await matchRepo.listMatchParticipants(extraQualifier.id);
    expect(eqParts.length, 2);
    final latestEq = (await matchRepo.findMatchById(extraQualifier.id))!;

    // Complete Extra Qualifier: tcp-7 beats winner of Extra Play-In 1 (3-0).
    await matchRepo.saveMatchWithDetails(
      match: MatchRecord(
        id: latestEq.id,
        competitionId: comp.id,
        stage: latestEq.stage,
        roundNumber: latestEq.roundNumber,
        matchLabel: latestEq.matchLabel,
        bracketSlot: latestEq.bracketSlot,
        feederMatch2Id: latestEq.feederMatch2Id,
        status: MatchStatus.completed,
        playedAt: now,
        version: latestEq.version,
        createdAt: latestEq.createdAt,
        updatedAt: now,
      ),
      participants: eqParts,
      details: FootballMatchDetails(
        matchId: latestEq.id,
        side1Goals: 3,
        side2Goals: 0,
        updatedAt: now,
      ),
      gameModule: tekken,
    );

    // Complete SF 1 (tcp-1 wins 3-2) and SF 2 (tcp-2 wins 5-1 -> best scorer).
    for (final (sf, s1, s2) in [(sfs[0], 3, 2), (sfs[1], 5, 1)]) {
      await matchRepo.saveMatchWithDetails(
        match: MatchRecord(
          id: sf.id,
          competitionId: comp.id,
          stage: sf.stage,
          roundNumber: sf.roundNumber,
          matchLabel: sf.matchLabel,
          bracketSlot: sf.bracketSlot,
          status: MatchStatus.completed,
          playedAt: now,
          version: sf.version,
          createdAt: sf.createdAt,
          updatedAt: now,
        ),
        participants: await matchRepo.listMatchParticipants(sf.id),
        details: FootballMatchDetails(
          matchId: sf.id,
          side1Goals: s1,
          side2Goals: s2,
          updatedAt: now,
        ),
        gameModule: tekken,
      );
    }

    final wcParts = await matchRepo.listMatchParticipants(wildcard.id);
    expect(wcParts.length, 2);
    expect(wcParts.firstWhere((p) => p.slot == 1).competitionParticipantId, 'tcp-2');
    expect(wcParts.firstWhere((p) => p.slot == 2).competitionParticipantId, 'tcp-7');
  });

  test('7-player Standard Round-1 Byes mode preserves Bye seed through SFs and completes Final', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final compRepo = DriftCompetitionRepository(db, detailsRegistry);
    final matchRepo = DriftMatchRepository(db, detailsRegistry);

    final players = [
      for (var i = 1; i <= 7; i++)
        Player(
          id: 'bp-$i',
          displayName: 'ByeSeed $i',
          shortCode: 'B$i',
          badgeColorKey: BadgeColorKey.primary,
          isArchived: false,
          createdAt: now,
          updatedAt: now,
        ),
    ];
    final cps = [
      for (var i = 0; i < 7; i++)
        CompetitionParticipant(
          id: 'bcp-${i + 1}',
          competitionId: 'c7-bye',
          playerId: players[i].id,
          seed: i + 1,
          status: ParticipantStatus.active,
          joinedAt: now,
        ),
    ];

    final comp = Competition(
      id: 'c7-bye',
      gameId: FootballModule.gameSlug,
      name: 'Seven Bye Cup',
      format: CompetitionFormat.knockout,
      status: CompetitionStatus.active,
      scoringConfigJson: football.defaultScoringConfigJson()
        ..['knockoutConfig'] = const KnockoutBracketConfig(
          nineStrategy: KnockoutNineStrategy.standardByes,
        ).toJson(),
      createdAt: now,
      updatedAt: now,
    );

    var idSeq = 0;
    final generated = generator.generate(
      competition: comp,
      participants: cps,
      idFactory: () => 'mb-${++idSeq}',
      now: now,
    );

    await compRepo.createCompetitionWithParticipants(
      competition: comp,
      newPlayersToCreate: players,
      participants: cps,
      generatedMatches: generated,
      gameModule: football,
    );

    final initialMatches = await matchRepo.listCompetitionMatches(comp.id);
    final playableQfs = initialMatches
        .where(
          (m) =>
              m.stage == MatchStage.quarterFinal &&
              m.status != MatchStatus.cancelled,
        )
        .toList()
      ..sort((a, b) => a.bracketSlot!.compareTo(b.bracketSlot!));
    expect(playableQfs.length, 3); // QF 1 is Bye for Seed #1 (bcp-1)

    // Complete QF 2, QF 3, QF 4 (slot 1 always wins 2-0).
    for (final qf in playableQfs) {
      final parts = await matchRepo.listMatchParticipants(qf.id);
      await matchRepo.saveMatchWithDetails(
        match: MatchRecord(
          id: qf.id,
          competitionId: comp.id,
          stage: qf.stage,
          roundNumber: qf.roundNumber,
          matchLabel: qf.matchLabel,
          bracketSlot: qf.bracketSlot,
          status: MatchStatus.completed,
          playedAt: now,
          version: qf.version,
          createdAt: qf.createdAt,
          updatedAt: now,
        ),
        participants: parts,
        details: FootballMatchDetails(
          matchId: qf.id,
          side1Goals: 2,
          side2Goals: 0,
          updatedAt: now,
        ),
        gameModule: football,
      );
    }

    // Both SF 1 (including Bye winner bcp-1!) and SF 2 must now have 2 participants.
    final afterQfs = await matchRepo.listCompetitionMatches(comp.id);
    final sf1 = afterQfs.firstWhere((m) => m.matchLabel == 'SF 1');
    final sf2 = afterQfs.firstWhere((m) => m.matchLabel == 'SF 2');
    final sf1Parts = await matchRepo.listMatchParticipants(sf1.id);
    final sf2Parts = await matchRepo.listMatchParticipants(sf2.id);

    expect(sf1Parts.length, 2);
    expect(
      sf1Parts.firstWhere((p) => p.slot == 1).competitionParticipantId,
      'bcp-1',
    );
    expect(sf2Parts.length, 2);

    // Complete SF 1 and SF 2 -> Final must receive both winners.
    for (final sf in [sf1, sf2]) {
      final latestSf = (await matchRepo.findMatchById(sf.id))!;
      final parts = await matchRepo.listMatchParticipants(sf.id);
      await matchRepo.saveMatchWithDetails(
        match: MatchRecord(
          id: latestSf.id,
          competitionId: comp.id,
          stage: latestSf.stage,
          roundNumber: latestSf.roundNumber,
          matchLabel: latestSf.matchLabel,
          bracketSlot: latestSf.bracketSlot,
          feederMatch1Id: latestSf.feederMatch1Id,
          feederMatch2Id: latestSf.feederMatch2Id,
          status: MatchStatus.completed,
          playedAt: now,
          version: latestSf.version,
          createdAt: latestSf.createdAt,
          updatedAt: now,
        ),
        participants: parts,
        details: FootballMatchDetails(
          matchId: latestSf.id,
          side1Goals: 3,
          side2Goals: 1,
          updatedAt: now,
        ),
        gameModule: football,
      );
    }

    final finalMatch =
        afterQfs.firstWhere((m) => m.stage == MatchStage.finalRound);
    final finalParts = await matchRepo.listMatchParticipants(finalMatch.id);
    expect(finalParts.length, 2);
    expect(
      finalParts.firstWhere((p) => p.slot == 1).competitionParticipantId,
      'bcp-1',
    );
  });
}
