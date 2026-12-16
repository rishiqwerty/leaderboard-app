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
    CompetitionSquadMembers,
    Matches,
    MatchParticipants,
    MatchGoalEvents,
    FootballMatchDetailsTable,
    CricketMatchDetailsTable,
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
  int get schemaVersion => 6;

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
          }
          if (from < 3) {
            await m.addColumn(competitions, competitions.completedAt);
          }
          if (from < 4) {
            await m.createTable(competitionSquadMembers);
            await m.createTable(matchGoalEvents);
          }
          if (from < 5) {
            await m.addColumn(players, players.avatarKey);
          }
          if (from < 6) {
            await m.createTable(cricketMatchDetailsTable);
          }
          await _createIndexes();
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
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_squad_members_cp '
      'ON competition_squad_members(competition_participant_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_goal_events_comp_player '
      'ON match_goal_events(competition_id, scorer_player_id)',
    );
  }

  Future<void> _seedDefaultGames() async {
    const seeds = [
      GamesCompanion(
        id: Value('football_team'),
        name: Value('Football'),
        subtitle: Value('Team Squads · Goals & Assists'),
        iconKey: Value('sports_soccer'),
        status: Value('active'),
        sortOrder: Value(1),
      ),
      GamesCompanion(
        id: Value('football_fc27'),
        name: Value('Football (Digital)'),
        subtitle: Value('Console & Solo Control · 1v1'),
        iconKey: Value('sports_esports'),
        status: Value('active'),
        sortOrder: Value(2),
      ),
      GamesCompanion(
        id: Value('tekken'),
        name: Value('Fighting 1v1'),
        subtitle: Value('Arcade & Rounds · 1v1 Brackets'),
        iconKey: Value('sports_mma'),
        status: Value('active'),
        sortOrder: Value(3),
      ),
      GamesCompanion(
        id: Value('wwe'),
        name: Value('Wrestling 1v1'),
        subtitle: Value('Pro Wrestling · 1v1 & Brackets'),
        iconKey: Value('sports_kabaddi'),
        status: Value('active'),
        sortOrder: Value(4),
      ),
      GamesCompanion(
        id: Value('card_games'),
        name: Value('Card Games'),
        subtitle: Value('Poker, Rummy, UNO & TCG · Points Table'),
        iconKey: Value('playing_cards'),
        status: Value('active'),
        sortOrder: Value(5),
      ),
      GamesCompanion(
        id: Value('cricket'),
        name: Value('Cricket'),
        subtitle: Value('Quick Match, Overs, Scorecard & NRR Cups'),
        iconKey: Value('sports_cricket'),
        status: Value('active'),
        sortOrder: Value(6),
      ),
      GamesCompanion(
        id: Value('custom_1v1'),
        name: Value('Custom 1v1 Game'),
        subtitle: Value('Any Console, Arcade or Tabletop 1v1'),
        iconKey: Value('videogame_asset'),
        status: Value('active'),
        sortOrder: Value(7),
      ),
      GamesCompanion(
        id: Value('basketball'),
        name: Value('Basketball'),
        subtitle: Value('3v3 & 5v5 tables'),
        iconKey: Value('sports_basketball'),
        status: Value('coming_soon'),
        sortOrder: Value(8),
      ),
      GamesCompanion(
        id: Value('badminton'),
        name: Value('Badminton'),
        subtitle: Value('Singles & doubles'),
        iconKey: Value('sports_tennis'),
        status: Value('coming_soon'),
        sortOrder: Value(9),
      ),
    ];

    for (final entry in seeds) {
      await into(games).insert(entry, mode: InsertMode.insertOrIgnore);
    }
    // Keep catalogue labels & ordering synchronized across upgrades while preserving slugs.
    for (final entry in seeds) {
      await (update(games)..where((t) => t.id.equals(entry.id.value))).write(
        GamesCompanion(
          name: entry.name,
          subtitle: entry.subtitle,
          iconKey: entry.iconKey,
          status: entry.status,
          sortOrder: entry.sortOrder,
        ),
      );
    }
  }
}
