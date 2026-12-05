/// Stage within a competition.
enum MatchStage {
  league('league', 'League'),
  group('group', 'Group Stage'),
  playIn('play_in', 'Play-In'),
  roundOf16('round_of_16', 'Round of 16'),
  quarterFinal('quarter_final', 'Quarter-Finals'),
  semiFinal('semi_final', 'Semi-Finals'),
  finalRound('final', 'Final');

  const MatchStage(this.value, this.label);
  final String value;
  final String label;

  bool get isKnockout =>
      this == MatchStage.playIn ||
      this == MatchStage.roundOf16 ||
      this == MatchStage.quarterFinal ||
      this == MatchStage.semiFinal ||
      this == MatchStage.finalRound;

  static MatchStage fromValue(String value) {
    return MatchStage.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw ArgumentError.value(value, 'value', 'Unknown MatchStage'),
    );
  }
}

/// Lifecycle status of a match/session record.
enum MatchStatus {
  scheduled('scheduled'),
  inProgress('in_progress'),
  completed('completed'),
  cancelled('cancelled'),
  voided('voided');

  const MatchStatus(this.value);
  final String value;

  bool get countsTowardStandings => this == MatchStatus.completed;

  static MatchStatus fromValue(String value) {
    return MatchStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw ArgumentError.value(value, 'value', 'Unknown MatchStatus'),
    );
  }
}

/// Outcome for one participant slot in a completed match.
enum MatchOutcome {
  win('win', 'W'),
  draw('draw', 'D'),
  loss('loss', 'L');

  const MatchOutcome(this.value, this.shortLabel);
  final String value;
  final String shortLabel;

  static MatchOutcome fromValue(String value) {
    return MatchOutcome.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw ArgumentError.value(value, 'value', 'Unknown MatchOutcome'),
    );
  }
}

/// Game-agnostic match/session record. Contains zero game-specific score fields.
class MatchRecord {
  const MatchRecord({
    required this.id,
    required this.competitionId,
    required this.stage,
    required this.roundNumber,
    this.matchLabel,
    this.venueLabel,
    this.bracketSlot,
    this.feederMatch1Id,
    this.feederMatch2Id,
    required this.status,
    this.scheduledAt,
    this.playedAt,
    this.notes,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String competitionId;
  final MatchStage stage;
  final int roundNumber;
  final String? matchLabel;
  final String? venueLabel;
  final int? bracketSlot;
  final String? feederMatch1Id;
  final String? feederMatch2Id;
  final MatchStatus status;
  final DateTime? scheduledAt;
  final DateTime? playedAt;
  final String? notes;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Participant assignment and derived outcome for a specific [MatchRecord].
class MatchParticipant {
  const MatchParticipant({
    required this.id,
    required this.matchId,
    required this.competitionParticipantId,
    required this.slot,
    this.outcome,
    this.pointsAwarded,
  });

  final String id;
  final String matchId;
  final String competitionParticipantId;
  final int slot;
  final MatchOutcome? outcome;
  final double? pointsAwarded;
}
