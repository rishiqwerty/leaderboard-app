import '../models/competition.dart';
import '../models/game_definition.dart';
import '../models/match_record.dart';
import '../models/validation_result.dart';

/// Strategy chosen when a Knockout tournament has 9 participants.
enum KnockoutNineStrategy {
  /// User selects 2 participants to play an extra Play-In match for the #8 QF spot.
  playInForEighth('play_in_for_eighth'),

  /// 8 participants play Quarters; the highest-scoring QF winner faces the 9th Extra Player
  /// in a Wildcard match before Semi-Finals.
  bestWinnerVsExtra('best_winner_vs_extra'),

  /// Standard 16-slot Round of 16 bracket with top-seed byes.
  standardByes('standard_byes');

  const KnockoutNineStrategy(this.value);
  final String value;

  static KnockoutNineStrategy fromValue(String? value) {
    return KnockoutNineStrategy.values.firstWhere(
      (e) => e.value == value,
      orElse: () => KnockoutNineStrategy.standardByes,
    );
  }
}

/// Optional knockout configuration stored inside `competition.scoringConfigJson['knockoutConfig']`.
class KnockoutBracketConfig {
  const KnockoutBracketConfig({
    this.nineStrategy = KnockoutNineStrategy.standardByes,
    this.playInParticipant1Id,
    this.playInParticipant2Id,
    this.extraParticipantId,
  });

  final KnockoutNineStrategy nineStrategy;
  final String? playInParticipant1Id;
  final String? playInParticipant2Id;
  final String? extraParticipantId;

  factory KnockoutBracketConfig.fromCompetition(Competition competition) {
    final raw = competition.scoringConfigJson['knockoutConfig'];
    if (raw is! Map<String, dynamic>) {
      return const KnockoutBracketConfig();
    }
    return KnockoutBracketConfig(
      nineStrategy: KnockoutNineStrategy.fromValue(raw['nineStrategy'] as String?),
      playInParticipant1Id: raw['playInParticipant1Id'] as String?,
      playInParticipant2Id: raw['playInParticipant2Id'] as String?,
      extraParticipantId: raw['extraParticipantId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'nineStrategy': nineStrategy.value,
        if (playInParticipant1Id != null)
          'playInParticipant1Id': playInParticipant1Id,
        if (playInParticipant2Id != null)
          'playInParticipant2Id': playInParticipant2Id,
        if (extraParticipantId != null) 'extraParticipantId': extraParticipantId,
      };
}

/// Output bundle of a generated fixture before persistence.
class GeneratedMatch {
  const GeneratedMatch({
    required this.match,
    required this.participants,
  });

  final MatchRecord match;
  final List<MatchParticipant> participants;
}

/// Deterministic, game-agnostic fixture and knockout bracket generator.
class ScheduleGenerator {
  const ScheduleGenerator();

  /// Generates fixtures for [competition] and [participants].
  List<GeneratedMatch> generate({
    required Competition competition,
    required List<CompetitionParticipant> participants,
    required String Function() idFactory,
    required DateTime now,
  }) {
    final active = participants
        .where((p) => p.status == ParticipantStatus.active)
        .toList();

    if (active.length < 2) {
      throw const DomainValidationException(
        'At least 2 participants are required to generate fixtures.',
        code: 'insufficient_participants',
      );
    }

    return switch (competition.format) {
      CompetitionFormat.league => _generateRoundRobin(
          competitionId: competition.id,
          participants: active,
          stage: MatchStage.league,
          labelPrefix: 'Matchday',
          idFactory: idFactory,
          now: now,
        ),
      CompetitionFormat.groupsKnockout => _generateGroupsAndKnockout(
          competition: competition,
          participants: active,
          idFactory: idFactory,
          now: now,
        ),
      CompetitionFormat.knockout => _generateKnockoutBracket(
          competition: competition,
          participants: active,
          idFactory: idFactory,
          now: now,
        ),
    };
  }

  List<GeneratedMatch> _generateRoundRobin({
    required String competitionId,
    required List<CompetitionParticipant> participants,
    required MatchStage stage,
    required String labelPrefix,
    String? groupTag,
    required String Function() idFactory,
    required DateTime now,
  }) {
    final list = <CompetitionParticipant?>[...participants];
    if (list.length.isOdd) {
      list.add(null);
    }

    final n = list.length;
    final rounds = n - 1;
    final half = n ~/ 2;
    final rotating = list.sublist(1);
    final fixed = list.first;
    final results = <GeneratedMatch>[];

    for (var round = 0; round < rounds; round++) {
      final roundOrder = <CompetitionParticipant?>[fixed, ...rotating];
      for (var i = 0; i < half; i++) {
        final first = roundOrder[i];
        final second = roundOrder[n - 1 - i];
        if (first == null || second == null) continue;

        final swapHomeAway = round.isOdd && i == 0;
        final side1 = swapHomeAway ? second : first;
        final side2 = swapHomeAway ? first : second;
        final matchId = idFactory();
        final roundNum = round + 1;
        final label = groupTag == null
            ? '$labelPrefix $roundNum'
            : 'Group $groupTag · $labelPrefix $roundNum';

        results.add(
          GeneratedMatch(
            match: MatchRecord(
              id: matchId,
              competitionId: competitionId,
              stage: stage,
              roundNumber: roundNum,
              matchLabel: label,
              status: MatchStatus.scheduled,
              version: 1,
              createdAt: now,
              updatedAt: now,
            ),
            participants: [
              MatchParticipant(
                id: idFactory(),
                matchId: matchId,
                competitionParticipantId: side1.id,
                slot: 1,
              ),
              MatchParticipant(
                id: idFactory(),
                matchId: matchId,
                competitionParticipantId: side2.id,
                slot: 2,
              ),
            ],
          ),
        );
      }

      final last = rotating.removeLast();
      rotating.insert(0, last);
    }

    return results;
  }

  List<GeneratedMatch> _generateGroupsAndKnockout({
    required Competition competition,
    required List<CompetitionParticipant> participants,
    required String Function() idFactory,
    required DateTime now,
  }) {
    if (participants.length < 4) {
      throw const DomainValidationException(
        'Groups + Knockout format requires at least 4 participants.',
        code: 'insufficient_participants_groups',
      );
    }

    final groups = <String, List<CompetitionParticipant>>{};
    for (var i = 0; i < participants.length; i++) {
      final p = participants[i];
      final label = (p.groupLabel != null && p.groupLabel!.trim().isNotEmpty)
          ? p.groupLabel!.trim().toUpperCase()
          : (i.isEven ? 'A' : 'B');
      groups.putIfAbsent(label, () => []).add(p);
    }

    final results = <GeneratedMatch>[];
    final sortedGroupNames = groups.keys.toList()..sort();
    for (final groupName in sortedGroupNames) {
      final members = groups[groupName]!;
      if (members.length < 2) {
        throw DomainValidationException(
          'Group $groupName needs at least 2 participants.',
          code: 'group_too_small',
        );
      }
      results.addAll(
        _generateRoundRobin(
          competitionId: competition.id,
          participants: members,
          stage: MatchStage.group,
          labelPrefix: 'MD',
          groupTag: groupName,
          idFactory: idFactory,
          now: now,
        ),
      );
    }

    final cutoff = competition.qualificationCutoff ?? 4;
    final knockoutCount = cutoff >= 8 && participants.length >= 8
        ? 8
        : (cutoff <= 2 ? 2 : 4);
    results.addAll(
      _generateEmptyKnockoutTree(
        competitionId: competition.id,
        bracketSize: knockoutCount,
        idFactory: idFactory,
        now: now,
      ),
    );

    return results;
  }

  List<GeneratedMatch> _generateKnockoutBracket({
    required Competition competition,
    required List<CompetitionParticipant> participants,
    required String Function() idFactory,
    required DateTime now,
  }) {
    if (participants.length > 16) {
      throw const DomainValidationException(
        'Knockout brackets currently support up to 16 participants.',
        code: 'too_many_knockout_participants',
      );
    }

    final koConfig = KnockoutBracketConfig.fromCompetition(competition);
    if (participants.length == 5 || participants.length == 9) {
      if (koConfig.nineStrategy == KnockoutNineStrategy.playInForEighth) {
        return _generateOddPlayInBracket(
          competitionId: competition.id,
          participants: participants,
          config: koConfig,
          idFactory: idFactory,
          now: now,
        );
      }
      if (koConfig.nineStrategy == KnockoutNineStrategy.bestWinnerVsExtra) {
        return _generateOddBestWinnerBracket(
          competitionId: competition.id,
          participants: participants,
          config: koConfig,
          idFactory: idFactory,
          now: now,
        );
      }
    }

    return _generateStandardPowerOfTwoBracket(
      competitionId: competition.id,
      participants: participants,
      idFactory: idFactory,
      now: now,
    );
  }

  /// Option 2 for 5 or 9 players:
  /// 2 selected players play a Play-In match for the last bracket spot (#4 or #8);
  /// remaining 3 or 7 players fill Semis (for 5) or Quarters (for 9) with 0 byes.
  List<GeneratedMatch> _generateOddPlayInBracket({
    required String competitionId,
    required List<CompetitionParticipant> participants,
    required KnockoutBracketConfig config,
    required String Function() idFactory,
    required DateTime now,
  }) {
    final isFive = participants.length == 5;
    final byId = {for (final p in participants) p.id: p};
    final p1 = byId[config.playInParticipant1Id] ??
        participants[participants.length - 2];
    final p2 = byId[config.playInParticipant2Id] ?? participants.last;
    if (p1.id == p2.id) {
      throw const DomainValidationException(
        'Select two distinct players for the Play-In match.',
        code: 'invalid_play_in_pair',
      );
    }

    final remaining = participants
        .where((p) => p.id != p1.id && p.id != p2.id)
        .toList()
      ..sort((a, b) => (a.seed ?? 999).compareTo(b.seed ?? 999));

    final playInId = idFactory();
    final playIn = GeneratedMatch(
      match: MatchRecord(
        id: playInId,
        competitionId: competitionId,
        stage: MatchStage.playIn,
        roundNumber: 1,
        matchLabel: isFive ? 'Play-In · Seed #4' : 'Play-In · Seed #8',
        bracketSlot: 1,
        status: MatchStatus.scheduled,
        version: 1,
        createdAt: now,
        updatedAt: now,
      ),
      participants: [
        MatchParticipant(
          id: idFactory(),
          matchId: playInId,
          competitionParticipantId: p1.id,
          slot: 1,
        ),
        MatchParticipant(
          id: idFactory(),
          matchId: playInId,
          competitionParticipantId: p2.id,
          slot: 2,
        ),
      ],
    );

    if (isFive) {
      final sf1Id = idFactory();
      final sf2Id = idFactory();
      final finalId = idFactory();

      final sfMatches = [
        GeneratedMatch(
          match: MatchRecord(
            id: sf1Id,
            competitionId: competitionId,
            stage: MatchStage.semiFinal,
            roundNumber: 2,
            matchLabel: 'SF 1',
            bracketSlot: 1,
            feederMatch2Id: playInId,
            status: MatchStatus.scheduled,
            version: 1,
            createdAt: now,
            updatedAt: now,
          ),
          participants: [
            MatchParticipant(
              id: idFactory(),
              matchId: sf1Id,
              competitionParticipantId: remaining[0].id,
              slot: 1,
            ),
          ],
        ),
        GeneratedMatch(
          match: MatchRecord(
            id: sf2Id,
            competitionId: competitionId,
            stage: MatchStage.semiFinal,
            roundNumber: 2,
            matchLabel: 'SF 2',
            bracketSlot: 2,
            status: MatchStatus.scheduled,
            version: 1,
            createdAt: now,
            updatedAt: now,
          ),
          participants: [
            MatchParticipant(
              id: idFactory(),
              matchId: sf2Id,
              competitionParticipantId: remaining[1].id,
              slot: 1,
            ),
            MatchParticipant(
              id: idFactory(),
              matchId: sf2Id,
              competitionParticipantId: remaining[2].id,
              slot: 2,
            ),
          ],
        ),
      ];

      final finalMatch = GeneratedMatch(
        match: MatchRecord(
          id: finalId,
          competitionId: competitionId,
          stage: MatchStage.finalRound,
          roundNumber: 3,
          matchLabel: 'Final',
          bracketSlot: 1,
          feederMatch1Id: sf1Id,
          feederMatch2Id: sf2Id,
          status: MatchStatus.scheduled,
          version: 1,
          createdAt: now,
          updatedAt: now,
        ),
        participants: const [],
      );

      return [playIn, ...sfMatches, finalMatch];
    }

    // 9 players: 7 direct QF players + Play-In winner in QF 1 slot 2.
    final qfMatches = <GeneratedMatch>[];
    final pairs = [
      (remaining[0], null),
      (remaining[3], remaining[4]),
      (remaining[1], remaining[6]),
      (remaining[2], remaining[5]),
    ];

    for (var i = 0; i < 4; i++) {
      final qfId = idFactory();
      final (home, away) = pairs[i];
      qfMatches.add(
        GeneratedMatch(
          match: MatchRecord(
            id: qfId,
            competitionId: competitionId,
            stage: MatchStage.quarterFinal,
            roundNumber: 2,
            matchLabel: 'QF ${i + 1}',
            bracketSlot: i + 1,
            feederMatch2Id: i == 0 ? playInId : null,
            status: MatchStatus.scheduled,
            version: 1,
            createdAt: now,
            updatedAt: now,
          ),
          participants: [
            MatchParticipant(
              id: idFactory(),
              matchId: qfId,
              competitionParticipantId: home.id,
              slot: 1,
            ),
            if (away != null)
              MatchParticipant(
                id: idFactory(),
                matchId: qfId,
                competitionParticipantId: away.id,
                slot: 2,
              ),
          ],
        ),
      );
    }

    final sf1Id = idFactory();
    final sf2Id = idFactory();
    final finalId = idFactory();

    final sfMatches = [
      GeneratedMatch(
        match: MatchRecord(
          id: sf1Id,
          competitionId: competitionId,
          stage: MatchStage.semiFinal,
          roundNumber: 3,
          matchLabel: 'SF 1',
          bracketSlot: 1,
          feederMatch1Id: qfMatches[0].match.id,
          feederMatch2Id: qfMatches[1].match.id,
          status: MatchStatus.scheduled,
          version: 1,
          createdAt: now,
          updatedAt: now,
        ),
        participants: const [],
      ),
      GeneratedMatch(
        match: MatchRecord(
          id: sf2Id,
          competitionId: competitionId,
          stage: MatchStage.semiFinal,
          roundNumber: 3,
          matchLabel: 'SF 2',
          bracketSlot: 2,
          feederMatch1Id: qfMatches[2].match.id,
          feederMatch2Id: qfMatches[3].match.id,
          status: MatchStatus.scheduled,
          version: 1,
          createdAt: now,
          updatedAt: now,
        ),
        participants: const [],
      ),
    ];

    final finalMatch = GeneratedMatch(
      match: MatchRecord(
        id: finalId,
        competitionId: competitionId,
        stage: MatchStage.finalRound,
        roundNumber: 4,
        matchLabel: 'Final',
        bracketSlot: 1,
        feederMatch1Id: sf1Id,
        feederMatch2Id: sf2Id,
        status: MatchStatus.scheduled,
        version: 1,
        createdAt: now,
        updatedAt: now,
      ),
      participants: const [],
    );

    return [playIn, ...qfMatches, ...sfMatches, finalMatch];
  }

  /// Option 3 for 5 or 9 players:
  /// 4 (for 5) or 8 (for 9) players play Round 1 normally.
  /// After Round 1 completes, the winner with most goals faces the Extra Player
  /// in a Wildcard Play-In match (round 2) before advancing to the next round.
  List<GeneratedMatch> _generateOddBestWinnerBracket({
    required String competitionId,
    required List<CompetitionParticipant> participants,
    required KnockoutBracketConfig config,
    required String Function() idFactory,
    required DateTime now,
  }) {
    final isFive = participants.length == 5;
    final byId = {for (final p in participants) p.id: p};
    final extra = byId[config.extraParticipantId] ?? participants.last;
    final pool = participants.where((p) => p.id != extra.id).toList()
      ..sort((a, b) => (a.seed ?? 999).compareTo(b.seed ?? 999));

    if (isFive) {
      final sfMatches = <GeneratedMatch>[];
      for (var i = 0; i < 2; i++) {
        final sfId = idFactory();
        final home = pool[i];
        final away = pool[3 - i];
        sfMatches.add(
          GeneratedMatch(
            match: MatchRecord(
              id: sfId,
              competitionId: competitionId,
              stage: MatchStage.semiFinal,
              roundNumber: 1,
              matchLabel: 'SF ${i + 1}',
              bracketSlot: i + 1,
              status: MatchStatus.scheduled,
              version: 1,
              createdAt: now,
              updatedAt: now,
            ),
            participants: [
              MatchParticipant(
                id: idFactory(),
                matchId: sfId,
                competitionParticipantId: home.id,
                slot: 1,
              ),
              MatchParticipant(
                id: idFactory(),
                matchId: sfId,
                competitionParticipantId: away.id,
                slot: 2,
              ),
            ],
          ),
        );
      }

      final wildcardId = idFactory();
      final wildcard = GeneratedMatch(
        match: MatchRecord(
          id: wildcardId,
          competitionId: competitionId,
          stage: MatchStage.playIn,
          roundNumber: 2,
          matchLabel: 'Wildcard · Top SF Scorer vs Extra',
          bracketSlot: 1,
          status: MatchStatus.scheduled,
          notes: 'Best SF winner faces extra player for Final spot.',
          version: 1,
          createdAt: now,
          updatedAt: now,
        ),
        participants: [
          MatchParticipant(
            id: idFactory(),
            matchId: wildcardId,
            competitionParticipantId: extra.id,
            slot: 2,
          ),
        ],
      );

      final finalId = idFactory();
      final finalMatch = GeneratedMatch(
        match: MatchRecord(
          id: finalId,
          competitionId: competitionId,
          stage: MatchStage.finalRound,
          roundNumber: 3,
          matchLabel: 'Final',
          bracketSlot: 1,
          feederMatch1Id: sfMatches[0].match.id,
          feederMatch2Id: sfMatches[1].match.id,
          status: MatchStatus.scheduled,
          version: 1,
          createdAt: now,
          updatedAt: now,
        ),
        participants: const [],
      );

      return [...sfMatches, wildcard, finalMatch];
    }

    final qfMatches = <GeneratedMatch>[];
    for (var i = 0; i < 4; i++) {
      final qfId = idFactory();
      final home = pool[i];
      final away = pool[7 - i];
      qfMatches.add(
        GeneratedMatch(
          match: MatchRecord(
            id: qfId,
            competitionId: competitionId,
            stage: MatchStage.quarterFinal,
            roundNumber: 1,
            matchLabel: 'QF ${i + 1}',
            bracketSlot: i + 1,
            status: MatchStatus.scheduled,
            version: 1,
            createdAt: now,
            updatedAt: now,
          ),
          participants: [
            MatchParticipant(
              id: idFactory(),
              matchId: qfId,
              competitionParticipantId: home.id,
              slot: 1,
            ),
            MatchParticipant(
              id: idFactory(),
              matchId: qfId,
              competitionParticipantId: away.id,
              slot: 2,
            ),
          ],
        ),
      );
    }

    final wildcardId = idFactory();
    final wildcard = GeneratedMatch(
      match: MatchRecord(
        id: wildcardId,
        competitionId: competitionId,
        stage: MatchStage.playIn,
        roundNumber: 2,
        matchLabel: 'Wildcard · Top QF Scorer vs Extra',
        bracketSlot: 1,
        status: MatchStatus.scheduled,
        notes: 'Best QF winner faces extra player for Semi-Final spot.',
        version: 1,
        createdAt: now,
        updatedAt: now,
      ),
      participants: [
        MatchParticipant(
          id: idFactory(),
          matchId: wildcardId,
          competitionParticipantId: extra.id,
          slot: 2,
        ),
      ],
    );

    final sf1Id = idFactory();
    final sf2Id = idFactory();
    final finalId = idFactory();

    final sfMatches = [
      GeneratedMatch(
        match: MatchRecord(
          id: sf1Id,
          competitionId: competitionId,
          stage: MatchStage.semiFinal,
          roundNumber: 3,
          matchLabel: 'SF 1',
          bracketSlot: 1,
          feederMatch1Id: qfMatches[0].match.id,
          feederMatch2Id: qfMatches[1].match.id,
          status: MatchStatus.scheduled,
          version: 1,
          createdAt: now,
          updatedAt: now,
        ),
        participants: const [],
      ),
      GeneratedMatch(
        match: MatchRecord(
          id: sf2Id,
          competitionId: competitionId,
          stage: MatchStage.semiFinal,
          roundNumber: 3,
          matchLabel: 'SF 2',
          bracketSlot: 2,
          feederMatch1Id: qfMatches[2].match.id,
          feederMatch2Id: qfMatches[3].match.id,
          status: MatchStatus.scheduled,
          version: 1,
          createdAt: now,
          updatedAt: now,
        ),
        participants: const [],
      ),
    ];

    final finalMatch = GeneratedMatch(
      match: MatchRecord(
        id: finalId,
        competitionId: competitionId,
        stage: MatchStage.finalRound,
        roundNumber: 4,
        matchLabel: 'Final',
        bracketSlot: 1,
        feederMatch1Id: sf1Id,
        feederMatch2Id: sf2Id,
        status: MatchStatus.scheduled,
        version: 1,
        createdAt: now,
        updatedAt: now,
      ),
      participants: const [],
    );

    return [...qfMatches, wildcard, ...sfMatches, finalMatch];
  }

  List<GeneratedMatch> _generateStandardPowerOfTwoBracket({
    required String competitionId,
    required List<CompetitionParticipant> participants,
    required String Function() idFactory,
    required DateTime now,
  }) {
    var bracketSize = 2;
    while (bracketSize < participants.length) {
      bracketSize *= 2;
    }

    final seeded = [...participants]
      ..sort((a, b) => (a.seed ?? 999).compareTo(b.seed ?? 999));

    final slots = List<CompetitionParticipant?>.filled(bracketSize, null);
    for (var i = 0; i < seeded.length; i++) {
      slots[i] = seeded[i];
    }

    final pairs = <(CompetitionParticipant?, CompetitionParticipant?)>[];
    for (var i = 0; i < bracketSize ~/ 2; i++) {
      pairs.add((slots[i], slots[bracketSize - 1 - i]));
    }

    final stages = _stagesForBracketSize(bracketSize);
    final matchesByStage = <MatchStage, List<GeneratedMatch>>{};

    for (var sIdx = 0; sIdx < stages.length; sIdx++) {
      final stage = stages[sIdx];
      final matchCount = bracketSize >> (sIdx + 1);
      final stageMatches = <GeneratedMatch>[];

      for (var mIdx = 0; mIdx < matchCount; mIdx++) {
        final matchId = idFactory();
        String? feeder1;
        String? feeder2;
        final matchParticipants = <MatchParticipant>[];

        if (sIdx == 0) {
          final (p1, p2) = pairs[mIdx];
          if (p1 != null && p2 != null) {
            matchParticipants.addAll([
              MatchParticipant(
                id: idFactory(),
                matchId: matchId,
                competitionParticipantId: p1.id,
                slot: 1,
              ),
              MatchParticipant(
                id: idFactory(),
                matchId: matchId,
                competitionParticipantId: p2.id,
                slot: 2,
              ),
            ]);
          } else if (p1 != null) {
            matchParticipants.add(
              MatchParticipant(
                id: idFactory(),
                matchId: matchId,
                competitionParticipantId: p1.id,
                slot: 1,
              ),
            );
          }
        } else {
          final prevMatches = matchesByStage[stages[sIdx - 1]]!;
          feeder1 = prevMatches[mIdx * 2].match.id;
          feeder2 = prevMatches[mIdx * 2 + 1].match.id;

          if (sIdx == 1) {
            final f1 = prevMatches[mIdx * 2];
            final f2 = prevMatches[mIdx * 2 + 1];
            if (f1.participants.length == 1) {
              matchParticipants.add(
                MatchParticipant(
                  id: idFactory(),
                  matchId: matchId,
                  competitionParticipantId:
                      f1.participants.first.competitionParticipantId,
                  slot: 1,
                ),
              );
            }
            if (f2.participants.length == 1) {
              matchParticipants.add(
                MatchParticipant(
                  id: idFactory(),
                  matchId: matchId,
                  competitionParticipantId:
                      f2.participants.first.competitionParticipantId,
                  slot: 2,
                ),
              );
            }
          }
        }

        final isBye = sIdx == 0 && matchParticipants.length == 1;

        stageMatches.add(
          GeneratedMatch(
            match: MatchRecord(
              id: matchId,
              competitionId: competitionId,
              stage: stage,
              roundNumber: sIdx + 1,
              matchLabel: _knockoutLabel(stage, mIdx + 1),
              bracketSlot: mIdx + 1,
              feederMatch1Id: feeder1,
              feederMatch2Id: feeder2,
              status: isBye ? MatchStatus.cancelled : MatchStatus.scheduled,
              notes: isBye ? 'Bye' : null,
              version: 1,
              createdAt: now,
              updatedAt: now,
            ),
            participants: matchParticipants,
          ),
        );
      }

      matchesByStage[stage] = stageMatches;
    }

    return [
      for (final stage in stages) ...matchesByStage[stage]!,
    ];
  }

  List<GeneratedMatch> _generateEmptyKnockoutTree({
    required String competitionId,
    required int bracketSize,
    required String Function() idFactory,
    required DateTime now,
  }) {
    final stages = _stagesForBracketSize(bracketSize);
    final matchesByStage = <MatchStage, List<GeneratedMatch>>{};

    for (var sIdx = 0; sIdx < stages.length; sIdx++) {
      final stage = stages[sIdx];
      final matchCount = bracketSize >> (sIdx + 1);
      final stageMatches = <GeneratedMatch>[];
      for (var mIdx = 0; mIdx < matchCount; mIdx++) {
        final matchId = idFactory();
        String? feeder1;
        String? feeder2;
        if (sIdx > 0) {
          final prev = matchesByStage[stages[sIdx - 1]]!;
          feeder1 = prev[mIdx * 2].match.id;
          feeder2 = prev[mIdx * 2 + 1].match.id;
        }
        stageMatches.add(
          GeneratedMatch(
            match: MatchRecord(
              id: matchId,
              competitionId: competitionId,
              stage: stage,
              roundNumber: sIdx + 1,
              matchLabel: _knockoutLabel(stage, mIdx + 1),
              bracketSlot: mIdx + 1,
              feederMatch1Id: feeder1,
              feederMatch2Id: feeder2,
              status: MatchStatus.scheduled,
              version: 1,
              createdAt: now,
              updatedAt: now,
            ),
            participants: const [],
          ),
        );
      }
      matchesByStage[stage] = stageMatches;
    }

    return [
      for (final stage in stages) ...matchesByStage[stage]!,
    ];
  }

  List<MatchStage> _stagesForBracketSize(int size) {
    return switch (size) {
      2 => const [MatchStage.finalRound],
      4 => const [MatchStage.semiFinal, MatchStage.finalRound],
      8 => const [
          MatchStage.quarterFinal,
          MatchStage.semiFinal,
          MatchStage.finalRound,
        ],
      16 => const [
          MatchStage.roundOf16,
          MatchStage.quarterFinal,
          MatchStage.semiFinal,
          MatchStage.finalRound,
        ],
      _ => const [MatchStage.semiFinal, MatchStage.finalRound],
    };
  }

  String _knockoutLabel(MatchStage stage, int slot) {
    return switch (stage) {
      MatchStage.playIn => 'Play-In $slot',
      MatchStage.roundOf16 => 'R16 $slot',
      MatchStage.quarterFinal => 'QF $slot',
      MatchStage.semiFinal => 'SF $slot',
      MatchStage.finalRound => 'Final',
      _ => '${stage.label} $slot',
    };
  }
}
