import '../../domain/models/competition.dart';
import '../../domain/models/validation_result.dart';

/// Deterministic tie-break criteria supported by the Football module.
enum FootballTieBreaker {
  points('points'),
  goalDifference('goal_difference'),
  goalsScored('goals_scored'),
  wins('wins'),
  name('name');

  const FootballTieBreaker(this.value);
  final String value;

  static FootballTieBreaker fromValue(String value) {
    return FootballTieBreaker.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw DomainValidationException('Unknown football tie-breaker: $value'),
    );
  }
}

/// Configurable head-to-head scoring and ranking rules per competition.
class FootballScoringConfig implements ScoringConfig {
  const FootballScoringConfig({
    this.winPoints = 3,
    this.drawPoints = 1,
    this.lossPoints = 0,
    this.tieBreakers = defaultTieBreakers,
    this.customGameName,
    this.scoreUnit,
  });

  static const List<FootballTieBreaker> defaultTieBreakers = [
    FootballTieBreaker.points,
    FootballTieBreaker.goalDifference,
    FootballTieBreaker.goalsScored,
    FootballTieBreaker.wins,
    FootballTieBreaker.name,
  ];

  final double winPoints;
  final double drawPoints;
  final double lossPoints;
  final List<FootballTieBreaker> tieBreakers;
  final String? customGameName;
  final String? scoreUnit;

  factory FootballScoringConfig.fromJson(Map<String, dynamic> json) {
    final win = (json['winPoints'] as num?)?.toDouble() ?? 3;
    final draw = (json['drawPoints'] as num?)?.toDouble() ?? 1;
    final loss = (json['lossPoints'] as num?)?.toDouble() ?? 0;

    if (win < 0 || draw < 0 || loss < 0) {
      throw const DomainValidationException('Scoring points cannot be negative.');
    }

    final rawTieBreakers = json['tieBreakers'] as List<dynamic>?;
    final tieBreakers = rawTieBreakers == null || rawTieBreakers.isEmpty
        ? defaultTieBreakers
        : rawTieBreakers
            .map((e) => FootballTieBreaker.fromValue(e.toString()))
            .toList();

    final customName = json['customGameName']?.toString().trim();
    final unit = json['scoreUnit']?.toString().trim();

    return FootballScoringConfig(
      winPoints: win,
      drawPoints: draw,
      lossPoints: loss,
      tieBreakers: tieBreakers,
      customGameName:
          customName == null || customName.isEmpty ? null : customName,
      scoreUnit: unit == null || unit.isEmpty ? null : unit,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'winPoints': winPoints,
        'drawPoints': drawPoints,
        'lossPoints': lossPoints,
        'tieBreakers': tieBreakers.map((e) => e.value).toList(),
        if (customGameName != null) 'customGameName': customGameName,
        if (scoreUnit != null) 'scoreUnit': scoreUnit,
      };
}

/// Football (EA SPORTS FC 27) specific match result data.
class FootballMatchDetails {
  const FootballMatchDetails({
    required this.matchId,
    required this.side1Goals,
    required this.side2Goals,
    this.periodLabel,
    this.minuteMark,
    this.penaltiesSide1,
    this.penaltiesSide2,
    required this.updatedAt,
  });

  final String matchId;
  final int side1Goals;
  final int side2Goals;
  final String? periodLabel;
  final int? minuteMark;
  final int? penaltiesSide1;
  final int? penaltiesSide2;
  final DateTime updatedAt;

  FootballMatchDetails copyWith({
    int? side1Goals,
    int? side2Goals,
    String? periodLabel,
    int? minuteMark,
    int? penaltiesSide1,
    int? penaltiesSide2,
    DateTime? updatedAt,
  }) {
    return FootballMatchDetails(
      matchId: matchId,
      side1Goals: side1Goals ?? this.side1Goals,
      side2Goals: side2Goals ?? this.side2Goals,
      periodLabel: periodLabel ?? this.periodLabel,
      minuteMark: minuteMark ?? this.minuteMark,
      penaltiesSide1: penaltiesSide1 ?? this.penaltiesSide1,
      penaltiesSide2: penaltiesSide2 ?? this.penaltiesSide2,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
