import 'package:drift/drift.dart';

import '../../../domain/models/game_definition.dart';
import '../../../domain/repositories/game_repository.dart';
import '../app_database.dart';

class DriftGameRepository implements GameRepository {
  DriftGameRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<GameDefinition>> watchGames() {
    final query = _db.select(_db.games)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    return query.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<List<GameDefinition>> listGames() async {
    final query = _db.select(_db.games)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    final rows = await query.get();
    return rows.map(_mapRow).toList();
  }

  @override
  Future<GameDefinition?> findById(String id) async {
    final row = await (_db.select(_db.games)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  GameDefinition _mapRow(GameRow row) {
    return GameDefinition(
      id: row.id,
      name: row.name,
      subtitle: row.subtitle,
      iconKey: row.iconKey,
      status: GameAvailability.fromValue(row.status),
      sortOrder: row.sortOrder,
    );
  }
}
