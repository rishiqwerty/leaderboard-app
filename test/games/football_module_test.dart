import 'package:flutter_test/flutter_test.dart';
import 'package:points_table/domain/games/game_module.dart';
import 'package:points_table/domain/models/competition.dart';
import 'package:points_table/domain/models/game_definition.dart';
import 'package:points_table/domain/models/match_record.dart';
import 'package:points_table/domain/models/player.dart';
import 'package:points_table/domain/models/standings.dart';
import 'package:points_table/domain/models/validation_result.dart';
import 'package:points_table/games/football/football_models.dart';
import 'package:points_table/games/football/football_module.dart';

void main() {
  const module = FootballModule();
  final now = DateTime.utc(2026, 12, 4, 18);

  ParticipantProfile makeProfile(String id, String name) {
    return ParticipantProfile(
      participant: CompetitionParticipant(
        id: 'cp-$id',
        competitionId: 'comp-1',
        playerId: 'p-$id',
        status: ParticipantStatus.active,
        joinedAt: now,
      ),
      player: Player(
        id: 'p-$id',
        displayName: name,
        shortCode: Player.deriveShortCode(name),
        badgeColorKey: BadgeColorKey.primary,
        isArchived: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Competition makeComp({Map<String, dynamic>? scoringConfig}) {
    return Competition(
      id: 'comp-1',
      gameId: FootballModule.gameSlug,
      name: 'FC 27 Cup',
      format: CompetitionFormat.groupsKnockout,
      status: CompetitionStatus.active,
      scoringConfigJson: scoringConfig ?? module.defaultScoringConfigJson(),
      createdAt: now,
      updatedAt: now,
    );
  }

  MatchWithDetails<FootballMatchDetails> makeCompletedMatch({
    required String id,
    required String cp1,
    required String cp2,
    required int g1,
    required int g2,
    MatchStage stage = MatchStage.league,
    int? pen1,
    int? pen2,
    DateTime? playedAt,
  }) {
    return MatchWithDetails(
      match: MatchRecord(
        id: id,
        competitionId: 'comp-1',
        stage: stage,
        roundNumber: 1,
        status: MatchStatus.completed,
        playedAt: playedAt ?? now,
        version: 1,
        createdAt: now,
        updatedAt: now,
      ),
      participants: [
        MatchParticipant(
          id: 'mp-$id-1',
          matchId: id,
          competitionParticipantId: cp1,
          slot: 1,
        ),
        MatchParticipant(
          id: 'mp-$id-2',
          matchId: id,
          competitionParticipantId: cp2,
          slot: 2,
        ),
      ],
      details: FootballMatchDetails(
        matchId: id,
        side1Goals: g1,
        side2Goals: g2,
        penaltiesSide1: pen1,
        penaltiesSide2: pen2,
        updatedAt: now,
      ),
    );
  }

  group('FootballModule validation & resolution', () {
    test('rejects invalid participant counts, self-matches, and negative goals', () {
      final comp = makeComp();
      final match = MatchRecord(
        id: 'm1',
        competitionId: comp.id,
        stage: MatchStage.league,
        roundNumber: 1,
        status: MatchStatus.completed,
        version: 1,
        createdAt: now,
        updatedAt: now,
      );
      final details = FootballMatchDetails(
        matchId: 'm1',
        side1Goals: 1,
        side2Goals: 0,
        updatedAt: now,
      );

      expect(
        () => module.validateMatch(
          competition: comp,
          match: match,
          participants: const [
            MatchParticipant(
              id: 'mp1',
              matchId: 'm1',
              competitionParticipantId: 'cp-1',
              slot: 1,
            ),
          ],
          details: details,
        ),
        throwsA(isA<DomainValidationException>()),
      );

      expect(
        () => module.validateMatch(
          competition: comp,
          match: match,
          participants: const [
            MatchParticipant(
              id: 'mp1',
              matchId: 'm1',
              competitionParticipantId: 'cp-1',
              slot: 1,
            ),
            MatchParticipant(
              id: 'mp2',
              matchId: 'm1',
              competitionParticipantId: 'cp-1',
              slot: 2,
            ),
          ],
          details: details,
        ),
        throwsA(isA<DomainValidationException>()),
      );

      expect(
        () => module.validateMatch(
          competition: comp,
          match: match,
          participants: const [
            MatchParticipant(
              id: 'mp1',
              matchId: 'm1',
              competitionParticipantId: 'cp-1',
              slot: 1,
            ),
            MatchParticipant(
              id: 'mp2',
              matchId: 'm1',
              competitionParticipantId: 'cp-2',
              slot: 2,
            ),
          ],
          details: details.copyWith(side1Goals: -1),
        ),
        throwsA(isA<DomainValidationException>()),
      );
    });

    test('knockout match tied on goals requires decisive penalties', () {
      final comp = makeComp();
      final drawnKo = makeCompletedMatch(
        id: 'ko1',
        cp1: 'cp-1',
        cp2: 'cp-2',
        g1: 1,
        g2: 1,
        stage: MatchStage.quarterFinal,
      );

      expect(
        () => module.resolveMatch(
          competition: comp,
          match: drawnKo.match,
          participants: drawnKo.participants,
          details: drawnKo.details,
        ),
        throwsA(isA<DomainValidationException>()),
      );

      final resolved = module.resolveMatch(
        competition: comp,
        match: drawnKo.match,
        participants: drawnKo.participants,
        details: drawnKo.details.copyWith(penaltiesSide1: 4, penaltiesSide2: 5),
      );
      expect(resolved.winnerParticipantId, 'cp-2');
    });
  });

  group('FootballModule standings & tie-breaks', () {
    test('calculates W/D/L, GF/GA/GD, Win%, form, and deterministic tie-breaks', () {
      final comp = makeComp();
      final profiles = [
        makeProfile('1', 'Dorm United'),
        makeProfile('2', 'Cedar FC'),
        makeProfile('3', 'Harbor Rovers'),
      ];

      final matches = [
        makeCompletedMatch(
          id: 'm1',
          cp1: 'cp-1',
          cp2: 'cp-2',
          g1: 3,
          g2: 1,
          playedAt: now,
        ),
        makeCompletedMatch(
          id: 'm2',
          cp1: 'cp-2',
          cp2: 'cp-3',
          g1: 2,
          g2: 2,
          playedAt: now.add(const Duration(hours: 1)),
        ),
        makeCompletedMatch(
          id: 'm3',
          cp1: 'cp-3',
          cp2: 'cp-1',
          g1: 2,
          g2: 0,
          playedAt: now.add(const Duration(hours: 2)),
        ),
        // Knockout match must not alter league/group points table standings.
        makeCompletedMatch(
          id: 'ko1',
          cp1: 'cp-2',
          cp2: 'cp-1',
          g1: 5,
          g2: 0,
          stage: MatchStage.finalRound,
          playedAt: now.add(const Duration(hours: 3)),
        ),
      ];

      final rows = module.computeStandings(
        competition: comp,
        participants: profiles,
        completedMatches: matches,
        adjustments: const [],
        now: now,
      );

      // Harbor Rovers: 4 pts (W1, D1, L0, GF 4, GA 2, GD +2)
      // Dorm United: 3 pts (W1, D0, L1, GF 3, GA 3, GD 0)
      // Cedar FC: 1 pt (W0, D1, L1, GF 3, GA 5, GD -2)
      expect(rows.map((r) => r.competitionParticipantId).toList(), [
        'cp-3',
        'cp-1',
        'cp-2',
      ]);
      expect(rows[0].points, 4);
      expect(rows[0].gameStats['gd'], 2);
      expect(rows[0].recentForm, [MatchOutcome.draw, MatchOutcome.win]);
      expect(rows[1].points, 3);
      expect(rows[1].gameStats['winPct'], 50.0);
      expect(rows[2].points, 1);
    });

    test('supports configurable scoring rules and manual point adjustments', () {
      final comp = makeComp(
        scoringConfig: const FootballScoringConfig(
          winPoints: 2,
          drawPoints: 1,
          lossPoints: 0,
          tieBreakers: [
            FootballTieBreaker.points,
            FootballTieBreaker.goalsScored,
          ],
        ).toJson(),
      );
      final profiles = [
        makeProfile('1', 'Alpha'),
        makeProfile('2', 'Beta'),
      ];
      final matches = [
        makeCompletedMatch(id: 'm1', cp1: 'cp-1', cp2: 'cp-2', g1: 2, g2: 1),
      ];
      final adjustments = [
        PointAdjustment(
          id: 'adj-1',
          competitionId: comp.id,
          competitionParticipantId: 'cp-2',
          pointsDelta: 3,
          reason: 'Bonus fair play points',
          createdAt: now,
        ),
      ];

      final rows = module.computeStandings(
        competition: comp,
        participants: profiles,
        completedMatches: matches,
        adjustments: adjustments,
        now: now,
      );

      expect(rows.first.competitionParticipantId, 'cp-2');
      expect(rows.first.points, 3);
      expect(rows.last.points, 2);
    });
  });
}
