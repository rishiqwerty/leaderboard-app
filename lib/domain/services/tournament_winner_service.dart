import '../../games/cricket/cricket_models.dart';
import '../../games/cricket/cricket_module.dart';
import '../games/game_module.dart';
import '../models/competition.dart';
import '../models/game_definition.dart';
import '../models/match_record.dart';
import '../models/standings.dart';

/// Resolved tournament champion details for Overview/Celebration UI.
class TournamentWinner {
  const TournamentWinner({
    required this.profile,
    required this.summaryLabel,
  });

  final ParticipantProfile profile;
  final String summaryLabel;
}

/// Pure-Dart helper to determine tournament completion and champion.
class TournamentWinnerService {
  const TournamentWinnerService();

  bool isCompetitionCompleted({
    required Competition competition,
    required List<MatchWithDetails<dynamic>> matches,
  }) {
    if (competition.isPointsTableOnly) {
      return competition.status == CompetitionStatus.completed;
    }

    final playable = matches
        .where((m) =>
            m.match.status != MatchStatus.cancelled &&
            m.match.status != MatchStatus.voided)
        .toList();
    if (playable.isEmpty) return false;

    if (competition.format == CompetitionFormat.league) {
      return playable.every((m) => m.match.status == MatchStatus.completed);
    }

    final finalMatch = playable
        .where((m) => m.match.stage == MatchStage.finalRound)
        .firstOrNull;
    return finalMatch != null &&
        finalMatch.match.status == MatchStatus.completed;
  }

  TournamentWinner? resolveWinner({
    required Competition competition,
    required List<ParticipantProfile> profiles,
    required List<StandingRow> standings,
    required List<MatchWithDetails<dynamic>> matches,
    required GameModule<dynamic> gameModule,
  }) {
    if (!isCompetitionCompleted(competition: competition, matches: matches)) {
      return null;
    }

    final profileById = {for (final p in profiles) p.participant.id: p};

    if (competition.isQuickMatch) {
      final completed = matches
          .where((m) =>
              m.match.status == MatchStatus.completed &&
              m.participants.length == 2 &&
              m.details != null)
          .firstOrNull;
      if (completed == null) return null;
      final res = gameModule.resolveMatch(
        competition: competition,
        match: completed.match,
        participants: completed.participants,
        details: completed.details,
      );
      final winnerId = res.winnerParticipantId;
      if (winnerId == null) return null;
      final profile = profileById[winnerId];
      if (profile == null) return null;
      final d = completed.details;
      final mp1 = completed.participants.firstWhere((p) => p.slot == 1);
      final mp2 = completed.participants.firstWhere((p) => p.slot == 2);
      final n1 = profileById[mp1.competitionParticipantId]
              ?.primaryDisplayName(isTeamGame: gameModule.isTeamGame) ??
          'Team 1';
      final n2 = profileById[mp2.competitionParticipantId]
              ?.primaryDisplayName(isTeamGame: gameModule.isTeamGame) ??
          'Team 2';
      final label = d is CricketMatchDetails
          ? CricketModule.describeMatchResult(
              details: d,
              team1Name: n1,
              team2Name: n2,
              isCompleted: true,
            )
          : 'Match Winner · ${gameModule.formatScoreSummary(d)}';
      return TournamentWinner(profile: profile, summaryLabel: label);
    }

    if (competition.isPointsTableOnly ||
        competition.format == CompetitionFormat.league) {
      if (standings.isEmpty) return null;
      final top = standings.first;
      final profile = profileById[top.competitionParticipantId];
      if (profile == null) return null;
      final ptsStr = top.points == top.points.roundToDouble()
          ? '${top.points.toInt()}'
          : top.points.toStringAsFixed(1);
      final label = competition.isPointsTableOnly
          ? 'Table Champion · $ptsStr ${gameModule.scoreUnitFor(competition).toLowerCase()}'
          : 'League Champion · $ptsStr pts';
      return TournamentWinner(
        profile: profile,
        summaryLabel: label,
      );
    }

    final finalBundle = matches
        .where((m) =>
            m.match.stage == MatchStage.finalRound &&
            m.match.status == MatchStatus.completed)
        .firstOrNull;
    if (finalBundle == null ||
        finalBundle.participants.length != 2 ||
        finalBundle.details == null) {
      return null;
    }

    final res = gameModule.resolveMatch(
      competition: competition,
      match: finalBundle.match,
      participants: finalBundle.participants,
      details: finalBundle.details,
    );
    final winnerId = res.winnerParticipantId;
    if (winnerId == null) return null;
    final profile = profileById[winnerId];
    if (profile == null) return null;

    final scoreText = gameModule.formatScoreSummary(finalBundle.details);
    return TournamentWinner(
      profile: profile,
      summaryLabel: 'Final Winner · $scoreText',
    );
  }
}
