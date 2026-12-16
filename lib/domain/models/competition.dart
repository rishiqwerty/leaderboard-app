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

/// Built-in predefined tournament crest logos bundled with the app.
class PredefinedTournamentLogo {
  const PredefinedTournamentLogo({
    required this.key,
    required this.label,
    required this.assetPath,
  });

  final String key;
  final String label;
  final String assetPath;

  static const List<PredefinedTournamentLogo> presets = [
    PredefinedTournamentLogo(
      key: 'trophy',
      label: 'Golden Cup',
      assetPath: 'assets/tournament_logos/trophy.webp',
    ),
    PredefinedTournamentLogo(
      key: 'shield',
      label: 'Varsity Shield',
      assetPath: 'assets/tournament_logos/shield.webp',
    ),
    PredefinedTournamentLogo(
      key: 'star',
      label: 'All-Star',
      assetPath: 'assets/tournament_logos/star.webp',
    ),
    PredefinedTournamentLogo(
      key: 'flame',
      label: 'Derby Flame',
      assetPath: 'assets/tournament_logos/flame.webp',
    ),
    PredefinedTournamentLogo(
      key: 'bolt',
      label: 'Blitz Cup',
      assetPath: 'assets/tournament_logos/bolt.webp',
    ),
  ];

  static PredefinedTournamentLogo? findByKey(String? key) {
    if (key == null || key.trim().isEmpty) return null;
    for (final preset in presets) {
      if (preset.key == key) return preset;
    }
    return null;
  }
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

  /// Optional predefined tournament logo key stored in [scoringConfigJson].
  String? get logoKey {
    final raw = scoringConfigJson['logoKey']?.toString().trim();
    return raw == null || raw.isEmpty ? null : raw;
  }

  /// Optional local file path for a user-uploaded custom tournament logo.
  String? get customLogoPath {
    final raw = scoringConfigJson['customLogoPath']?.toString().trim();
    return raw == null || raw.isEmpty ? null : raw;
  }

  /// Whether this tournament has either a custom logo file or predefined emblem.
  bool get hasLogo =>
      customLogoPath != null ||
      PredefinedTournamentLogo.findByKey(logoKey) != null;

  /// True for Points-Table-only tables (e.g. Card Games without 1v1 fixtures or knockout).
  bool get isPointsTableOnly =>
      scoringConfigJson['scoreMode'] == 'points_table' ||
      gameId == 'card_games';

  /// True when lower cumulative points wins (e.g. Rummy, Points UNO).
  bool get isLowestScoreWins => scoringConfigJson['lowestWins'] == true;

  /// True for standalone 1-match Cricket games created outside multi-team tournaments.
  bool get isQuickMatch => scoringConfigJson['isQuickMatch'] == true;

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

  /// Returns a copy with updated tournament logo fields inside [scoringConfigJson].
  Competition copyWithLogo({
    String? logoKey,
    String? customLogoPath,
    bool clearLogo = false,
    DateTime? updatedAt,
  }) {
    final nextConfig = Map<String, dynamic>.from(scoringConfigJson);
    if (clearLogo) {
      nextConfig.remove('logoKey');
      nextConfig.remove('customLogoPath');
    } else {
      if (customLogoPath != null && customLogoPath.trim().isNotEmpty) {
        nextConfig['customLogoPath'] = customLogoPath.trim();
        nextConfig.remove('logoKey');
      } else if (logoKey != null && logoKey.trim().isNotEmpty) {
        nextConfig['logoKey'] = logoKey.trim();
        nextConfig.remove('customLogoPath');
      }
    }
    return copyWith(
      scoringConfigJson: nextConfig,
      updatedAt: updatedAt,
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
