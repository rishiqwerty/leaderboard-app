import '../models/competition.dart';
import '../models/game_definition.dart';
import '../models/match_record.dart';
import '../models/validation_result.dart';

/// Strategy chosen when a Knockout tournament has a non-power-of-two number of participants (e.g. 3, 5, 6, 7, 9...).
enum KnockoutNineStrategy {
  /// Play-In match(es) narrow participants to a clean power-of-two main bracket.
  playInForEighth('play_in_for_eighth'),

  /// Power-of-two main pool plays Round 1; top-scoring winner faces Extra challenger
  /// in a Wildcard match before advancing.
  bestWinnerVsExtra('best_winner_vs_extra'),

  /// Standard power-of-two bracket with automatic top-seed Round-1 byes.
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
    this.directByeParticipantId,
  });

  final KnockoutNineStrategy nineStrategy;
  final String? playInParticipant1Id;
  final String? playInParticipant2Id;
  final String? extraParticipantId;
  final String? directByeParticipantId;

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
      directByeParticipantId: raw['directByeParticipantId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'nineStrategy': nineStrategy.value,
        if (playInParticipant1Id != null)
          'playInParticipant1Id': playInParticipant1Id,
        if (playInParticipant2Id != null)
          'playInParticipant2Id': playInParticipant2Id,
        if (extraParticipantId != null) 'extraParticipantId': extraParticipantId,
        if (directByeParticipantId != null)
          'directByeParticipantId': directByeParticipantId,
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

    if (competition.isPointsTableOnly) {
      return const [];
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
    if (isNonPowerOfTwoCount(participants.length)) {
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

  /// True when [count] >= 3 and is not a clean power of 2 (e.g. 3, 5, 6, 7, 9..15).
  static bool isNonPowerOfTwoCount(int count) =>
      count >= 3 && (count & (count - 1)) != 0;

  /// Largest power of 2 strictly less than [count] (for [count] >= 3).
  static int lowerPowerOfTwo(int count) {
    var p = 2;
    while (p * 2 < count) {
      p *= 2;
    }
    return p;
  }

  /// Option 2 for any non-power-of-two participant count >= 3:
  /// Runs `extra = n - lowerPow2` Play-In match(es) so the main bracket has zero byes.
  List<GeneratedMatch> _generateOddPlayInBracket({
    required String competitionId,
    required List<CompetitionParticipant> participants,
    required KnockoutBracketConfig config,
    required String Function() idFactory,
    required DateTime now,
  }) {
    final n = participants.length;
    final targetSize = lowerPowerOfTwo(n);
    final extra = n - targetSize;
    final directCount = targetSize - extra;
    final byId = {for (final p in participants) p.id: p};

    final sorted = [...participants]
      ..sort((a, b) => (a.seed ?? 999).compareTo(b.seed ?? 999));

    final List<GeneratedMatch> playInMatches;
    final List<CompetitionParticipant> directEntrants;

    if (extra == 1) {
      final p1 = byId[config.playInParticipant1Id] ??
          participants[participants.length - 2];
      final p2 = byId[config.playInParticipant2Id] ?? participants.last;
      if (p1.id == p2.id) {
        throw const DomainValidationException(
          'Select two distinct participants for the Play-In match.',
          code: 'invalid_play_in_pair',
        );
      }
      directEntrants = sorted
          .where((p) => p.id != p1.id && p.id != p2.id)
          .toList();
      final playInId = idFactory();
      playInMatches = [
        GeneratedMatch(
          match: MatchRecord(
            id: playInId,
            competitionId: competitionId,
            stage: MatchStage.playIn,
            roundNumber: 1,
            matchLabel: 'Play-In · Seed #$targetSize',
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
        ),
      ];
    } else {
      final prioritized = [...sorted];
      if (config.directByeParticipantId != null) {
        final idx = prioritized.indexWhere(
          (p) => p.id == config.directByeParticipantId,
        );
        if (idx > 0) {
          final picked = prioritized.removeAt(idx);
          prioritized.insert(0, picked);
        }
      }
      directEntrants = prioritized.take(directCount).toList();
      final playInPool = prioritized.skip(directCount).toList();
      playInMatches = <GeneratedMatch>[];
      for (var j = 0; j < extra; j++) {
        final playInId = idFactory();
        final home = playInPool[j];
        final away = playInPool[playInPool.length - 1 - j];
        playInMatches.add(
          GeneratedMatch(
            match: MatchRecord(
              id: playInId,
              competitionId: competitionId,
              stage: MatchStage.playIn,
              roundNumber: 1,
              matchLabel: 'Play-In ${j + 1}',
              bracketSlot: j + 1,
              status: MatchStatus.scheduled,
              version: 1,
              createdAt: now,
              updatedAt: now,
            ),
            participants: [
              MatchParticipant(
                id: idFactory(),
                matchId: playInId,
                competitionParticipantId: home.id,
                slot: 1,
              ),
              MatchParticipant(
                id: idFactory(),
                matchId: playInId,
                competitionParticipantId: away.id,
                slot: 2,
              ),
            ],
          ),
        );
      }
    }

    // Build `targetSize` bracket slot sources: direct top seeds + Play-In winners.
    final sources = <({CompetitionParticipant? direct, String? feederId})>[
      for (var i = 0; i < directCount; i++)
        (direct: directEntrants[i], feederId: null),
      for (var j = 0; j < extra; j++)
        (direct: null, feederId: playInMatches[j].match.id),
    ];

    final mainMatches = _buildMainBracketFromSources(
      competitionId: competitionId,
      targetSize: targetSize,
      sources: sources,
      startRoundNumber: 2,
      idFactory: idFactory,
      now: now,
    );

    return [...playInMatches, ...mainMatches];
  }

  /// Option 3 for any non-power-of-two participant count >= 3:
  /// `lowerPow2` entrants play Round 1 normally; the top-scoring Round-1 winner
  /// faces the Extra challenger (directly if 1 extra, or after an Extra Qualifier
  /// mini-playoff if 2+ extras) in a Wildcard match before advancing.
  List<GeneratedMatch> _generateOddBestWinnerBracket({
    required String competitionId,
    required List<CompetitionParticipant> participants,
    required KnockoutBracketConfig config,
    required String Function() idFactory,
    required DateTime now,
  }) {
    final n = participants.length;
    final targetSize = lowerPowerOfTwo(n);
    if (targetSize < 4) {
      // With 3 participants, Round 1 (SF) winner faces the 3rd entrant in Final.
      return _generateOddPlayInBracket(
        competitionId: competitionId,
        participants: participants,
        config: config,
        idFactory: idFactory,
        now: now,
      );
    }

    final byId = {for (final p in participants) p.id: p};
    final extraLead = byId[config.extraParticipantId] ?? participants.last;
    final nonExtraSorted = participants
        .where((p) => p.id != extraLead.id)
        .toList()
      ..sort((a, b) => (a.seed ?? 999).compareTo(b.seed ?? 999));

    final pool = nonExtraSorted.take(targetSize).toList();
    final extras = [extraLead, ...nonExtraSorted.skip(targetSize)];

    final stages = _stagesForBracketSize(targetSize);
    final openingStage = stages.first;

    final openingMatches = <GeneratedMatch>[];
    final openingCount = targetSize ~/ 2;
    for (var i = 0; i < openingCount; i++) {
      final homeIdx = i;
      final awayIdx = targetSize - 1 - i;
      final mId = idFactory();
      openingMatches.add(
        GeneratedMatch(
          match: MatchRecord(
            id: mId,
            competitionId: competitionId,
            stage: openingStage,
            roundNumber: 1,
            matchLabel: _knockoutLabel(openingStage, i + 1),
            bracketSlot: i + 1,
            status: MatchStatus.scheduled,
            version: 1,
            createdAt: now,
            updatedAt: now,
          ),
          participants: [
            MatchParticipant(
              id: idFactory(),
              matchId: mId,
              competitionParticipantId: pool[homeIdx].id,
              slot: 1,
            ),
            MatchParticipant(
              id: idFactory(),
              matchId: mId,
              competitionParticipantId: pool[awayIdx].id,
              slot: 2,
            ),
          ],
        ),
      );
    }

    // Build the Extra challenger path when extraCount >= 2.
    final extraQualifierMatches = <GeneratedMatch>[];
    String? wildcardFeeder2Id;
    CompetitionParticipant? directExtra;
    var wildcardRound = 2;

    if (extras.length == 1) {
      directExtra = extras.single;
    } else {
      final miniTree = _buildExtraChallengerMatches(
        competitionId: competitionId,
        extras: extras,
        idFactory: idFactory,
        now: now,
      );
      extraQualifierMatches.addAll(miniTree);
      final finalQualifier = miniTree.last;
      wildcardFeeder2Id = finalQualifier.match.id;
      wildcardRound = finalQualifier.match.roundNumber + 1;
    }

    final openingShort = switch (openingStage) {
      MatchStage.roundOf16 => 'R16',
      MatchStage.quarterFinal => 'QF',
      MatchStage.semiFinal => 'SF',
      _ => openingStage.label,
    };

    final wildcardId = idFactory();
    final wildcard = GeneratedMatch(
      match: MatchRecord(
        id: wildcardId,
        competitionId: competitionId,
        stage: MatchStage.playIn,
        roundNumber: wildcardRound,
        matchLabel: 'Wildcard · Top $openingShort Scorer vs Extra',
        bracketSlot: extraQualifierMatches.length + 1,
        feederMatch2Id: wildcardFeeder2Id,
        status: MatchStatus.scheduled,
        notes: 'Wildcard · Best $openingShort winner faces extra challenger.',
        version: 1,
        createdAt: now,
        updatedAt: now,
      ),
      participants: [
        if (directExtra != null)
          MatchParticipant(
            id: idFactory(),
            matchId: wildcardId,
            competitionParticipantId: directExtra.id,
            slot: 2,
          ),
      ],
    );

    // Remaining main rounds after openingStage.
    final laterMatches = <GeneratedMatch>[];
    var prevRoundMatches = openingMatches;
    for (var sIdx = 1; sIdx < stages.length; sIdx++) {
      final stage = stages[sIdx];
      final roundNum = wildcardRound + sIdx;
      final matchCount = prevRoundMatches.length ~/ 2;
      final stageMatches = <GeneratedMatch>[];
      for (var mIdx = 0; mIdx < matchCount; mIdx++) {
        final matchId = idFactory();
        stageMatches.add(
          GeneratedMatch(
            match: MatchRecord(
              id: matchId,
              competitionId: competitionId,
              stage: stage,
              roundNumber: roundNum,
              matchLabel: _knockoutLabel(stage, mIdx + 1),
              bracketSlot: mIdx + 1,
              feederMatch1Id: prevRoundMatches[mIdx * 2].match.id,
              feederMatch2Id: prevRoundMatches[mIdx * 2 + 1].match.id,
              status: MatchStatus.scheduled,
              version: 1,
              createdAt: now,
              updatedAt: now,
            ),
            participants: const [],
          ),
        );
      }
      laterMatches.addAll(stageMatches);
      prevRoundMatches = stageMatches;
    }

    return [
      ...openingMatches,
      ...extraQualifierMatches,
      wildcard,
      ...laterMatches,
    ];
  }

  /// Generates a clean single-elimination sub-bracket (zero byes when possible)
  /// for 2+ extra challengers so their winner enters slot 2 of the Wildcard match.
  List<GeneratedMatch> _buildExtraChallengerMatches({
    required String competitionId,
    required List<CompetitionParticipant> extras,
    required String Function() idFactory,
    required DateTime now,
  }) {
    if (extras.length == 2) {
      final qId = idFactory();
      return [
        GeneratedMatch(
          match: MatchRecord(
            id: qId,
            competitionId: competitionId,
            stage: MatchStage.playIn,
            roundNumber: 1,
            matchLabel: 'Extra Qualifier',
            bracketSlot: 1,
            status: MatchStatus.scheduled,
            version: 1,
            createdAt: now,
            updatedAt: now,
          ),
          participants: [
            MatchParticipant(
              id: idFactory(),
              matchId: qId,
              competitionParticipantId: extras[0].id,
              slot: 1,
            ),
            MatchParticipant(
              id: idFactory(),
              matchId: qId,
              competitionParticipantId: extras[1].id,
              slot: 2,
            ),
          ],
        ),
      ];
    }

    if (extras.length == 3) {
      final p1Id = idFactory();
      final qId = idFactory();
      return [
        GeneratedMatch(
          match: MatchRecord(
            id: p1Id,
            competitionId: competitionId,
            stage: MatchStage.playIn,
            roundNumber: 1,
            matchLabel: 'Extra Play-In 1',
            bracketSlot: 1,
            status: MatchStatus.scheduled,
            version: 1,
            createdAt: now,
            updatedAt: now,
          ),
          participants: [
            MatchParticipant(
              id: idFactory(),
              matchId: p1Id,
              competitionParticipantId: extras[1].id,
              slot: 1,
            ),
            MatchParticipant(
              id: idFactory(),
              matchId: p1Id,
              competitionParticipantId: extras[2].id,
              slot: 2,
            ),
          ],
        ),
        GeneratedMatch(
          match: MatchRecord(
            id: qId,
            competitionId: competitionId,
            stage: MatchStage.playIn,
            roundNumber: 2,
            matchLabel: 'Extra Qualifier',
            bracketSlot: 1,
            feederMatch2Id: p1Id,
            status: MatchStatus.scheduled,
            version: 1,
            createdAt: now,
            updatedAt: now,
          ),
          participants: [
            MatchParticipant(
              id: idFactory(),
              matchId: qId,
              competitionParticipantId: extras[0].id,
              slot: 1,
            ),
          ],
        ),
      ];
    }

    // 4+ extra challengers: reduce to 1 challenger cleanly using sequential knockout pairs.
    var activeNodes = <({CompetitionParticipant? direct, String? feederId})>[
      for (final e in extras) (direct: e, feederId: null),
    ];
    final created = <GeneratedMatch>[];
    var roundNum = 1;
    var globalSlot = 1;
    while (activeNodes.length > 1) {
      final nextNodes = <({CompetitionParticipant? direct, String? feederId})>[];
      final pairCount = activeNodes.length ~/ 2;
      final hasOddBye = activeNodes.length.isOdd;
      if (hasOddBye) {
        nextNodes.add(activeNodes.first);
      }
      final offset = hasOddBye ? 1 : 0;
      for (var i = 0; i < pairCount; i++) {
        final left = activeNodes[offset + i];
        final right = activeNodes[activeNodes.length - 1 - i];
        final mId = idFactory();
        final isLastMatch = pairCount == 1 && nextNodes.isEmpty;
        final parts = <MatchParticipant>[
          if (left.direct != null)
            MatchParticipant(
              id: idFactory(),
              matchId: mId,
              competitionParticipantId: left.direct!.id,
              slot: 1,
            ),
          if (right.direct != null)
            MatchParticipant(
              id: idFactory(),
              matchId: mId,
              competitionParticipantId: right.direct!.id,
              slot: 2,
            ),
        ];
        final match = GeneratedMatch(
          match: MatchRecord(
            id: mId,
            competitionId: competitionId,
            stage: MatchStage.playIn,
            roundNumber: roundNum,
            matchLabel: isLastMatch
                ? 'Extra Qualifier'
                : 'Extra Play-In $globalSlot',
            bracketSlot: i + 1,
            feederMatch1Id: left.feederId,
            feederMatch2Id: right.feederId,
            status: MatchStatus.scheduled,
            version: 1,
            createdAt: now,
            updatedAt: now,
          ),
          participants: parts,
        );
        created.add(match);
        nextNodes.add((direct: null, feederId: mId));
        globalSlot++;
      }
      activeNodes = nextNodes;
      roundNum++;
    }
    return created;
  }

  List<GeneratedMatch> _buildMainBracketFromSources({
    required String competitionId,
    required int targetSize,
    required List<({CompetitionParticipant? direct, String? feederId})> sources,
    required int startRoundNumber,
    required String Function() idFactory,
    required DateTime now,
  }) {
    final stages = _stagesForBracketSize(targetSize);
    final pairIndices = _standardSeedPairs(targetSize);
    final matchesByStage = <MatchStage, List<GeneratedMatch>>{};

    for (var sIdx = 0; sIdx < stages.length; sIdx++) {
      final stage = stages[sIdx];
      final matchCount = targetSize >> (sIdx + 1);
      final stageMatches = <GeneratedMatch>[];

      for (var mIdx = 0; mIdx < matchCount; mIdx++) {
        final matchId = idFactory();
        String? feeder1;
        String? feeder2;
        final parts = <MatchParticipant>[];

        if (sIdx == 0) {
          final (idx1, idx2) = pairIndices[mIdx];
          final s1 = sources[idx1];
          final s2 = sources[idx2];
          feeder1 = s1.feederId;
          feeder2 = s2.feederId;
          if (s1.direct != null) {
            parts.add(
              MatchParticipant(
                id: idFactory(),
                matchId: matchId,
                competitionParticipantId: s1.direct!.id,
                slot: 1,
              ),
            );
          }
          if (s2.direct != null) {
            parts.add(
              MatchParticipant(
                id: idFactory(),
                matchId: matchId,
                competitionParticipantId: s2.direct!.id,
                slot: 2,
              ),
            );
          }
        } else {
          final prevMatches = matchesByStage[stages[sIdx - 1]]!;
          feeder1 = prevMatches[mIdx * 2].match.id;
          feeder2 = prevMatches[mIdx * 2 + 1].match.id;
        }

        stageMatches.add(
          GeneratedMatch(
            match: MatchRecord(
              id: matchId,
              competitionId: competitionId,
              stage: stage,
              roundNumber: startRoundNumber + sIdx,
              matchLabel: _knockoutLabel(stage, mIdx + 1),
              bracketSlot: mIdx + 1,
              feederMatch1Id: feeder1,
              feederMatch2Id: feeder2,
              status: MatchStatus.scheduled,
              version: 1,
              createdAt: now,
              updatedAt: now,
            ),
            participants: parts,
          ),
        );
      }

      matchesByStage[stage] = stageMatches;
    }

    return [
      for (final stage in stages) ...matchesByStage[stage]!,
    ];
  }

  List<(int, int)> _standardSeedPairs(int targetSize) {
    if (targetSize == 2) return const [(0, 1)];
    if (targetSize == 4) return const [(0, 3), (1, 2)];
    if (targetSize == 8) {
      return const [(0, 7), (3, 4), (1, 6), (2, 5)];
    }
    if (targetSize == 16) {
      return const [
        (0, 15),
        (7, 8),
        (3, 12),
        (4, 11),
        (1, 14),
        (6, 9),
        (2, 13),
        (5, 10),
      ];
    }
    return [
      for (var i = 0; i < targetSize ~/ 2; i++) (i, targetSize - 1 - i),
    ];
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
