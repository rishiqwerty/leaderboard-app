import 'dart:convert';

import 'package:drift/drift.dart';

import '../../games/cricket/cricket_models.dart';
import '../../games/cricket/cricket_module.dart';
import '../../games/football/football_models.dart';
import '../../games/football/football_module.dart';
import 'app_database.dart';

/// Persistence adapter isolating game-specific match detail tables from shared [DriftMatchRepository].
abstract interface class LocalGameDetailsAdapter<TDetails> {
  String get gameId;

  Future<TDetails?> loadDetails(AppDatabase db, String matchId);

  Future<Map<String, TDetails>> loadDetailsForMatches(
    AppDatabase db,
    Iterable<String> matchIds,
  );

  Future<void> upsertDetails(AppDatabase db, String matchId, TDetails details);
}

class FootballLocalDetailsAdapter
    implements LocalGameDetailsAdapter<FootballMatchDetails> {
  const FootballLocalDetailsAdapter({
    this.gameId = FootballModule.gameSlug,
  });

  @override
  final String gameId;

  @override
  Future<FootballMatchDetails?> loadDetails(AppDatabase db, String matchId) async {
    final row = await (db.select(db.footballMatchDetailsTable)
          ..where((t) => t.matchId.equals(matchId)))
        .getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  @override
  Future<Map<String, FootballMatchDetails>> loadDetailsForMatches(
    AppDatabase db,
    Iterable<String> matchIds,
  ) async {
    final ids = matchIds.toList();
    if (ids.isEmpty) return const {};
    final rows = await (db.select(db.footballMatchDetailsTable)
          ..where((t) => t.matchId.isIn(ids)))
        .get();
    return {for (final r in rows) r.matchId: _fromRow(r)};
  }

  @override
  Future<void> upsertDetails(
    AppDatabase db,
    String matchId,
    FootballMatchDetails details,
  ) async {
    await db.into(db.footballMatchDetailsTable).insertOnConflictUpdate(
          FootballMatchDetailsTableCompanion(
            matchId: Value(matchId),
            side1Goals: Value(details.side1Goals),
            side2Goals: Value(details.side2Goals),
            periodLabel: Value(details.periodLabel),
            minuteMark: Value(details.minuteMark),
            penaltiesSide1: Value(details.penaltiesSide1),
            penaltiesSide2: Value(details.penaltiesSide2),
            updatedAt: Value(details.updatedAt.millisecondsSinceEpoch),
          ),
        );
  }

  FootballMatchDetails _fromRow(FootballMatchDetailRow row) {
    return FootballMatchDetails(
      matchId: row.matchId,
      side1Goals: row.side1Goals,
      side2Goals: row.side2Goals,
      periodLabel: row.periodLabel,
      minuteMark: row.minuteMark,
      penaltiesSide1: row.penaltiesSide1,
      penaltiesSide2: row.penaltiesSide2,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
    );
  }
}

class CricketLocalDetailsAdapter
    implements LocalGameDetailsAdapter<CricketMatchDetails> {
  const CricketLocalDetailsAdapter({
    this.gameId = CricketModule.gameSlug,
  });

  @override
  final String gameId;

  @override
  Future<CricketMatchDetails?> loadDetails(AppDatabase db, String matchId) async {
    final row = await (db.select(db.cricketMatchDetailsTable)
          ..where((t) => t.matchId.equals(matchId)))
        .getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  @override
  Future<Map<String, CricketMatchDetails>> loadDetailsForMatches(
    AppDatabase db,
    Iterable<String> matchIds,
  ) async {
    final ids = matchIds.toList();
    if (ids.isEmpty) return const {};
    final rows = await (db.select(db.cricketMatchDetailsTable)
          ..where((t) => t.matchId.isIn(ids)))
        .get();
    return {for (final r in rows) r.matchId: _fromRow(r)};
  }

  @override
  Future<void> upsertDetails(
    AppDatabase db,
    String matchId,
    CricketMatchDetails details,
  ) async {
    await db.into(db.cricketMatchDetailsTable).insertOnConflictUpdate(
          CricketMatchDetailsTableCompanion(
            matchId: Value(matchId),
            payloadJson: Value(jsonEncode(details.toJson())),
            updatedAt: Value(details.updatedAt.millisecondsSinceEpoch),
          ),
        );
  }

  CricketMatchDetails _fromRow(CricketMatchDetailRow row) {
    final decoded = jsonDecode(row.payloadJson) as Map<String, dynamic>;
    return CricketMatchDetails.fromJson(
      row.matchId,
      decoded,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
    );
  }
}

class LocalGameDetailsRegistry {
  LocalGameDetailsRegistry(Iterable<LocalGameDetailsAdapter<dynamic>> adapters)
      : _adapters = {for (final a in adapters) a.gameId: a};

  final Map<String, LocalGameDetailsAdapter<dynamic>> _adapters;

  LocalGameDetailsAdapter<dynamic> requireByGameId(String gameId) {
    final adapter = _adapters[gameId];
    if (adapter == null) {
      throw StateError('No LocalGameDetailsAdapter registered for "$gameId".');
    }
    return adapter;
  }
}
