import '../models/player.dart';
import '../models/player_career_stats.dart';

abstract interface class PlayerRepository {
  Stream<List<Player>> watchPlayers({bool includeArchived = false});

  Stream<List<PlayerCareerSummary>> watchPlayerCareerStats();

  Future<List<Player>> listPlayers({bool includeArchived = false});

  Future<Player?> findById(String id);

  Future<void> savePlayer(Player player);

  Future<void> setArchived(String playerId, {required bool archived});

  /// Deletes a player only if they have zero competition participations;
  /// throws [DomainValidationException] if historical records depend on them.
  Future<void> deletePlayerIfUnused(String playerId);
}
