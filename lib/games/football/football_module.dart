import '../../domain/games/game_module.dart';
import '../../domain/models/competition.dart';
import '../../domain/models/game_definition.dart';
import '../../domain/models/match_record.dart';
import '../../domain/models/standings.dart';
import '../../domain/models/validation_result.dart';
import 'football_models.dart';

/// Football / EA SPORTS FC 27 game module implementation.
class FootballModule extends GameModule<FootballMatchDetails> {
  const FootballModule();

  static const String gameSlug = 'football_fc27';

  @override
  GameDefinition get definition => const GameDefinition(
        id: gameSlug,
        name: 'Football (Digital)',
        subtitle: 'EA SPORTS FC 27 · Solo Control',
        iconKey: 'sports_soccer',
        status: GameAvailability.active,
        sortOrder: 1,
      );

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
    if (competition.gameId != gameSlug) {
      throw DomainValidationException(
        'Competition ${competition.id} belongs to ${competition.gameId}, not $gameSlug.',
      );
    }

    if (participants.length != 2) {
      throw const DomainValidationException(
        'Football matches require exactly 2 participants.',
        code: 'invalid_participant_count',
      );
    }

    final slot1 = participants.where((p) => p.slot == 1).toList();
    final slot2 = participants.where((p) => p.slot == 2).toList();
    if (slot1.length != 1 || slot2.length != 1) {
      throw const DomainValidationException(
        'Football matches must assign one participant to slot 1 and one to slot 2.',
        code: 'invalid_slots',
      );
    }

    if (slot1.first.competitionParticipantId == slot2.first.competitionParticipantId) {
      throw const DomainValidationException(
        'A participant cannot play against themselves.',
        code: 'duplicate_participant',
      );
    }

    if (details.side1Goals < 0 || details.side2Goals < 0) {
      throw const DomainValidationException(
        'Goals cannot be negative.',
        code: 'negative_score',
      );
    }

    if ((details.penaltiesSide1 != null && details.penaltiesSide1! < 0) ||
        (details.penaltiesSide2 != null && details.penaltiesSide2! < 0)) {
      throw const DomainValidationException(
        'Penalty scores cannot be negative.',
        code: 'negative_penalties',
      );
    }

    if (match.stage.isKnockout && match.status == MatchStatus.completed) {
      if (details.side1Goals == details.side2Goals) {
        final p1 = details.penaltiesSide1;
        final p2 = details.penaltiesSide2;
        if (p1 == null || p2 == null || p1 == p2) {
          throw const DomainValidationException(
            'Completed knockout matches tied on goals require decisive penalty scores.',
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
    for (final criterion in tieBreakers) {
      final cmp = switch (criterion) {
        FootballTieBreaker.points => b.points.compareTo(a.points),
        FootballTieBreaker.goalDifference =>
          b.goalDifference.compareTo(a.goalDifference),
        FootballTieBreaker.goalsScored => b.goalsFor.compareTo(a.goalsFor),
        FootballTieBreaker.wins => b.wins.compareTo(a.wins),
        FootballTieBreaker.name =>
          a.profile.displayName.toLowerCase().compareTo(b.profile.displayName.toLowerCase()),
      };
      if (cmp != 0) return cmp;
    }

    final nameCmp = a.profile.displayName
        .toLowerCase()
        .compareTo(b.profile.displayName.toLowerCase());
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
