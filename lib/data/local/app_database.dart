import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Games,
    Players,
    Competitions,
    CompetitionParticipants,
    Matches,
    MatchParticipants,
    FootballMatchDetailsTable,
    PointAdjustments,
    StandingsSnapshots,
    AppSettingsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens the persistent on-device SQLite database file.
  static Future<AppDatabase> openLocal() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'points_table.sqlite'));
    return AppDatabase(NativeDatabase.createInBackground(file));
  }

  /// Opens an isolated in-memory database for unit, persistence, and migration tests.
  factory AppDatabase.inMemory() => AppDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createIndexes();
          await _seedDefaultGames();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.alterTable(TableMigration(matches));
            await _createIndexes();
          }
          if (from < 3) {
            await m.addColumn(competitions, competitions.completedAt);
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          // Ensure built-in game catalogue stays present even after restore/migrations.
          await _seedDefaultGames();
        },
      );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_competitions_game_status '
      'ON competitions(game_id, status)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_comp_participants_comp '
      'ON competition_participants(competition_id, group_label)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_matches_comp_stage_round '
      'ON matches(competition_id, stage, round_number, status)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_matches_updated '
      'ON matches(updated_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_match_participants_cp '
      'ON match_participants(competition_participant_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_standings_comp_rank '
      'ON standings_snapshots(competition_id, rank)',
    );
  }

  Future<void> _seedDefaultGames() async {
    const seeds = [
      GamesCompanion(
        id: Value('football_fc27'),
        name: Value('Football (Digital)'),
        subtitle: Value('EA SPORTS FC 27 · Solo Control'),
        iconKey: Value('sports_soccer'),
        status: Value('active'),
        sortOrder: Value(1),
      ),
      GamesCompanion(
        id: Value('basketball'),
        name: Value('Basketball'),
        subtitle: Value('3v3 & 5v5 tables'),
        iconKey: Value('sports_basketball'),
        status: Value('coming_soon'),
        sortOrder: Value(2),
      ),
      GamesCompanion(
        id: Value('badminton'),
        name: Value('Badminton'),
        subtitle: Value('Singles & doubles'),
        iconKey: Value('sports_tennis'),
        status: Value('coming_soon'),
        sortOrder: Value(3),
      ),
      GamesCompanion(
        id: Value('cricket'),
        name: Value('Cricket'),
        subtitle: Value('Net run rate & box cricket cups'),
        iconKey: Value('sports_cricket'),
        status: Value('coming_soon'),
        sortOrder: Value(4),
      ),
    ];

    for (final entry in seeds) {
      await into(games).insert(entry, mode: InsertMode.insertOrIgnore);
    }
    // Keep legacy 'football_fc27' display label updated on existing installs.
    await (update(games)..where((t) => t.id.equals('football_fc27'))).write(
      const GamesCompanion(
        name: Value('Football (Digital)'),
        subtitle: Value('EA SPORTS FC 27 · Solo Control'),
      ),
    );
  }
}
