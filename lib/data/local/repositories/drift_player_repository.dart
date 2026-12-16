import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../domain/models/competition.dart';
import '../../../domain/models/game_definition.dart';
import '../../../domain/models/match_record.dart';
import '../../../domain/models/player.dart';
import '../../../domain/models/player_career_stats.dart';
import '../../../domain/models/validation_result.dart';
import '../../../domain/repositories/player_repository.dart';
import '../../../games/cricket/cricket_models.dart';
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

  @override
  Stream<List<PlayerCareerSummary>> watchPlayerCareerStats() {
    final triggerStream = _db
        .customSelect(
          'SELECT 1',
          readsFrom: {
            _db.players,
            _db.competitions,
            _db.competitionParticipants,
            _db.competitionSquadMembers,
            _db.matches,
            _db.matchParticipants,
            _db.matchGoalEvents,
            _db.footballMatchDetailsTable,
            _db.cricketMatchDetailsTable,
            _db.standingsSnapshots,
          },
        )
        .watch();

    return triggerStream.asyncMap((_) => _loadCareerSummaries());
  }

  Future<List<PlayerCareerSummary>> _loadCareerSummaries() async {
    final playerRows = await (_db.select(_db.players)
          ..orderBy([(t) => OrderingTerm.asc(t.displayName)]))
        .get();
    final players = playerRows.map(_mapRow).toList();
    if (players.isEmpty) return const [];

    final compRows = await (_db.select(_db.competitions)
          ..where((t) => t.status.isNotValue(CompetitionStatus.archived.value)))
        .get();
    final compById = <String, CompetitionRow>{
      for (final c in compRows) c.id: c,
    };

    final cpRows = await _db.select(_db.competitionParticipants).get();
    final squadRows = await _db.select(_db.competitionSquadMembers).get();
    final matchRows = await _db.select(_db.matches).get();
    final mpRows = await _db.select(_db.matchParticipants).get();
    final goalEventRows = await _db.select(_db.matchGoalEvents).get();
    final footballDetailRows =
        await _db.select(_db.footballMatchDetailsTable).get();
    final cricketDetailRows =
        await _db.select(_db.cricketMatchDetailsTable).get();
    final standingsRows = await _db.select(_db.standingsSnapshots).get();

    final playerIds = {for (final p in players) p.id};
    final squadByCp = <String, Set<String>>{};
    for (final sm in squadRows) {
      if (playerIds.contains(sm.playerId)) {
        squadByCp.putIfAbsent(sm.competitionParticipantId, () => {}).add(
              sm.playerId,
            );
      }
    }

    final cpById = <String, CompetitionParticipantRow>{
      for (final cp in cpRows) cp.id: cp,
    };

    Set<String> playersForCp(String cpId) {
      final squad = squadByCp[cpId];
      if (squad != null && squad.isNotEmpty) return squad;
      final cp = cpById[cpId];
      if (cp != null && playerIds.contains(cp.playerId)) {
        return {cp.playerId};
      }
      return const {};
    }

    final buckets = <String, Map<String, _MutableGameStat>>{
      for (final p in players) p.id: {},
    };
    _MutableGameStat statFor(String playerId, String gameId) {
      return buckets[playerId]!.putIfAbsent(
        gameId,
        () => _MutableGameStat(playerId, gameId),
      );
    }

    // 1. Track competition appearances per player & game.
    final compSeen = <String>{};
    for (final cp in cpRows) {
      final comp = compById[cp.competitionId];
      if (comp == null) continue;
      for (final pid in playersForCp(cp.id)) {
        final key = '$pid|${comp.gameId}|${comp.id}';
        if (compSeen.add(key)) {
          statFor(pid, comp.gameId).competitionsPlayed += 1;
        }
      }
    }

    // 2. Track match appearances, W/D/L, and 1v1 scores.
    final matchById = <String, MatchRow>{
      for (final m in matchRows) m.id: m,
    };
    final mpByMatch = <String, List<MatchParticipantRow>>{};
    for (final mp in mpRows) {
      mpByMatch.putIfAbsent(mp.matchId, () => []).add(mp);
    }
    final footballByMatch = <String, FootballMatchDetailRow>{
      for (final fd in footballDetailRows) fd.matchId: fd,
    };

    final matchesByComp = <String, List<MatchRow>>{};
    for (final m in matchRows) {
      if (!compById.containsKey(m.competitionId)) continue;
      matchesByComp.putIfAbsent(m.competitionId, () => []).add(m);
      if (m.status != MatchStatus.completed.value || m.notes == 'Bye') continue;

      final comp = compById[m.competitionId]!;
      final mps = mpByMatch[m.id] ?? const [];
      final fd = footballByMatch[m.id];

      for (final mp in mps) {
        final owners = playersForCp(mp.competitionParticipantId);
        final hasSquad = (squadByCp[mp.competitionParticipantId]?.isNotEmpty ??
            false);
        for (final pid in owners) {
          final st = statFor(pid, comp.gameId);
          st.matchesPlayed += 1;
          switch (mp.outcome) {
            case 'win':
              st.wins += 1;
            case 'draw':
              st.draws += 1;
            case 'loss':
              st.losses += 1;
          }
          // Credit 1v1 scored goals/points when not a team squad (squads log MatchGoalEvents).
          if (!hasSquad && fd != null) {
            st.goals += mp.slot == 1 ? fd.side1Goals : fd.side2Goals;
          }
        }
      }
    }

    // 3. Track team football goal & assist events per player.
    for (final ev in goalEventRows) {
      final comp = compById[ev.competitionId];
      if (comp == null || !playerIds.contains(ev.scorerPlayerId)) continue;
      final st = statFor(ev.scorerPlayerId, comp.gameId);
      st.goals += ev.goals;
      st.assists += ev.assists;
    }

    // 4. Track cricket batting & bowling events when recorded against players.
    for (final cd in cricketDetailRows) {
      final match = matchById[cd.matchId];
      if (match == null || match.status != MatchStatus.completed.value) continue;
      final comp = compById[match.competitionId];
      if (comp == null) continue;
      try {
        final raw = jsonDecode(cd.payloadJson);
        if (raw is! Map) continue;
        final details = CricketMatchDetails.fromJson(
          cd.matchId,
          Map<String, dynamic>.from(raw),
          updatedAt: DateTime.fromMillisecondsSinceEpoch(cd.updatedAt, isUtc: true),
        );
        for (final inn in [details.innings1, details.innings2]) {
          for (final batter in inn.batters) {
            final pid = batter.playerId;
            if (pid != null && playerIds.contains(pid)) {
              statFor(pid, comp.gameId).cricketRuns += batter.runs;
            }
          }
          for (final bowler in inn.bowlers) {
            final pid = bowler.playerId;
            if (pid != null && playerIds.contains(pid)) {
              statFor(pid, comp.gameId).cricketWickets += bowler.wickets;
            }
          }
        }
      } catch (_) {
        // Ignore malformed legacy payload.
      }
    }

    // 5. Track cumulative points & resolve completed competition title winners.
    final topStandingByComp = <String, StandingsSnapshotRow>{};
    for (final s in standingsRows) {
      final comp = compById[s.competitionId];
      if (comp == null) continue;
      final cfg = _safeJsonMap(comp.scoringConfigJson);
      final isQuickMatch = cfg['quickMatch'] == true;
      if (!isQuickMatch) {
        for (final pid in playersForCp(s.competitionParticipantId)) {
          statFor(pid, comp.gameId).totalPoints += s.points;
        }
      }
      if (s.rank == 1) {
        topStandingByComp[s.competitionId] = s;
      }
    }

    for (final comp in compRows) {
      final cfg = _safeJsonMap(comp.scoringConfigJson);
      final isQuickMatch = cfg['quickMatch'] == true;
      final isTableOnly = cfg['pointsTableOnly'] == true ||
          comp.gameId == 'card_games';
      final compMatches = matchesByComp[comp.id] ?? const <MatchRow>[];
      final playable = compMatches
          .where(
            (m) =>
                m.status != MatchStatus.cancelled.value &&
                m.status != MatchStatus.voided.value,
          )
          .toList();

      String? winnerCpId;
      if (isQuickMatch) {
        final doneMatch = playable
            .where((m) => m.status == MatchStatus.completed.value)
            .firstOrNull;
        if (doneMatch != null) {
          winnerCpId = (mpByMatch[doneMatch.id] ?? const [])
              .where((mp) => mp.outcome == MatchOutcome.win.value)
              .firstOrNull
              ?.competitionParticipantId;
        }
      } else if (isTableOnly) {
        if (comp.status == CompetitionStatus.completed.value) {
          winnerCpId = topStandingByComp[comp.id]?.competitionParticipantId;
        }
      } else if (comp.format == CompetitionFormat.league.value) {
        final allDone = playable.isNotEmpty &&
            playable.every((m) => m.status == MatchStatus.completed.value);
        if (allDone || comp.status == CompetitionStatus.completed.value) {
          winnerCpId = topStandingByComp[comp.id]?.competitionParticipantId;
        }
      } else {
        final finalMatch = playable
            .where(
              (m) =>
                  m.stage == MatchStage.finalRound.value &&
                  m.status == MatchStatus.completed.value,
            )
            .firstOrNull;
        if (finalMatch != null) {
          winnerCpId = (mpByMatch[finalMatch.id] ?? const [])
              .where((mp) => mp.outcome == MatchOutcome.win.value)
              .firstOrNull
              ?.competitionParticipantId;
        }
      }

      if (winnerCpId != null) {
        for (final pid in playersForCp(winnerCpId)) {
          statFor(pid, comp.gameId).titlesWon += 1;
        }
      }
    }

    return players.map((player) {
      final gameMap = buckets[player.id]!;
      final byGame = <String, PlayerGameStats>{
        for (final entry in gameMap.entries) entry.key: entry.value.build(),
      };
      final all = _MutableGameStat(player.id, 'all');
      for (final g in byGame.values) {
        all.competitionsPlayed += g.competitionsPlayed;
        all.titlesWon += g.titlesWon;
        all.matchesPlayed += g.matchesPlayed;
        all.wins += g.wins;
        all.draws += g.draws;
        all.losses += g.losses;
        all.goals += g.goals;
        all.assists += g.assists;
        all.cricketRuns += g.cricketRuns;
        all.cricketWickets += g.cricketWickets;
        all.totalPoints += g.totalPoints;
      }
      return PlayerCareerSummary(
        player: player,
        overall: all.build(),
        byGame: byGame,
      );
    }).toList();
  }

  Map<String, dynamic> _safeJsonMap(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : const {};
    } catch (_) {
      return const {};
    }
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

class _MutableGameStat {
  _MutableGameStat(this.playerId, this.gameId);

  final String playerId;
  final String gameId;
  int competitionsPlayed = 0;
  int titlesWon = 0;
  int matchesPlayed = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;
  int goals = 0;
  int assists = 0;
  int cricketRuns = 0;
  int cricketWickets = 0;
  double totalPoints = 0;

  PlayerGameStats build() => PlayerGameStats(
        playerId: playerId,
        gameId: gameId,
        competitionsPlayed: competitionsPlayed,
        titlesWon: titlesWon,
        matchesPlayed: matchesPlayed,
        wins: wins,
        draws: draws,
        losses: losses,
        goals: goals,
        assists: assists,
        cricketRuns: cricketRuns,
        cricketWickets: cricketWickets,
        totalPoints: totalPoints,
      );
}
