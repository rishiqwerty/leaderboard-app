import 'game_definition.dart';

/// Lifecycle status of a competition/tournament.
enum CompetitionStatus {
  draft('draft'),
  active('active'),
  completed('completed'),
  archived('archived');

  const CompetitionStatus(this.value);
  final String value;

  static CompetitionStatus fromValue(String value) {
    return CompetitionStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw ArgumentError.value(value, 'value', 'Unknown CompetitionStatus'),
    );
  }
}

/// Participation status within a competition.
enum ParticipantStatus {
  active('active'),
  withdrawn('withdrawn');

  const ParticipantStatus(this.value);
  final String value;

  static ParticipantStatus fromValue(String value) {
    return ParticipantStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw ArgumentError.value(value, 'value', 'Unknown ParticipantStatus'),
    );
  }
}

/// Game-agnostic scoring configuration interface serialized per competition.
abstract interface class ScoringConfig {
  Map<String, dynamic> toJson();
}

/// Shared competition entity belonging to one [gameId].
class Competition {
  const Competition({
    required this.id,
    required this.gameId,
    required this.name,
    required this.format,
    required this.status,
    this.qualificationCutoff,
    required this.scoringConfigJson,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String gameId;
  final String name;
  final CompetitionFormat format;
  final CompetitionStatus status;
  final int? qualificationCutoff;
  final Map<String, dynamic> scoringConfigJson;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Hours after completion before score edits lock. Defaults to 12; null means never lock.
  int? get scoreLockHours {
    if (!scoringConfigJson.containsKey('scoreLockHours')) return 12;
    final raw = scoringConfigJson['scoreLockHours'];
    return raw == null ? null : (raw as num).toInt();
  }

  bool isScoreLockedAt(DateTime now) {
    if (status != CompetitionStatus.completed || completedAt == null) {
      return false;
    }
    final hours = scoreLockHours;
    if (hours == null) return false;
    return now.isAfter(completedAt!.add(Duration(hours: hours)));
  }

  Competition copyWith({
    String? name,
    CompetitionFormat? format,
    CompetitionStatus? status,
    int? qualificationCutoff,
    bool clearQualificationCutoff = false,
    Map<String, dynamic>? scoringConfigJson,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    DateTime? updatedAt,
  }) {
    return Competition(
      id: id,
      gameId: gameId,
      name: name ?? this.name,
      format: format ?? this.format,
      status: status ?? this.status,
      qualificationCutoff:
          clearQualificationCutoff ? null : (qualificationCutoff ?? this.qualificationCutoff),
      scoringConfigJson: scoringConfigJson ?? this.scoringConfigJson,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Membership of a local [playerId] inside a [competitionId].
class CompetitionParticipant {
  const CompetitionParticipant({
    required this.id,
    required this.competitionId,
    required this.playerId,
    this.displayAlias,
    this.groupLabel,
    this.seed,
    required this.status,
    required this.joinedAt,
  });

  final String id;
  final String competitionId;
  final String playerId;

  /// Optional per-competition club/team label (e.g. FC 27 club or team alias).
  final String? displayAlias;
  final String? groupLabel;
  final int? seed;
  final ParticipantStatus status;
  final DateTime joinedAt;
}
