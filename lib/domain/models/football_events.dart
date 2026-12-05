/// Squad membership linking a global [Player] to a team entry inside a competition.
class SquadMember {
  const SquadMember({
    required this.id,
    required this.competitionId,
    required this.competitionParticipantId,
    required this.playerId,
    this.roleLabel,
    required this.joinedAt,
  });

  final String id;
  final String competitionId;
  final String competitionParticipantId;
  final String playerId;
  final String? roleLabel;
  final DateTime joinedAt;
}

/// Optional per-player goal and assist tally logged for a team-football match.
class MatchGoalEvent {
  const MatchGoalEvent({
    required this.id,
    required this.matchId,
    required this.competitionId,
    required this.competitionParticipantId,
    required this.scorerPlayerId,
    this.goals = 0,
    this.assists = 0,
    required this.updatedAt,
  });

  final String id;
  final String matchId;
  final String competitionId;
  final String competitionParticipantId;
  final String scorerPlayerId;
  final int goals;
  final int assists;
  final DateTime updatedAt;
}

/// Aggregated player goal and assist totals computed from canonical completed matches.
class PlayerGoalStat {
  const PlayerGoalStat({
    required this.playerId,
    required this.competitionParticipantId,
    required this.goals,
    required this.assists,
  });

  final String playerId;
  final String competitionParticipantId;
  final int goals;
  final int assists;
}
