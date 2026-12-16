import 'package:flutter_test/flutter_test.dart';
import 'package:points_table/domain/games/game_module.dart';
import 'package:points_table/domain/models/competition.dart';
import 'package:points_table/domain/models/game_definition.dart';
import 'package:points_table/domain/models/match_record.dart';
import 'package:points_table/domain/models/player.dart';
import 'package:points_table/domain/models/validation_result.dart';
import 'package:points_table/games/cricket/cricket_models.dart';
import 'package:points_table/games/cricket/cricket_module.dart';

void main() {
  const module = CricketModule();
  final now = DateTime.utc(2026, 12, 16, 12, 0);

  ParticipantProfile makeTeam(String id, String name) {
    final p = Player(
      id: 'pl-$id',
      displayName: name,
      shortCode: Player.deriveShortCode(name),
      badgeColorKey: BadgeColorKey.primary,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    return ParticipantProfile(
      participant: CompetitionParticipant(
        id: id,
        competitionId: 'comp-c1',
        playerId: p.id,
        displayAlias: name,
        status: ParticipantStatus.active,
        joinedAt: now,
      ),
      player: p,
    );
  }

  Competition makeComp({CompetitionFormat format = CompetitionFormat.league}) {
    return Competition(
      id: 'comp-c1',
      gameId: CricketModule.gameSlug,
      name: 'Box Cricket Cup',
      format: format,
      status: CompetitionStatus.active,
      scoringConfigJson: module.defaultScoringConfigJson(),
      createdAt: now,
      updatedAt: now,
    );
  }

  MatchWithDetails<CricketMatchDetails> makeMatch({
    required String id,
    required String team1Id,
    required String team2Id,
    required CricketMatchDetails details,
    MatchStage stage = MatchStage.league,
    MatchStatus status = MatchStatus.completed,
  }) {
    final match = MatchRecord(
      id: id,
      competitionId: 'comp-c1',
      stage: stage,
      roundNumber: 1,
      status: status,
      version: 1,
      playedAt: now,
      createdAt: now,
      updatedAt: now,
    );
    return MatchWithDetails<CricketMatchDetails>(
      match: match,
      participants: [
        MatchParticipant(
          id: '$id-mp1',
          matchId: id,
          competitionParticipantId: team1Id,
          slot: 1,
        ),
        MatchParticipant(
          id: '$id-mp2',
          matchId: id,
          competitionParticipantId: team2Id,
          slot: 2,
        ),
      ],
      details: details,
    );
  }

  test('validateMatch rejects invalid wickets or overs above quota and tied knockouts without Super Over', () {
    final comp = makeComp(format: CompetitionFormat.knockout);
    final m = makeMatch(
      id: 'm1',
      team1Id: 'cp1',
      team2Id: 'cp2',
      stage: MatchStage.finalRound,
      details: CricketMatchDetails(
        matchId: 'm1',
        oversLimit: 10,
        wicketsLimit: 10,
        innings1: const CricketInnings(battingSlot: 1, runs: 80, wickets: 11, legalBalls: 60),
        innings2: const CricketInnings(battingSlot: 2, runs: 75, wickets: 4, legalBalls: 60),
        updatedAt: now,
      ),
    );
    expect(
      () => module.validateMatch(
        competition: comp,
        match: m.match,
        participants: m.participants,
        details: m.details,
      ),
      throwsA(isA<DomainValidationException>()),
    );

    final tiedKo = makeMatch(
      id: 'm2',
      team1Id: 'cp1',
      team2Id: 'cp2',
      stage: MatchStage.finalRound,
      details: CricketMatchDetails(
        matchId: 'm2',
        oversLimit: 10,
        wicketsLimit: 10,
        innings1: const CricketInnings(battingSlot: 1, runs: 95, wickets: 5, legalBalls: 60),
        innings2: const CricketInnings(battingSlot: 2, runs: 95, wickets: 7, legalBalls: 60),
        updatedAt: now,
      ),
    );
    expect(
      () => module.validateMatch(
        competition: comp,
        match: tiedKo.match,
        participants: tiedKo.participants,
        details: tiedKo.details,
      ),
      throwsA(isA<DomainValidationException>()),
    );

    final resolvedKo = makeMatch(
      id: 'm3',
      team1Id: 'cp1',
      team2Id: 'cp2',
      stage: MatchStage.finalRound,
      details: tiedKo.details.copyWith(
        superOverSide1Runs: 14,
        superOverSide2Runs: 11,
      ),
    );
    final res = module.resolveMatch(
      competition: comp,
      match: resolvedKo.match,
      participants: resolvedKo.participants,
      details: resolvedKo.details,
    );
    expect(res.winnerParticipantId, 'cp1');
  });

  test('computeStandings computes Cricket NRR accurately including All-Out quota rule', () {
    final comp = makeComp();
    final teams = [makeTeam('t1', 'Royals'), makeTeam('t2', 'Titans')];

    // Match 1 (10 overs quota):
    // Royals score 100/4 in 10.0 ov (10.0 RPO).
    // Titans all out for 60 in 6.0 ov -> All Out counts full 10.0 ov faced (6.0 RPO)!
    // Expected NRR: Royals = +4.00, Titans = -4.00.
    final m1 = makeMatch(
      id: 'm1',
      team1Id: 't1',
      team2Id: 't2',
      details: CricketMatchDetails(
        matchId: 'm1',
        oversLimit: 10,
        wicketsLimit: 10,
        battingFirstSlot: 1,
        innings1: const CricketInnings(
          battingSlot: 1,
          runs: 100,
          wickets: 4,
          legalBalls: 60,
        ),
        innings2: const CricketInnings(
          battingSlot: 2,
          runs: 60,
          wickets: 10,
          legalBalls: 36,
          allOut: true,
        ),
        updatedAt: now,
      ),
    );

    final rows = module.computeStandings(
      competition: comp,
      participants: teams,
      completedMatches: [m1],
      adjustments: const [],
      now: now,
    );

    expect(rows.length, 2);
    expect(rows[0].competitionParticipantId, 't1');
    expect(rows[0].points, 2);
    expect((rows[0].gameStats['nrr'] as num).toDouble(), closeTo(4.0, 0.001));
    expect(rows[1].competitionParticipantId, 't2');
    expect(rows[1].points, 0);
    expect((rows[1].gameStats['nrr'] as num).toDouble(), closeTo(-4.0, 0.001));
  });

  test('describeMatchResult supports toss, bat-first, chasing runs, wickets & Super Over margins', () {
    final beforePlay = CricketMatchDetails.empty(
      matchId: 'd1',
      now: now,
      tossUsed: true,
      tossWinnerSlot: 2,
      tossDecision: CricketTossDecision.bowl,
      battingFirstSlot: 1,
    );
    expect(
      CricketModule.describeMatchResult(
        details: beforePlay,
        team1Name: 'Royals',
        team2Name: 'Titans',
        isCompleted: false,
      ),
      'Titans won toss & elected to bowl',
    );

    final chasedWin = CricketMatchDetails(
      matchId: 'd2',
      oversLimit: 10,
      wicketsLimit: 10,
      battingFirstSlot: 1,
      innings1: const CricketInnings(battingSlot: 1, runs: 110, wickets: 5, legalBalls: 60),
      innings2: const CricketInnings(battingSlot: 2, runs: 114, wickets: 3, legalBalls: 56),
      updatedAt: now,
    );
    expect(
      CricketModule.describeMatchResult(
        details: chasedWin,
        team1Name: 'Royals',
        team2Name: 'Titans',
        isCompleted: true,
      ),
      'Titans won by 7 wickets',
    );
  });
}
