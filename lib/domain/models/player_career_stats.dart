import 'player.dart';

/// Aggregated statistics for a single player in one game category (or overall `'all'`).
class PlayerGameStats {
  const PlayerGameStats({
    required this.playerId,
    required this.gameId,
    this.competitionsPlayed = 0,
    this.titlesWon = 0,
    this.matchesPlayed = 0,
    this.wins = 0,
    this.draws = 0,
    this.losses = 0,
    this.goals = 0,
    this.assists = 0,
    this.cricketRuns = 0,
    this.cricketWickets = 0,
    this.totalPoints = 0,
  });

  factory PlayerGameStats.empty(String playerId, String gameId) =>
      PlayerGameStats(playerId: playerId, gameId: gameId);

  final String playerId;
  final String gameId;
  final int competitionsPlayed;
  final int titlesWon;
  final int matchesPlayed;
  final int wins;
  final int draws;
  final int losses;
  final int goals;
  final int assists;
  final int cricketRuns;
  final int cricketWickets;
  final double totalPoints;

  double get winRatePct =>
      matchesPlayed == 0 ? 0.0 : (wins / matchesPlayed) * 100.0;

  bool get hasAnyActivity =>
      competitionsPlayed > 0 ||
      matchesPlayed > 0 ||
      titlesWon > 0 ||
      goals > 0 ||
      cricketRuns > 0;
}

/// Complete cross-game career summary for a local [Player].
class PlayerCareerSummary {
  const PlayerCareerSummary({
    required this.player,
    required this.overall,
    required this.byGame,
  });

  final Player player;
  final PlayerGameStats overall;
  final Map<String, PlayerGameStats> byGame;

  PlayerGameStats statsFor(String gameId) => gameId == 'all'
      ? overall
      : (byGame[gameId] ?? PlayerGameStats.empty(player.id, gameId));
}
