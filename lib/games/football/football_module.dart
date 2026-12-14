import '../../domain/games/game_module.dart';
import '../../domain/models/competition.dart';
import '../../domain/models/game_definition.dart';
import '../../domain/models/match_record.dart';
import '../../domain/models/standings.dart';
import '../../domain/models/validation_result.dart';
import 'football_models.dart';

/// Shared head-to-head score-based tournament module parameterized per game preset.
class HeadToHeadScoreModule extends GameModule<FootballMatchDetails> {
  const HeadToHeadScoreModule({
    required this.definition,
    this.isTeamGame = false,
    this.defaultScoreUnit = 'Goals',
    this.defaultTiebreakerLabel = 'Penalties',
  });

  @override
  final GameDefinition definition;

  @override
  final bool isTeamGame;

  @override
  final String defaultScoreUnit;

  @override
  final String defaultTiebreakerLabel;

  @override
  Map<String, dynamic> defaultScoringConfigJson() =>
      const FootballScoringConfig().toJson();

  @override
  FootballMatchDetails createDefaultDetails(String matchId, DateTime now) =>
      FootballMatchDetails(
        matchId: matchId,
        side1Goals: 0,
        side2Goals: 0,
        updatedAt: now,
      );

  @override
  FootballScoringConfig parseScoringConfig(Map<String, dynamic> json) =>
      FootballScoringConfig.fromJson(json);

  @override
  void validateMatch({
    required Competition competition,
    required MatchRecord match,
    required List<MatchParticipant> participants,
    required FootballMatchDetails details,
  }) {
    final slug = definition.id;
    if (competition.gameId != slug) {
      throw DomainValidationException(
        'Competition ${competition.id} belongs to ${competition.gameId}, not $slug.',
      );
    }

    if (participants.length != 2) {
      throw const DomainValidationException(
        'Head-to-head matches require exactly 2 participants.',
        code: 'invalid_participant_count',
      );
    }

    final slot1 = participants.where((p) => p.slot == 1).toList();
    final slot2 = participants.where((p) => p.slot == 2).toList();
    if (slot1.length != 1 || slot2.length != 1) {
      throw const DomainValidationException(
        'Matches must assign one competitor to slot 1 and one to slot 2.',
        code: 'invalid_slots',
      );
    }

    if (slot1.first.competitionParticipantId ==
        slot2.first.competitionParticipantId) {
      throw const DomainValidationException(
        'A competitor cannot play against themselves.',
        code: 'duplicate_participant',
      );
    }

    if (details.side1Goals < 0 || details.side2Goals < 0) {
      throw const DomainValidationException(
        'Scores cannot be negative.',
        code: 'negative_score',
      );
    }

    if ((details.penaltiesSide1 != null && details.penaltiesSide1! < 0) ||
        (details.penaltiesSide2 != null && details.penaltiesSide2! < 0)) {
      throw const DomainValidationException(
        'Tiebreaker scores cannot be negative.',
        code: 'negative_penalties',
      );
    }

    if (match.stage.isKnockout && match.status == MatchStatus.completed) {
      if (details.side1Goals == details.side2Goals) {
        final p1 = details.penaltiesSide1;
        final p2 = details.penaltiesSide2;
        if (p1 == null || p2 == null || p1 == p2) {
          throw DomainValidationException(
            'Completed knockout matches tied on score require decisive $defaultTiebreakerLabel scores.',
            code: 'knockout_draw_unresolved',
          );
        }
      }
    }
  }

  @override
  MatchResolution resolveMatch({
    required Competition competition,
    required MatchRecord match,
    required List<MatchParticipant> participants,
    required FootballMatchDetails details,
  }) {
    validateMatch(
      competition: competition,
      match: match,
      participants: participants,
      details: details,
    );

    final config = parseScoringConfig(competition.scoringConfigJson);
    final side1 = participants.firstWhere((p) => p.slot == 1);
    final side2 = participants.firstWhere((p) => p.slot == 2);

    if (details.side1Goals > details.side2Goals) {
      return MatchResolution(
        slotOutcomes: const {1: MatchOutcome.win, 2: MatchOutcome.loss},
        slotPoints: {1: config.winPoints, 2: config.lossPoints},
        winnerParticipantId: side1.competitionParticipantId,
      );
    }

    if (details.side2Goals > details.side1Goals) {
      return MatchResolution(
        slotOutcomes: const {1: MatchOutcome.loss, 2: MatchOutcome.win},
        slotPoints: {1: config.lossPoints, 2: config.winPoints},
        winnerParticipantId: side2.competitionParticipantId,
      );
    }

    // Drawn goals: in knockouts, penalties decide winner; in league/group, draw points apply.
    String? knockoutWinner;
    if (match.stage.isKnockout &&
        details.penaltiesSide1 != null &&
        details.penaltiesSide2 != null) {
      knockoutWinner = details.penaltiesSide1! > details.penaltiesSide2!
          ? side1.competitionParticipantId
          : side2.competitionParticipantId;
    }

    return MatchResolution(
      slotOutcomes: const {1: MatchOutcome.draw, 2: MatchOutcome.draw},
      slotPoints: {1: config.drawPoints, 2: config.drawPoints},
      winnerParticipantId: knockoutWinner,
    );
  }

  @override
  List<StandingRow> computeStandings({
    required Competition competition,
    required List<ParticipantProfile> participants,
    required List<MatchWithDetails<FootballMatchDetails>> completedMatches,
    required List<PointAdjustment> adjustments,
    required DateTime now,
  }) {
    final config = parseScoringConfig(competition.scoringConfigJson);
    final accumulators = <String, _FootballAccumulator>{
      for (final profile in participants)
        profile.participant.id: _FootballAccumulator(profile),
    };

    // Sort completed matches chronologically so recentForm is deterministic.
    final tableMatches = completedMatches
        .where((m) => m.match.status == MatchStatus.completed && !m.match.stage.isKnockout)
        .toList()
      ..sort((a, b) {
        final timeA = a.match.playedAt ?? a.match.updatedAt;
        final timeB = b.match.playedAt ?? b.match.updatedAt;
        final cmp = timeA.compareTo(timeB);
        return cmp != 0 ? cmp : a.match.id.compareTo(b.match.id);
      });

    for (final bundle in tableMatches) {
      final resolution = resolveMatch(
        competition: competition,
        match: bundle.match,
        participants: bundle.participants,
        details: bundle.details,
      );

      final side1 = bundle.participants.firstWhere((p) => p.slot == 1);
      final side2 = bundle.participants.firstWhere((p) => p.slot == 2);

      final acc1 = accumulators[side1.competitionParticipantId];
      final acc2 = accumulators[side2.competitionParticipantId];

      if (acc1 != null) {
        acc1.recordMatch(
          goalsFor: bundle.details.side1Goals,
          goalsAgainst: bundle.details.side2Goals,
          outcome: resolution.slotOutcomes[1]!,
          points: resolution.slotPoints[1]!,
        );
      }

      if (acc2 != null) {
        acc2.recordMatch(
          goalsFor: bundle.details.side2Goals,
          goalsAgainst: bundle.details.side1Goals,
          outcome: resolution.slotOutcomes[2]!,
          points: resolution.slotPoints[2]!,
        );
      }
    }

    for (final adj in adjustments) {
      final acc = accumulators[adj.competitionParticipantId];
      if (acc != null) {
        acc.points += adj.pointsDelta;
      }
    }

    final sorted = accumulators.values.toList()
      ..sort((a, b) => _compareAccumulators(a, b, config.tieBreakers));

    return [
      for (var i = 0; i < sorted.length; i++)
        StandingRow(
          competitionId: competition.id,
          competitionParticipantId: sorted[i].profile.participant.id,
          rank: i + 1,
          played: sorted[i].played,
          wins: sorted[i].wins,
          draws: sorted[i].draws,
          losses: sorted[i].losses,
          points: sorted[i].points,
          recentForm: List.unmodifiable(sorted[i].recentForm),
          gameStats: {
            'gf': sorted[i].goalsFor,
            'ga': sorted[i].goalsAgainst,
            'gd': sorted[i].goalDifference,
            'winPct': sorted[i].winPercentage,
          },
          rebuiltAt: now,
        ),
    ];
  }

  int _compareAccumulators(
    _FootballAccumulator a,
    _FootballAccumulator b,
    List<FootballTieBreaker> tieBreakers,
  ) {
    final nameA = a.profile.primaryDisplayName(isTeamGame: isTeamGame).toLowerCase();
    final nameB = b.profile.primaryDisplayName(isTeamGame: isTeamGame).toLowerCase();
    for (final criterion in tieBreakers) {
      final cmp = switch (criterion) {
        FootballTieBreaker.points => b.points.compareTo(a.points),
        FootballTieBreaker.goalDifference =>
          b.goalDifference.compareTo(a.goalDifference),
        FootballTieBreaker.goalsScored => b.goalsFor.compareTo(a.goalsFor),
        FootballTieBreaker.wins => b.wins.compareTo(a.wins),
        FootballTieBreaker.name => nameA.compareTo(nameB),
      };
      if (cmp != 0) return cmp;
    }

    final nameCmp = nameA.compareTo(nameB);
    if (nameCmp != 0) return nameCmp;
    return a.profile.participant.id.compareTo(b.profile.participant.id);
  }

  @override
  String formatScoreSummary(FootballMatchDetails details) =>
      '${details.side1Goals} - ${details.side2Goals}';

  @override
  (int score, int margin) winnerScoreAndMargin(dynamic details, int winnerSlot) {
    if (details is! FootballMatchDetails) return (0, 0);
    if (winnerSlot == 1) {
      return (details.side1Goals, details.side1Goals - details.side2Goals);
    }
    return (details.side2Goals, details.side2Goals - details.side1Goals);
  }
}

/// Real / pitch multi-player team Football (squads + optional goal/assist log).
class FootballTeamModule extends HeadToHeadScoreModule {
  const FootballTeamModule()
      : super(
          definition: const GameDefinition(
            id: gameSlug,
            name: 'Football',
            subtitle: 'Team Squads · Goals & Assists',
            iconKey: 'sports_soccer',
            status: GameAvailability.active,
            sortOrder: 1,
          ),
          isTeamGame: true,
          defaultScoreUnit: 'Goals',
          defaultTiebreakerLabel: 'Penalties',
        );

  static const String gameSlug = 'football_team';
}

/// Digital solo-control Football. Preserves legacy `'football_fc27'` slug.
class FootballModule extends HeadToHeadScoreModule {
  const FootballModule()
      : super(
          definition: const GameDefinition(
            id: gameSlug,
            name: 'Football (Digital)',
            subtitle: 'Console & Solo Control · 1v1',
            iconKey: 'sports_esports',
            status: GameAvailability.active,
            sortOrder: 2,
          ),
          isTeamGame: false,
          defaultScoreUnit: 'Goals',
          defaultTiebreakerLabel: 'Penalties',
        );

  static const String gameSlug = 'football_fc27';
}

/// Fighting 1v1 preset.
class TekkenModule extends HeadToHeadScoreModule {
  const TekkenModule()
      : super(
          definition: const GameDefinition(
            id: gameSlug,
            name: 'Fighting 1v1',
            subtitle: 'Arcade & Rounds · 1v1 Brackets',
            iconKey: 'sports_mma',
            status: GameAvailability.active,
            sortOrder: 3,
          ),
          isTeamGame: false,
          defaultScoreUnit: 'Rounds',
          defaultTiebreakerLabel: 'Decider',
        );

  static const String gameSlug = 'tekken';
}

/// Wrestling 1v1 preset.
class WweModule extends HeadToHeadScoreModule {
  const WweModule()
      : super(
          definition: const GameDefinition(
            id: gameSlug,
            name: 'Wrestling 1v1',
            subtitle: 'Pro Wrestling · 1v1 & Brackets',
            iconKey: 'sports_kabaddi',
            status: GameAvailability.active,
            sortOrder: 4,
          ),
          isTeamGame: false,
          defaultScoreUnit: 'Points',
          defaultTiebreakerLabel: 'Overtime',
        );

  static const String gameSlug = 'wwe';
}

/// Card Games Points-Table preset reusing [HeadToHeadScoreModule] contract.
class CardGameModule extends HeadToHeadScoreModule {
  const CardGameModule()
      : super(
          definition: const GameDefinition(
            id: gameSlug,
            name: 'Card Games',
            subtitle: 'Poker, Rummy, UNO & TCG · Points Table',
            iconKey: 'playing_cards',
            status: GameAvailability.active,
            sortOrder: 5,
            supportedFormats: [CompetitionFormat.league],
          ),
          isTeamGame: false,
          defaultScoreUnit: 'Points',
          defaultTiebreakerLabel: 'Tiebreaker',
        );

  static const String gameSlug = 'card_games';

  @override
  List<StandingRow> computeStandings({
    required Competition competition,
    required List<ParticipantProfile> participants,
    required List<MatchWithDetails<FootballMatchDetails>> completedMatches,
    required List<PointAdjustment> adjustments,
    required DateTime now,
  }) {
    if (!competition.isPointsTableOnly && completedMatches.isNotEmpty) {
      return super.computeStandings(
        competition: competition,
        participants: participants,
        completedMatches: completedMatches,
        adjustments: adjustments,
        now: now,
      );
    }

    final lowestWins = competition.isLowestScoreWins;
    final accumulators = <String, _FootballAccumulator>{
      for (final profile in participants)
        profile.participant.id: _FootballAccumulator(profile),
    };
    final lastDeltaById = <String, double>{};
    final roundGroups = <String, List<PointAdjustment>>{};

    final orderedAdj = [...adjustments]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (final adj in orderedAdj) {
      final acc = accumulators[adj.competitionParticipantId];
      if (acc == null) continue;
      acc.points += adj.pointsDelta;
      lastDeltaById[adj.competitionParticipantId] = adj.pointsDelta;
      final groupKey = adj.reason.startsWith('Round ')
          ? adj.reason.split(' · ').first
          : adj.id;
      roundGroups.putIfAbsent(groupKey, () => []).add(adj);
    }

    for (final entry in roundGroups.entries) {
      final entries = entry.value;
      if (entries.isEmpty) continue;
      final isRound = entry.key.startsWith('Round ');
      if (!isRound) continue;

      var bestDelta = entries.first.pointsDelta;
      for (final adj in entries.skip(1)) {
        if (lowestWins
            ? adj.pointsDelta < bestDelta
            : adj.pointsDelta > bestDelta) {
          bestDelta = adj.pointsDelta;
        }
      }

      for (final adj in entries) {
        final acc = accumulators[adj.competitionParticipantId];
        if (acc == null) continue;
        acc.played++;
        if (adj.pointsDelta == bestDelta) {
          acc.wins++;
          acc.recentForm.add(MatchOutcome.win);
        } else {
          acc.recentForm.add(MatchOutcome.loss);
        }
      }
    }

    final sorted = accumulators.values.toList()
      ..sort((a, b) {
        final ptsCmp = lowestWins
            ? a.points.compareTo(b.points)
            : b.points.compareTo(a.points);
        if (ptsCmp != 0) return ptsCmp;
        final winsCmp = b.wins.compareTo(a.wins);
        if (winsCmp != 0) return winsCmp;
        final nameA =
            a.profile.primaryDisplayName(isTeamGame: isTeamGame).toLowerCase();
        final nameB =
            b.profile.primaryDisplayName(isTeamGame: isTeamGame).toLowerCase();
        final nameCmp = nameA.compareTo(nameB);
        if (nameCmp != 0) return nameCmp;
        return a.profile.participant.id.compareTo(b.profile.participant.id);
      });

    return [
      for (var i = 0; i < sorted.length; i++)
        StandingRow(
          competitionId: competition.id,
          competitionParticipantId: sorted[i].profile.participant.id,
          rank: i + 1,
          played: sorted[i].played,
          wins: sorted[i].wins,
          draws: 0,
          losses: sorted[i].played - sorted[i].wins,
          points: sorted[i].points,
          recentForm: List.unmodifiable(sorted[i].recentForm),
          gameStats: {
            'rounds': sorted[i].played,
            'bestRounds': sorted[i].wins,
            'lastDelta': lastDeltaById[sorted[i].profile.participant.id] ?? 0,
          },
          rebuiltAt: now,
        ),
    ];
  }
}

/// Custom 1v1 game preset allowing user-specified game title & score unit.
class Custom1v1Module extends HeadToHeadScoreModule {
  const Custom1v1Module()
      : super(
          definition: const GameDefinition(
            id: gameSlug,
            name: 'Custom 1v1 Game',
            subtitle: 'Any Console, Arcade or Tabletop 1v1',
            iconKey: 'videogame_asset',
            status: GameAvailability.active,
            sortOrder: 6,
          ),
          isTeamGame: false,
          defaultScoreUnit: 'Points',
          defaultTiebreakerLabel: 'Tiebreaker',
        );

  static const String gameSlug = 'custom_1v1';
}

class _FootballAccumulator {
  _FootballAccumulator(this.profile);

  final ParticipantProfile profile;
  int played = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;
  int goalsFor = 0;
  int goalsAgainst = 0;
  double points = 0;
  final List<MatchOutcome> recentForm = [];

  int get goalDifference => goalsFor - goalsAgainst;

  double get winPercentage => played == 0 ? 0.0 : (wins / played) * 100.0;

  void recordMatch({
    required int goalsFor,
    required int goalsAgainst,
    required MatchOutcome outcome,
    required double points,
  }) {
    played++;
    this.goalsFor += goalsFor;
    this.goalsAgainst += goalsAgainst;
    this.points += points;
    switch (outcome) {
      case MatchOutcome.win:
        wins++;
      case MatchOutcome.draw:
        draws++;
      case MatchOutcome.loss:
        losses++;
    }
    recentForm.add(outcome);
  }
}
