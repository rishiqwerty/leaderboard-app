import 'package:drift/drift.dart';

import '../../../domain/models/player.dart';
import '../../../domain/models/validation_result.dart';
import '../../../domain/repositories/player_repository.dart';
import '../app_database.dart';

class DriftPlayerRepository implements PlayerRepository {
  DriftPlayerRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Player>> watchPlayers({bool includeArchived = false}) {
    final query = _db.select(_db.players);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    query.orderBy([(t) => OrderingTerm.asc(t.displayName)]);
    return query.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<List<Player>> listPlayers({bool includeArchived = false}) async {
    final query = _db.select(_db.players);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    query.orderBy([(t) => OrderingTerm.asc(t.displayName)]);
    final rows = await query.get();
    return rows.map(_mapRow).toList();
  }

  @override
  Future<Player?> findById(String id) async {
    final row = await (_db.select(_db.players)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<void> savePlayer(Player player) async {
    final trimmed = player.displayName.trim();
    if (trimmed.isEmpty) {
      throw const DomainValidationException('Player name cannot be empty.');
    }

    final shortCode = player.shortCode.trim().isEmpty
        ? Player.deriveShortCode(trimmed)
        : player.shortCode.trim().toUpperCase();

    await _db.into(_db.players).insertOnConflictUpdate(
          PlayersCompanion(
            id: Value(player.id),
            displayName: Value(trimmed),
            shortCode: Value(shortCode),
            badgeColorKey: Value(player.badgeColorKey.value),
            avatarKey: Value(player.avatarKey),
            isArchived: Value(player.isArchived),
            createdAt: Value(player.createdAt.millisecondsSinceEpoch),
            updatedAt: Value(player.updatedAt.millisecondsSinceEpoch),
          ),
        );
  }

  @override
  Future<void> setArchived(String playerId, {required bool archived}) async {
    final count = await (_db.update(_db.players)
          ..where((t) => t.id.equals(playerId)))
        .write(
      PlayersCompanion(
        isArchived: Value(archived),
        updatedAt: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
      ),
    );
    if (count == 0) {
      throw DomainValidationException('Player "$playerId" not found.');
    }
  }

  @override
  Future<void> deletePlayerIfUnused(String playerId) async {
    final usageCount = await (_db.select(_db.competitionParticipants)
          ..where((t) => t.playerId.equals(playerId)))
        .get();
    if (usageCount.isNotEmpty) {
      throw const DomainValidationException(
        'Cannot delete a player who belongs to competitions. Archive them instead.',
        code: 'player_has_history',
      );
    }
    await (_db.delete(_db.players)..where((t) => t.id.equals(playerId))).go();
  }

  Player _mapRow(PlayerRow row) {
    return Player(
      id: row.id,
      displayName: row.displayName,
      shortCode: row.shortCode,
      badgeColorKey: BadgeColorKey.fromValue(row.badgeColorKey),
      avatarKey: row.avatarKey,
      isArchived: row.isArchived,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt, isUtc: true),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
    );
  }
}
