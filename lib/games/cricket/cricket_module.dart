import '../../domain/games/game_module.dart';
import '../../domain/models/competition.dart';
import '../../domain/models/game_definition.dart';
import '../../domain/models/match_record.dart';
import '../../domain/models/standings.dart';
import '../../domain/models/validation_result.dart';
import 'cricket_models.dart';

/// Cricket game module supporting Quick Matches, Tournaments, NRR, and Super Overs.
class CricketModule extends GameModule<CricketMatchDetails> {
  const CricketModule();

  static const String gameSlug = 'cricket';

  @override
  GameDefinition get definition => const GameDefinition(
        id: gameSlug,
        name: 'Cricket',
        subtitle: 'Quick Match, Overs, Scorecard & NRR Cups',
        iconKey: 'sports_cricket',
        status: GameAvailability.active,
        sortOrder: 6,
      );

  @override
  bool get isTeamGame => true;

  @override
  String get defaultScoreUnit => 'Runs';

  @override
  String get defaultTiebreakerLabel => 'Super Over';

  @override
  Map<String, dynamic> defaultScoringConfigJson() =>
      const CricketScoringConfig().toJson();

  @override
  CricketMatchDetails createDefaultDetails(String matchId, DateTime now) =>
      CricketMatchDetails.empty(matchId: matchId, now: now);

  @override
  CricketMatchDetails createDefaultDetailsForCompetition(
    Competition competition,
    String matchId,
    DateTime now,
  ) {
    final config = parseScoringConfig(competition.scoringConfigJson);
    final tossMap = competition.scoringConfigJson['quickMatchToss'];
    var tossUsed = false;
    var pendingToss = false;
    int? tossWinnerSlot;
    CricketTossDecision? tossDecision;
    var battingFirstSlot = 1;
    if (tossMap is Map) {
      tossUsed = tossMap['tossUsed'] == true;
      pendingToss = tossMap['pendingToss'] == true;
      tossWinnerSlot = (tossMap['tossWinnerSlot'] as num?)?.toInt();
      if (tossMap['tossDecision'] != null) {
        tossDecision =
            CricketTossDecision.fromValue(tossMap['tossDecision'] as String?);
      }
      final rawBatFirst = (tossMap['battingFirstSlot'] as num?)?.toInt();
      if (rawBatFirst == 1 || rawBatFirst == 2) {
        battingFirstSlot = rawBatFirst!;
      }
    }
    return CricketMatchDetails.empty(
      matchId: matchId,
      now: now,
      oversLimit: config.defaultOversLimit,
      wicketsLimit: config.defaultWicketsLimit,
      scoringMode: config.defaultScoringMode,
      tossUsed: tossUsed,
      pendingToss: pendingToss,
      tossWinnerSlot: tossWinnerSlot,
      tossDecision: tossDecision,
      battingFirstSlot: battingFirstSlot,
    );
  }

  @override
  CricketScoringConfig parseScoringConfig(Map<String, dynamic> json) =>
      CricketScoringConfig.fromJson(json);

  @override
  void validateMatch({
    required Competition competition,
    required MatchRecord match,
    required List<MatchParticipant> participants,
    required CricketMatchDetails details,
  }) {
    if (competition.gameId != gameSlug) {
      throw DomainValidationException(
        'Competition ${competition.id} belongs to ${competition.gameId}, not $gameSlug.',
      );
    }

    if (participants.length != 2) {
      throw const DomainValidationException(
        'Cricket matches require exactly 2 teams.',
        code: 'invalid_participant_count',
      );
    }

    final slot1 = participants.where((p) => p.slot == 1).toList();
    final slot2 = participants.where((p) => p.slot == 2).toList();
    if (slot1.length != 1 || slot2.length != 1) {
      throw const DomainValidationException(
        'Matches must assign one team to slot 1 and one to slot 2.',
        code: 'invalid_slots',
      );
    }

    if (slot1.first.competitionParticipantId ==
        slot2.first.competitionParticipantId) {
      throw const DomainValidationException(
        'A team cannot play against itself.',
        code: 'duplicate_participant',
      );
    }

    if (details.wicketsLimit < 1 || details.wicketsLimit > 15) {
      throw const DomainValidationException(
        'Wickets limit must be between 1 and 15.',
        code: 'invalid_wickets_limit',
      );
    }

    if (details.oversLimit != null && details.oversLimit! <= 0) {
      throw const DomainValidationException(
        'Overs per innings must be greater than 0.',
        code: 'invalid_overs_limit',
      );
    }

    for (final inn in [details.innings1, details.innings2]) {
      if (inn.runs < 0 || inn.wickets < 0 || inn.legalBalls < 0) {
        throw const DomainValidationException(
          'Runs, wickets, and balls cannot be negative.',
          code: 'negative_score',
        );
      }
      if (inn.wickets > details.wicketsLimit) {
        throw DomainValidationException(
          'Wickets (${inn.wickets}) cannot exceed ${details.wicketsLimit}.',
          code: 'wickets_exceed_limit',
        );
      }
      if (details.oversLimit != null &&
          inn.legalBalls > details.oversLimit! * 6) {
        throw DomainValidationException(
          'Overs bowled (${inn.oversText}) cannot exceed match limit (${details.oversLimit}).',
          code: 'overs_exceed_limit',
        );
      }
      final ex = inn.extras;
      if (ex.totalOnly < 0 ||
          ex.wides < 0 ||
          ex.noBalls < 0 ||
          ex.byes < 0 ||
          ex.legByes < 0 ||
          ex.penaltyRuns < 0) {
        throw const DomainValidationException(
          'Extras cannot be negative.',
          code: 'negative_extras',
        );
      }
    }

    if ((details.superOverSide1Runs != null &&
            details.superOverSide1Runs! < 0) ||
        (details.superOverSide2Runs != null &&
            details.superOverSide2Runs! < 0)) {
      throw const DomainValidationException(
        'Super Over runs cannot be negative.',
        code: 'negative_super_over',
      );
    }

    if (match.stage.isKnockout && match.status == MatchStatus.completed) {
      final s1 = details.runsForSlot(1);
      final s2 = details.runsForSlot(2);
      if (s1 == s2) {
        final so1 = details.superOverSide1Runs;
        final so2 = details.superOverSide2Runs;
        if (so1 == null || so2 == null || so1 == so2) {
          throw const DomainValidationException(
            'Tied knockout cricket matches require a decisive Super Over score.',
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
    required CricketMatchDetails details,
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

    final r1 = details.runsForSlot(1);
    final r2 = details.runsForSlot(2);

    if (r1 > r2) {
      return MatchResolution(
        slotOutcomes: const {1: MatchOutcome.win, 2: MatchOutcome.loss},
        slotPoints: {1: config.winPoints, 2: config.lossPoints},
        winnerParticipantId: side1.competitionParticipantId,
      );
    }

    if (r2 > r1) {
      return MatchResolution(
        slotOutcomes: const {1: MatchOutcome.loss, 2: MatchOutcome.win},
        slotPoints: {1: config.lossPoints, 2: config.winPoints},
        winnerParticipantId: side2.competitionParticipantId,
      );
    }

    String? knockoutWinner;
    final so1 = details.superOverSide1Runs;
    final so2 = details.superOverSide2Runs;
    if (so1 != null && so2 != null && so1 != so2) {
      knockoutWinner = so1 > so2
          ? side1.competitionParticipantId
          : side2.competitionParticipantId;
      if (match.stage.isKnockout) {
        return MatchResolution(
          slotOutcomes: const {1: MatchOutcome.draw, 2: MatchOutcome.draw},
          slotPoints: {1: config.drawPoints, 2: config.drawPoints},
          winnerParticipantId: knockoutWinner,
        );
      }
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
    required List<MatchWithDetails<CricketMatchDetails>> completedMatches,
    required List<PointAdjustment> adjustments,
    required DateTime now,
  }) {
    final config = parseScoringConfig(competition.scoringConfigJson);
    final accumulators = <String, _CricketAccumulator>{
      for (final profile in participants)
        profile.participant.id: _CricketAccumulator(profile),
    };

    final tableMatches = completedMatches
        .where(
          (m) =>
              m.match.status == MatchStatus.completed &&
              !m.match.stage.isKnockout,
        )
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
      final d = bundle.details;

      final inn1Slot = d.inningsForSlot(1);
      final inn2Slot = d.inningsForSlot(2);
      final oversLimit = d.oversLimit;

      final acc1 = accumulators[side1.competitionParticipantId];
      final acc2 = accumulators[side2.competitionParticipantId];

      if (acc1 != null) {
        acc1.recordMatch(
          runsScored: inn1Slot.runs,
          oversFaced: inn1Slot.effectiveOversForNrr(oversLimit),
          runsConceded: inn2Slot.runs,
          oversBowled: inn2Slot.effectiveOversForNrr(oversLimit),
          wicketsTaken: inn2Slot.wickets,
          outcome: resolution.slotOutcomes[1]!,
          points: resolution.slotPoints[1]!,
        );
      }

      if (acc2 != null) {
        acc2.recordMatch(
          runsScored: inn2Slot.runs,
          oversFaced: inn2Slot.effectiveOversForNrr(oversLimit),
          runsConceded: inn1Slot.runs,
          oversBowled: inn1Slot.effectiveOversForNrr(oversLimit),
          wicketsTaken: inn1Slot.wickets,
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
          draws: sorted[i].ties,
          losses: sorted[i].losses,
          points: sorted[i].points,
          recentForm: List.unmodifiable(sorted[i].recentForm),
          gameStats: {
            'nrr': sorted[i].netRunRate,
            'runsFor': sorted[i].runsScored,
            'runsAgainst': sorted[i].runsConceded,
            'wicketsTaken': sorted[i].wicketsTaken,
            'gd': sorted[i].runsScored - sorted[i].runsConceded,
            'gf': sorted[i].runsScored,
            'ga': sorted[i].runsConceded,
            'winPct': sorted[i].winPercentage,
          },
          rebuiltAt: now,
        ),
    ];
  }

  int _compareAccumulators(
    _CricketAccumulator a,
    _CricketAccumulator b,
    List<CricketTieBreaker> tieBreakers,
  ) {
    final nameA = a.profile.primaryDisplayName(isTeamGame: true).toLowerCase();
    final nameB = b.profile.primaryDisplayName(isTeamGame: true).toLowerCase();
    for (final criterion in tieBreakers) {
      final cmp = switch (criterion) {
        CricketTieBreaker.points => b.points.compareTo(a.points),
        CricketTieBreaker.nrr => b.netRunRate.compareTo(a.netRunRate),
        CricketTieBreaker.wins => b.wins.compareTo(a.wins),
        CricketTieBreaker.runsScored => b.runsScored.compareTo(a.runsScored),
        CricketTieBreaker.name => nameA.compareTo(nameB),
      };
      if (cmp != 0) return cmp;
    }

    final nameCmp = nameA.compareTo(nameB);
    if (nameCmp != 0) return nameCmp;
    return a.profile.participant.id.compareTo(b.profile.participant.id);
  }

  @override
  String formatScoreSummary(CricketMatchDetails details) {
    final inn1 = details.inningsForSlot(1);
    final inn2 = details.inningsForSlot(2);
    return '${inn1.runs}/${inn1.wickets} - ${inn2.runs}/${inn2.wickets}';
  }

  /// Human-friendly Cricket margin/status line (e.g. "Royal XI won by 14 runs").
  static String describeMatchResult({
    required CricketMatchDetails details,
    required String team1Name,
    required String team2Name,
    bool isCompleted = true,
  }) {
    final r1 = details.runsForSlot(1);
    final r2 = details.runsForSlot(2);
    final w1 = details.wicketsForSlot(1);
    final w2 = details.wicketsForSlot(2);

    if (!isCompleted) {
      final chasingSlot = details.innings2.battingSlot;
      final firstRuns = details.innings1.runs;
      final chasingRuns = details.innings2.runs;
      final chasingTeam = chasingSlot == 1 ? team1Name : team2Name;
      if (details.innings1.legalBalls == 0 &&
          firstRuns == 0 &&
          details.innings2.legalBalls == 0 &&
          chasingRuns == 0) {
        if (details.pendingToss) {
          return 'Perform coin toss to start';
        }
        final batFirst = details.battingFirstSlot == 1 ? team1Name : team2Name;
        if (details.tossUsed && details.tossWinnerSlot != null) {
          final winner =
              details.tossWinnerSlot == 1 ? team1Name : team2Name;
          final elected = details.tossDecision == CricketTossDecision.bowl
              ? 'bowl'
              : 'bat';
          return '$winner won toss & elected to $elected';
        }
        return '$batFirst to bat first';
      }
      if (details.innings2.legalBalls > 0 || chasingRuns > 0 || w2 > 0) {
        final target = firstRuns + 1;
        final needed = (target - chasingRuns).clamp(0, 9999);
        if (needed == 0) {
          final wktsLeft = (details.wicketsLimit -
                  details.inningsForSlot(chasingSlot).wickets)
              .clamp(1, details.wicketsLimit);
          return '$chasingTeam won by $wktsLeft wicket${wktsLeft == 1 ? '' : 's'}';
        }
        return '$chasingTeam need $needed run${needed == 1 ? '' : 's'} to win';
      }
      final batFirst = details.battingFirstSlot == 1 ? team1Name : team2Name;
      return '$batFirst batting · ${details.innings1.shortScoreText}';
    }

    if (r1 == r2) {
      final so1 = details.superOverSide1Runs;
      final so2 = details.superOverSide2Runs;
      if (so1 != null && so2 != null && so1 != so2) {
        final winner = so1 > so2 ? team1Name : team2Name;
        return 'Match tied ($winner won Super Over $so1 - $so2)';
      }
      return 'Match tied ($r1/$w1 - $r2/$w2)';
    }

    final winnerSlot = r1 > r2 ? 1 : 2;
    final winnerName = winnerSlot == 1 ? team1Name : team2Name;
    if (winnerSlot == details.battingFirstSlot) {
      final margin = (r1 - r2).abs();
      return '$winnerName won by $margin run${margin == 1 ? '' : 's'}';
    }
    final chasingWickets = details.inningsForSlot(winnerSlot).wickets;
    final wktsRemaining =
        (details.wicketsLimit - chasingWickets).clamp(1, details.wicketsLimit);
    return '$winnerName won by $wktsRemaining wicket${wktsRemaining == 1 ? '' : 's'}';
  }

  @override
  (int score, int margin) winnerScoreAndMargin(dynamic details, int winnerSlot) {
    if (details is! CricketMatchDetails) return (0, 0);
    final r1 = details.runsForSlot(1);
    final r2 = details.runsForSlot(2);
    if (winnerSlot == 1) return (r1, r1 - r2);
    return (r2, r2 - r1);
  }
}

class _CricketAccumulator {
  _CricketAccumulator(this.profile);

  final ParticipantProfile profile;
  int played = 0;
  int wins = 0;
  int ties = 0;
  int losses = 0;
  int runsScored = 0;
  double oversFaced = 0;
  int runsConceded = 0;
  double oversBowled = 0;
  int wicketsTaken = 0;
  double points = 0;
  final List<MatchOutcome> recentForm = [];

  double get netRunRate {
    final forRate = oversFaced > 0 ? runsScored / oversFaced : 0.0;
    final againstRate = oversBowled > 0 ? runsConceded / oversBowled : 0.0;
    return forRate - againstRate;
  }

  double get winPercentage => played == 0 ? 0.0 : (wins / played) * 100.0;

  void recordMatch({
    required int runsScored,
    required double oversFaced,
    required int runsConceded,
    required double oversBowled,
    required int wicketsTaken,
    required MatchOutcome outcome,
    required double points,
  }) {
    played++;
    this.runsScored += runsScored;
    this.oversFaced += oversFaced;
    this.runsConceded += runsConceded;
    this.oversBowled += oversBowled;
    this.wicketsTaken += wicketsTaken;
    this.points += points;
    switch (outcome) {
      case MatchOutcome.win:
        wins++;
      case MatchOutcome.draw:
        ties++;
      case MatchOutcome.loss:
        losses++;
    }
    recentForm.add(outcome);
  }
}
