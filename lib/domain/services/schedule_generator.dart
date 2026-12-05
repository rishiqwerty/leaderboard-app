import '../models/competition.dart';
import '../models/game_definition.dart';
import '../models/match_record.dart';
import '../models/validation_result.dart';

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
  /// Uses [idFactory] to create stable UUIDs.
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
          competitionId: competition.id,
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
      list.add(null); // Bye slot for odd participant count.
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

      // Rotate clockwise keeping index 0 fixed.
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

    final cutoff = competition.qualificationCutoff ?? (participants.length >= 8 ? 4 : 4);
    final knockoutCount = cutoff >= 8 && participants.length >= 8 ? 8 : 4;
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
    required String competitionId,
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

    // Standard pairing (1 vs N, 2 vs N-1, ...) so top seeds meet late and byes go to top seeds.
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

          // Auto-advance bye winners from round 1 when a feeder has only 1 participant.
          if (sIdx == 1) {
            final f1 = prevMatches[mIdx * 2];
            final f2 = prevMatches[mIdx * 2 + 1];
            if (f1.participants.length == 1) {
              matchParticipants.add(
                MatchParticipant(
                  id: idFactory(),
                  matchId: matchId,
                  competitionParticipantId: f1.participants.first.competitionParticipantId,
                  slot: 1,
                ),
              );
            }
            if (f2.participants.length == 1) {
              matchParticipants.add(
                MatchParticipant(
                  id: idFactory(),
                  matchId: matchId,
                  competitionParticipantId: f2.participants.first.competitionParticipantId,
                  slot: 2,
                ),
              );
            }
          }
        }

        // Round 1 bye matches with only 1 participant don't need to be played; mark cancelled/bye.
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
      8 || 16 => const [
          MatchStage.quarterFinal,
          MatchStage.semiFinal,
          MatchStage.finalRound,
        ],
      _ => const [MatchStage.semiFinal, MatchStage.finalRound],
    };
  }

  String _knockoutLabel(MatchStage stage, int slot) {
    return switch (stage) {
      MatchStage.quarterFinal => 'QF $slot',
      MatchStage.semiFinal => 'SF $slot',
      MatchStage.finalRound => 'Final',
      _ => '${stage.label} $slot',
    };
  }
}
