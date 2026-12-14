import '../games/game_module.dart';
import '../models/competition.dart';
import '../models/game_definition.dart';
import '../models/match_record.dart';
import '../models/standings.dart';
import '../models/validation_result.dart';
import 'schedule_generator.dart';

/// Desired slot assignments for a knockout match after progression reconciliation.
class KnockoutSlotUpdate {
  const KnockoutSlotUpdate({
    required this.matchId,
    required this.slot1ParticipantId,
    required this.slot2ParticipantId,
  });

  final String matchId;
  final String? slot1ParticipantId;
  final String? slot2ParticipantId;
}

/// Computes deterministic downstream knockout participant updates from canonical match results.
class KnockoutProgressionPlanner {
  const KnockoutProgressionPlanner();

  List<KnockoutSlotUpdate> planUpdates({
    required Competition competition,
    required List<MatchRecord> matches,
    required Map<String, List<MatchParticipant>> participantsByMatch,
    required Map<String, dynamic> detailsByMatch,
    required List<ParticipantProfile> competitionParticipants,
    required List<StandingRow> currentStandings,
    required GameModule<dynamic> gameModule,
  }) {
    final koConfig = KnockoutBracketConfig.fromCompetition(competition);
    final matchById = {for (final m in matches) m.id: m};
    final updates = <String, KnockoutSlotUpdate>{};

    // Helper to resolve winner of a completed match or automatic Round-1 Bye.
    String? winnerOf(MatchRecord? m) {
      if (m == null) return null;
      if (m.status == MatchStatus.cancelled && m.notes == 'Bye') {
        final parts = participantsByMatch[m.id] ?? const [];
        return parts.length == 1 ? parts.single.competitionParticipantId : null;
      }
      if (m.status != MatchStatus.completed) return null;
      final parts = participantsByMatch[m.id] ?? const [];
      final details = detailsByMatch[m.id];
      if (parts.length != 2 || details == null) return null;
      final res = gameModule.resolveMatch(
        competition: competition,
        match: m,
        participants: parts,
        details: details,
      );
      return res.winnerParticipantId;
    }

    // 1. Groups + Knockout: seed first knockout round once all group matches finish.
    if (competition.format == CompetitionFormat.groupsKnockout) {
      final groupMatches =
          matches.where((m) => m.stage == MatchStage.group).toList();
      final allGroupsDone = groupMatches.isNotEmpty &&
          groupMatches.every((m) =>
              m.status == MatchStatus.completed ||
              m.status == MatchStatus.cancelled ||
              m.status == MatchStatus.voided);

      final koMatches = matches.where((m) => m.stage.isKnockout).toList()
        ..sort((a, b) => a.roundNumber.compareTo(b.roundNumber));
      if (koMatches.isNotEmpty) {
        final firstRound = koMatches.first.roundNumber;
        final openingKo = koMatches
            .where((m) => m.roundNumber == firstRound)
            .toList()
          ..sort((a, b) => (a.bracketSlot ?? 0).compareTo(b.bracketSlot ?? 0));

        if (allGroupsDone) {
          final seededPairs = _seedFromGroupStandings(
            openingMatchCount: openingKo.length,
            profiles: competitionParticipants,
            standings: currentStandings,
          );
          for (var i = 0; i < openingKo.length && i < seededPairs.length; i++) {
            final m = openingKo[i];
            final (p1, p2) = seededPairs[i];
            _recordUpdateIfSafe(
              updates: updates,
              match: m,
              existingParts: participantsByMatch[m.id] ?? const [],
              slot1: p1,
              slot2: p2,
            );
          }
        }
      }
    }

    // 2. Option 3 ("Best Round-1 Winner vs Extra") for any non-power-of-two bracket.
    String? redirectedMatchId;
    MatchRecord? wildcardMatch;
    if (competition.format == CompetitionFormat.knockout &&
        koConfig.nineStrategy == KnockoutNineStrategy.bestWinnerVsExtra) {
      final r16 = matches
          .where((m) => m.stage == MatchStage.roundOf16 && m.roundNumber == 1)
          .toList()
        ..sort((a, b) => (a.bracketSlot ?? 0).compareTo(b.bracketSlot ?? 0));
      final qfs = matches
          .where((m) => m.stage == MatchStage.quarterFinal && m.roundNumber == 1)
          .toList()
        ..sort((a, b) => (a.bracketSlot ?? 0).compareTo(b.bracketSlot ?? 0));
      final sfs = matches
          .where((m) => m.stage == MatchStage.semiFinal && m.roundNumber == 1)
          .toList()
        ..sort((a, b) => (a.bracketSlot ?? 0).compareTo(b.bracketSlot ?? 0));
      final openingRound = r16.isNotEmpty
          ? r16
          : (qfs.isNotEmpty ? qfs : sfs);

      wildcardMatch = matches
              .where(
                (m) =>
                    m.stage == MatchStage.playIn &&
                    (m.matchLabel?.startsWith('Wildcard') == true ||
                        m.notes?.contains('Wildcard') == true),
              )
              .firstOrNull ??
          matches
              .where((m) => m.stage == MatchStage.playIn && m.roundNumber == 2)
              .firstOrNull;

      if (openingRound.isNotEmpty && wildcardMatch != null) {
        final existingWcParts = participantsByMatch[wildcardMatch.id] ?? const [];
        final slot2FromFeeder = wildcardMatch.feederMatch2Id != null
            ? winnerOf(matchById[wildcardMatch.feederMatch2Id])
            : koConfig.extraParticipantId ??
                existingWcParts
                    .where((p) => p.slot == 2)
                    .firstOrNull
                    ?.competitionParticipantId;

        final allOpeningCompleted =
            openingRound.every((m) => m.status == MatchStatus.completed);
        if (allOpeningCompleted) {
          MatchRecord? bestOpening;
          String? bestWinnerId;
          var bestScore = -1;
          var bestMargin = -999999;

          for (final m in openingRound) {
            final parts = participantsByMatch[m.id] ?? const [];
            final details = detailsByMatch[m.id];
            final wId = winnerOf(m);
            if (wId == null || details == null) continue;
            final winnerSlot = parts
                .firstWhere((p) => p.competitionParticipantId == wId)
                .slot;
            final (score, margin) =
                gameModule.winnerScoreAndMargin(details, winnerSlot);
            if (score > bestScore ||
                (score == bestScore && margin > bestMargin)) {
              bestScore = score;
              bestMargin = margin;
              bestOpening = m;
              bestWinnerId = wId;
            }
          }

          if (bestOpening != null && bestWinnerId != null) {
            redirectedMatchId = bestOpening.id;
            _recordUpdateIfSafe(
              updates: updates,
              match: wildcardMatch,
              existingParts: existingWcParts,
              slot1: bestWinnerId,
              slot2: slot2FromFeeder,
            );
          }
        } else {
          _recordUpdateIfSafe(
            updates: updates,
            match: wildcardMatch,
            existingParts: existingWcParts,
            slot1: null,
            slot2: slot2FromFeeder,
          );
        }
      }
    }

    // 3. Standard feeder progression (Play-In -> QF/SF, QF -> SF, SF -> Final).
    final orderedMatches = [...matches]
      ..sort((a, b) => a.roundNumber.compareTo(b.roundNumber));
    for (final m in orderedMatches) {
      if (m.id == wildcardMatch?.id) continue;
      if (m.feederMatch1Id == null && m.feederMatch2Id == null) continue;

      final existingParts = participantsByMatch[m.id] ?? const [];
      String? slot1 = existingParts
          .where((p) => p.slot == 1)
          .firstOrNull
          ?.competitionParticipantId;
      String? slot2 = existingParts
          .where((p) => p.slot == 2)
          .firstOrNull
          ?.competitionParticipantId;

      if (m.feederMatch1Id != null) {
        if (m.feederMatch1Id == redirectedMatchId && wildcardMatch != null) {
          slot1 = winnerOf(wildcardMatch);
        } else {
          slot1 = winnerOf(matchById[m.feederMatch1Id]);
        }
      }

      if (m.feederMatch2Id != null) {
        if (m.feederMatch2Id == redirectedMatchId && wildcardMatch != null) {
          slot2 = winnerOf(wildcardMatch);
        } else {
          slot2 = winnerOf(matchById[m.feederMatch2Id]);
        }
      }

      _recordUpdateIfSafe(
        updates: updates,
        match: m,
        existingParts: existingParts,
        slot1: slot1,
        slot2: slot2,
      );
    }

    return updates.values.toList();
  }

  List<(String?, String?)> _seedFromGroupStandings({
    required int openingMatchCount,
    required List<ParticipantProfile> profiles,
    required List<StandingRow> standings,
  }) {
    final profileByCpId = {for (final p in profiles) p.participant.id: p};
    final byGroup = <String, List<StandingRow>>{};
    for (final row in standings) {
      final group =
          profileByCpId[row.competitionParticipantId]?.participant.groupLabel ??
              'A';
      byGroup.putIfAbsent(group, () => []).add(row);
    }

    final groupKeys = byGroup.keys.toList()..sort();
    if (groupKeys.length >= 2) {
      final grpA = byGroup[groupKeys[0]] ?? const [];
      final grpB = byGroup[groupKeys[1]] ?? const [];
      if (openingMatchCount == 1 && grpA.isNotEmpty && grpB.isNotEmpty) {
        return [
          (grpA[0].competitionParticipantId, grpB[0].competitionParticipantId),
        ];
      }
      if (openingMatchCount == 2 && grpA.length >= 2 && grpB.length >= 2) {
        return [
          (grpA[0].competitionParticipantId, grpB[1].competitionParticipantId),
          (grpB[0].competitionParticipantId, grpA[1].competitionParticipantId),
        ];
      }
      if (openingMatchCount == 4 && grpA.length >= 4 && grpB.length >= 4) {
        return [
          (grpA[0].competitionParticipantId, grpB[3].competitionParticipantId),
          (grpB[1].competitionParticipantId, grpA[2].competitionParticipantId),
          (grpB[0].competitionParticipantId, grpA[3].competitionParticipantId),
          (grpA[1].competitionParticipantId, grpB[2].competitionParticipantId),
        ];
      }
    }

    // Fallback: top overall standings paired 1vN, 2vN-1.
    final needed = openingMatchCount * 2;
    final top = standings.take(needed).toList();
    return [
      for (var i = 0; i < openingMatchCount; i++)
        (
          i < top.length ? top[i].competitionParticipantId : null,
          (needed - 1 - i) < top.length
              ? top[needed - 1 - i].competitionParticipantId
              : null,
        ),
    ];
  }

  void _recordUpdateIfSafe({
    required Map<String, KnockoutSlotUpdate> updates,
    required MatchRecord match,
    required List<MatchParticipant> existingParts,
    required String? slot1,
    required String? slot2,
  }) {
    final current1 = existingParts
        .where((p) => p.slot == 1)
        .firstOrNull
        ?.competitionParticipantId;
    final current2 = existingParts
        .where((p) => p.slot == 2)
        .firstOrNull
        ?.competitionParticipantId;

    if (current1 == slot1 && current2 == slot2) return;

    if (match.status == MatchStatus.completed) {
      throw DomainValidationException(
        'Reset or void "${match.matchLabel ?? 'downstream knockout match'}" before changing an earlier round winner.',
        code: 'downstream_match_completed',
      );
    }

    updates[match.id] = KnockoutSlotUpdate(
      matchId: match.id,
      slot1ParticipantId: slot1,
      slot2ParticipantId: slot2,
    );
  }
}
