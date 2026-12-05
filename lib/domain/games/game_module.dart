import '../models/competition.dart';
import '../models/game_definition.dart';
import '../models/match_record.dart';
import '../models/player.dart';
import '../models/standings.dart';

/// Result interpretation returned by a [GameModule] for one completed match.
class MatchResolution {
  const MatchResolution({
    required this.slotOutcomes,
    required this.slotPoints,
    this.winnerParticipantId,
  });

  /// Map of participant slot (e.g. 1, 2) -> outcome.
  final Map<int, MatchOutcome> slotOutcomes;

  /// Map of participant slot -> points awarded.
  final Map<int, double> slotPoints;

  /// Winning [CompetitionParticipant.id] if decisive (used for knockout advancement).
  final String? winnerParticipantId;
}

/// Complete match bundle passed into a [GameModule] for evaluation.
class MatchWithDetails<TDetails> {
  const MatchWithDetails({
    required this.match,
    required this.participants,
    required this.details,
  });

  final MatchRecord match;
  final List<MatchParticipant> participants;
  final TDetails details;
}

/// Participant joined with global [Player] profile for sorting/display tie-breaks.
class ParticipantProfile {
  const ParticipantProfile({
    required this.participant,
    required this.player,
  });

  final CompetitionParticipant participant;
  final Player player;

  /// Primary player name, always highlighted above any team/club alias.
  String get displayName => player.displayName;

  /// Optional team/club label assigned for this competition, or null if blank.
  String? get teamLabel {
    final trimmed = participant.displayAlias?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  /// Formatted label combining player name and team label for single-line summaries.
  String get fullDisplayName =>
      teamLabel == null ? displayName : '$displayName ($teamLabel)';
}

/// Explicit compile-time contract every game module implements.
abstract class GameModule<TDetails> {
  const GameModule();

  GameDefinition get definition;

  /// Default scoring configuration JSON for new competitions of this game.
  Map<String, dynamic> defaultScoringConfigJson();

  /// Creates an initial empty/zeroed game-specific detail object for a newly scheduled match.
  TDetails createDefaultDetails(String matchId, DateTime now);

  /// Validates and parses competition-level scoring configuration.
  ScoringConfig parseScoringConfig(Map<String, dynamic> json);

  /// Validates match participants and game-specific details before saving.
  /// Throws [DomainValidationException] on invalid inputs.
  void validateMatch({
    required Competition competition,
    required MatchRecord match,
    required List<MatchParticipant> participants,
    required TDetails details,
  });

  /// Interprets a match result into per-slot outcomes and points.
  MatchResolution resolveMatch({
    required Competition competition,
    required MatchRecord match,
    required List<MatchParticipant> participants,
    required TDetails details,
  });

  /// Deterministically computes standings from canonical completed matches and adjustments.
  List<StandingRow> computeStandings({
    required Competition competition,
    required List<ParticipantProfile> participants,
    required List<MatchWithDetails<TDetails>> completedMatches,
    required List<PointAdjustment> adjustments,
    required DateTime now,
  });

  /// Bridges dynamic registry lookups (`GameModule<dynamic>`) to strongly-typed [computeStandings].
  List<StandingRow> computeStandingsFromRaw({
    required Competition competition,
    required List<ParticipantProfile> participants,
    required List<MatchWithDetails<dynamic>> completedMatches,
    required List<PointAdjustment> adjustments,
    required DateTime now,
  }) {
    return computeStandings(
      competition: competition,
      participants: participants,
      completedMatches: [
        for (final m in completedMatches)
          MatchWithDetails<TDetails>(
            match: m.match,
            participants: m.participants,
            details: m.details as TDetails,
          ),
      ],
      adjustments: adjustments,
      now: now,
    );
  }

  /// Formats a concise scoreboard summary (e.g. "2 - 1").
  String formatScoreSummary(TDetails details);

  /// Returns `(winnerScore, margin)` for tie-breaking best knockout winners across matches
  /// (used for Best-Winner Playoff formats). Defaults to `(0, 0)`.
  (int score, int margin) winnerScoreAndMargin(dynamic details, int winnerSlot) =>
      (0, 0);
}

/// Static registry of built-in game modules (no dynamic plugin loader).
class GameRegistry {
  GameRegistry(Iterable<GameModule<dynamic>> modules)
      : _modules = {for (final m in modules) m.definition.id: m};

  final Map<String, GameModule<dynamic>> _modules;

  GameModule<dynamic>? findById(String gameId) => _modules[gameId];

  GameModule<dynamic> requireById(String gameId) {
    final module = _modules[gameId];
    if (module == null) {
      throw StateError('No GameModule registered for gameId "$gameId".');
    }
    return module;
  }

  List<GameModule<dynamic>> get all => List.unmodifiable(_modules.values);
}
