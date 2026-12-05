import 'match_record.dart';

/// Auditable manual point adjustment applied to a participant in a competition.
class PointAdjustment {
  const PointAdjustment({
    required this.id,
    required this.competitionId,
    required this.competitionParticipantId,
    required this.pointsDelta,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final String competitionId;
  final String competitionParticipantId;
  final double pointsDelta;
  final String reason;
  final DateTime createdAt;
}

/// Canonical standing row produced by a [GameModule] and persisted as a rebuildable snapshot.
class StandingRow {
  const StandingRow({
    required this.competitionId,
    required this.competitionParticipantId,
    required this.rank,
    required this.played,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.points,
    required this.recentForm,
    required this.gameStats,
    required this.rebuiltAt,
  });

  final String competitionId;
  final String competitionParticipantId;
  final int rank;
  final int played;
  final int wins;
  final int draws;
  final int losses;
  final double points;
  final List<MatchOutcome> recentForm;

  /// Game-specific metrics (for Football: `gf`, `ga`, `gd`, `winPct`).
  final Map<String, num> gameStats;
  final DateTime rebuiltAt;
}
