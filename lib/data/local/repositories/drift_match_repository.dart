import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:uuid/uuid.dart';

import '../../../domain/games/game_module.dart';
import '../../../domain/models/competition.dart';
import '../../../domain/models/football_events.dart';
import '../../../domain/models/game_definition.dart';
import '../../../domain/models/match_record.dart';
import '../../../domain/models/player.dart';
import '../../../domain/models/standings.dart';
import '../../../domain/models/validation_result.dart';
import '../../../domain/repositories/match_repository.dart';
import '../../../domain/services/knockout_progression_planner.dart';
import '../../../domain/services/tournament_winner_service.dart';
import '../../../games/football/football_models.dart';
import '../app_database.dart';
import '../game_details_adapter.dart';

DateTime _defaultUtcClock() => DateTime.now().toUtc();

class DriftMatchRepository implements MatchRepository {
  DriftMatchRepository(
    this._db,
    this._detailsRegistry, [
    this._progressionPlanner = const KnockoutProgressionPlanner(),
    this._winnerService = const TournamentWinnerService(),
    this._clock = _defaultUtcClock,
  ]);

  final AppDatabase _db;
  final LocalGameDetailsRegistry _detailsRegistry;
  final KnockoutProgressionPlanner _progressionPlanner;
  final TournamentWinnerService _winnerService;
  final DateTime Function() _clock;
  static const _uuid = Uuid();

  @override
  Stream<List<MatchRecord>> watchCompetitionMatches(String competitionId) {
    final query = _db.select(_db.matches)
      ..where((t) => t.competitionId.equals(competitionId))
      ..orderBy([
        (t) => OrderingTerm.asc(t.roundNumber),
        (t) => OrderingTerm.asc(t.bracketSlot),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);
    return query.watch().map((rows) => rows.map(_mapMatch).toList());
  }

  @override
  Stream<List<MatchWithDetails<dynamic>>> watchCompetitionMatchBundles(
    String competitionId,
  ) {
    return watchCompetitionMatches(competitionId).asyncMap((matches) async {
      if (matches.isEmpty) return const [];
      final comp = await _requireCompetition(competitionId);
      return _hydrateMatchBundles(comp.gameId, matches);
    });
  }

  @override
  Stream<List<MatchWithDetails<dynamic>>> watchRecentMatchBundles({
    int limit = 5,
  }) {
    final query = _db.select(_db.matches)
      ..where(
        (t) =>
            t.status.equals(MatchStatus.inProgress.value) |
            t.status.equals(MatchStatus.completed.value),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
      ..limit(limit);
    return query.watch().asyncMap((rows) async {
      if (rows.isEmpty) return const [];
      final matches = rows.map(_mapMatch).toList();
      final compIds = matches.map((m) => m.competitionId).toSet().toList();
      final comps = await (_db.select(_db.competitions)
            ..where((t) => t.id.isIn(compIds)))
          .get();
      final gameByComp = {for (final c in comps) c.id: c.gameId};

      final result = <MatchWithDetails<dynamic>>[];
      for (final match in matches) {
        final gameId = gameByComp[match.competitionId];
        if (gameId == null) continue;
        final hydrated = await _hydrateMatchBundles(gameId, [match]);
        if (hydrated.isNotEmpty) result.add(hydrated.first);
      }
      return result;
    });
  }

  Future<List<MatchWithDetails<dynamic>>> _hydrateMatchBundles(
    String gameId,
    List<MatchRecord> matches,
  ) async {
    final ids = matches.map((m) => m.id).toList();
    final mpRows = await (_db.select(_db.matchParticipants)
          ..where((t) => t.matchId.isIn(ids))
          ..orderBy([(t) => OrderingTerm.asc(t.slot)]))
        .get();
    final mpMap = <String, List<MatchParticipant>>{};
    for (final r in mpRows) {
      mpMap.putIfAbsent(r.matchId, () => []).add(_mapMatchParticipant(r));
    }
    final adapter = _detailsRegistry.requireByGameId(gameId);
    final detailsMap = await adapter.loadDetailsForMatches(_db, ids);
    return [
      for (final m in matches)
        MatchWithDetails<dynamic>(
          match: m,
          participants: mpMap[m.id] ?? const [],
          details: detailsMap[m.id],
        ),
    ];
  }

  @override
  Future<List<MatchRecord>> listCompetitionMatches(String competitionId) async {
    final query = _db.select(_db.matches)
      ..where((t) => t.competitionId.equals(competitionId))
      ..orderBy([
        (t) => OrderingTerm.asc(t.roundNumber),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);
    final rows = await query.get();
    return rows.map(_mapMatch).toList();
  }

  @override
  Future<List<MatchRecord>> listRecentMatches({int limit = 5}) async {
    final query = _db.select(_db.matches)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
      ..limit(limit);
    final rows = await query.get();
    return rows.map(_mapMatch).toList();
  }

  @override
  Future<MatchRecord?> findMatchById(String matchId) async {
    final row = await (_db.select(_db.matches)..where((t) => t.id.equals(matchId)))
        .getSingleOrNull();
    return row == null ? null : _mapMatch(row);
  }

  @override
  Future<List<MatchParticipant>> listMatchParticipants(String matchId) async {
    final rows = await (_db.select(_db.matchParticipants)
          ..where((t) => t.matchId.equals(matchId))
          ..orderBy([(t) => OrderingTerm.asc(t.slot)]))
        .get();
    return rows.map(_mapMatchParticipant).toList();
  }

  @override
  Stream<List<MatchGoalEvent>> watchMatchGoalEvents(String matchId) {
    final query = _db.select(_db.matchGoalEvents)
      ..where((t) => t.matchId.equals(matchId));
    return query.watch().map((rows) => rows.map(_mapGoalEvent).toList());
  }

  @override
  Stream<List<PlayerGoalStat>> watchCompetitionPlayerGoalStats(
    String competitionId,
  ) {
    final query = _db.select(_db.matchGoalEvents).join([
      innerJoin(
        _db.matches,
        _db.matches.id.equalsExp(_db.matchGoalEvents.matchId),
      ),
    ])
      ..where(
        _db.matchGoalEvents.competitionId.equals(competitionId) &
            _db.matches.status.equals(MatchStatus.completed.value),
      );
    return query.watch().map((rows) {
      final grouped = <String, _PlayerGoalAccumulator>{};
      for (final row in rows) {
        final ev = row.readTable(_db.matchGoalEvents);
        if (ev.goals == 0 && ev.assists == 0) continue;
        final acc = grouped.putIfAbsent(
          ev.scorerPlayerId,
          () => _PlayerGoalAccumulator(
            playerId: ev.scorerPlayerId,
            competitionParticipantId: ev.competitionParticipantId,
          ),
        );
        acc.goals += ev.goals;
        acc.assists += ev.assists;
      }
      final list = grouped.values
          .map(
            (a) => PlayerGoalStat(
              playerId: a.playerId,
              competitionParticipantId: a.competitionParticipantId,
              goals: a.goals,
              assists: a.assists,
            ),
          )
          .toList()
        ..sort((a, b) {
          final gCmp = b.goals.compareTo(a.goals);
          if (gCmp != 0) return gCmp;
          final aCmp = b.assists.compareTo(a.assists);
          if (aCmp != 0) return aCmp;
          return a.playerId.compareTo(b.playerId);
        });
      return list;
    });
  }

  @override
  Future<void> saveMatchWithDetails<TDetails>({
    required MatchRecord match,
    required List<MatchParticipant> participants,
    required TDetails details,
    required GameModule<TDetails> gameModule,
    List<MatchGoalEvent>? goalEvents,
    int? expectedVersion,
  }) async {
    await _db.transaction(() async {
      final comp = await _requireCompetition(match.competitionId);
      if (comp.isScoreLockedAt(_clock())) {
        throw DomainValidationException(
          'Scores are locked ${comp.scoreLockHours}h after tournament completion.',
          code: 'tournament_score_locked',
        );
      }
      gameModule.validateMatch(
        competition: comp,
        match: match,
        participants: participants,
        details: details,
      );

      final compParticipantIds = (await (_db.select(_db.competitionParticipants)
                ..where((t) => t.competitionId.equals(comp.id)))
              .get())
          .map((r) => r.id)
          .toSet();
      for (final p in participants) {
        if (!compParticipantIds.contains(p.competitionParticipantId)) {
          throw DomainValidationException(
            'Participant ${p.competitionParticipantId} does not belong to competition ${comp.id}.',
            code: 'invalid_competition_participant',
          );
        }
      }

      final existing = await (_db.select(_db.matches)
            ..where((t) => t.id.equals(match.id)))
          .getSingleOrNull();

      if (expectedVersion != null &&
          existing != null &&
          existing.version != expectedVersion) {
        throw ConcurrencyException(
          'Match ${match.id} was modified (expected v$expectedVersion, found v${existing.version}).',
        );
      }

      final nextVersion = existing == null ? match.version : existing.version + 1;
      final resolution = match.status == MatchStatus.completed
          ? gameModule.resolveMatch(
              competition: comp,
              match: match,
              participants: participants,
              details: details,
            )
          : null;

      await _db.into(_db.matches).insertOnConflictUpdate(
            MatchesCompanion(
              id: Value(match.id),
              competitionId: Value(match.competitionId),
              stage: Value(match.stage.value),
              roundNumber: Value(match.roundNumber),
              matchLabel: Value(match.matchLabel),
              venueLabel: Value(match.venueLabel),
              bracketSlot: Value(match.bracketSlot),
              feederMatch1Id: Value(match.feederMatch1Id),
              feederMatch2Id: Value(match.feederMatch2Id),
              status: Value(match.status.value),
              scheduledAt: Value(match.scheduledAt?.millisecondsSinceEpoch),
              playedAt: Value(match.playedAt?.millisecondsSinceEpoch),
              notes: Value(match.notes),
              version: Value(nextVersion),
              createdAt: Value(
                existing?.createdAt ?? match.createdAt.millisecondsSinceEpoch,
              ),
              updatedAt: Value(match.updatedAt.millisecondsSinceEpoch),
            ),
          );

      await (_db.delete(_db.matchParticipants)
            ..where((t) => t.matchId.equals(match.id)))
          .go();

      for (final p in participants) {
        await _db.into(_db.matchParticipants).insert(
              MatchParticipantsCompanion(
                id: Value(p.id),
                matchId: Value(match.id),
                competitionParticipantId: Value(p.competitionParticipantId),
                slot: Value(p.slot),
                outcome: Value(resolution?.slotOutcomes[p.slot]?.value),
                pointsAwarded: Value(resolution?.slotPoints[p.slot]),
              ),
            );
      }

      final adapter = _detailsRegistry.requireByGameId(comp.gameId)
          as LocalGameDetailsAdapter<TDetails>;
      await adapter.upsertDetails(_db, match.id, details);

      if (goalEvents != null) {
        _validateGoalEvents(
          participants: participants,
          details: details,
          goalEvents: goalEvents,
        );
        await (_db.delete(_db.matchGoalEvents)
              ..where((t) => t.matchId.equals(match.id)))
            .go();
        for (final ev in goalEvents) {
          if (ev.goals == 0 && ev.assists == 0) continue;
          await _db.into(_db.matchGoalEvents).insert(
                MatchGoalEventsCompanion(
                  id: Value(ev.id),
                  matchId: Value(match.id),
                  competitionId: Value(comp.id),
                  competitionParticipantId: Value(ev.competitionParticipantId),
                  scorerPlayerId: Value(ev.scorerPlayerId),
                  goals: Value(ev.goals),
                  assists: Value(ev.assists),
                  updatedAt: Value(ev.updatedAt.millisecondsSinceEpoch),
                ),
              );
        }
      }

      await _rebuildStandingsInTx(comp: comp, gameModule: gameModule);
    });
  }

  @override
  Future<void> transitionMatchStatus<TDetails>({
    required String matchId,
    required MatchStatus nextStatus,
    required GameModule<TDetails> gameModule,
    String? notes,
  }) async {
    await _db.transaction(() async {
      final existing = await (_db.select(_db.matches)
            ..where((t) => t.id.equals(matchId)))
          .getSingleOrNull();
      if (existing == null) {
        throw DomainValidationException('Match "$matchId" not found.');
      }

      final comp = await _requireCompetition(existing.competitionId);
      if (comp.isScoreLockedAt(_clock())) {
        throw DomainValidationException(
          'Scores are locked ${comp.scoreLockHours}h after tournament completion.',
          code: 'tournament_score_locked',
        );
      }
      final participants = await listMatchParticipants(matchId);
      final adapter = _detailsRegistry.requireByGameId(comp.gameId)
          as LocalGameDetailsAdapter<TDetails>;
      final details = await adapter.loadDetails(_db, matchId);

      final now = DateTime.now().toUtc();
      final updatedMatch = MatchRecord(
        id: existing.id,
        competitionId: existing.competitionId,
        stage: MatchStage.fromValue(existing.stage),
        roundNumber: existing.roundNumber,
        matchLabel: existing.matchLabel,
        venueLabel: existing.venueLabel,
        bracketSlot: existing.bracketSlot,
        feederMatch1Id: existing.feederMatch1Id,
        feederMatch2Id: existing.feederMatch2Id,
        status: nextStatus,
        scheduledAt: existing.scheduledAt == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(existing.scheduledAt!, isUtc: true),
        playedAt: nextStatus == MatchStatus.completed
            ? (existing.playedAt == null
                ? now
                : DateTime.fromMillisecondsSinceEpoch(existing.playedAt!, isUtc: true))
            : null,
        notes: notes ?? existing.notes,
        version: existing.version + 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(existing.createdAt, isUtc: true),
        updatedAt: now,
      );

      MatchResolution? resolution;
      if (nextStatus == MatchStatus.completed) {
        if (details == null) {
          throw const DomainValidationException(
            'Cannot mark match completed without recorded details.',
          );
        }
        resolution = gameModule.resolveMatch(
          competition: comp,
          match: updatedMatch,
          participants: participants,
          details: details,
        );
      }

      await (_db.update(_db.matches)..where((t) => t.id.equals(matchId))).write(
        MatchesCompanion(
          status: Value(nextStatus.value),
          playedAt: Value(updatedMatch.playedAt?.millisecondsSinceEpoch),
          notes: Value(updatedMatch.notes),
          version: Value(updatedMatch.version),
          updatedAt: Value(now.millisecondsSinceEpoch),
        ),
      );

      for (final p in participants) {
        await (_db.update(_db.matchParticipants)
              ..where((t) => t.id.equals(p.id)))
            .write(
          MatchParticipantsCompanion(
            outcome: Value(resolution?.slotOutcomes[p.slot]?.value),
            pointsAwarded: Value(resolution?.slotPoints[p.slot]),
          ),
        );
      }

      await _rebuildStandingsInTx(comp: comp, gameModule: gameModule);
    });
  }

  @override
  Future<void> rebuildCompetitionStandings<TDetails>({
    required String competitionId,
    required GameModule<TDetails> gameModule,
  }) async {
    await _db.transaction(() async {
      final comp = await _requireCompetition(competitionId);
      await _rebuildStandingsInTx(comp: comp, gameModule: gameModule);
    });
  }

  Future<void> _rebuildStandingsInTx<TDetails>({
    required Competition comp,
    required GameModule<TDetails> gameModule,
  }) async {
    final participantRows = await (_db.select(_db.competitionParticipants).join([
      innerJoin(
        _db.players,
        _db.players.id.equalsExp(_db.competitionParticipants.playerId),
      ),
    ])
          ..where(_db.competitionParticipants.competitionId.equals(comp.id)))
        .get();

    final profiles = participantRows.map((row) {
      final cp = row.readTable(_db.competitionParticipants);
      final p = row.readTable(_db.players);
      return ParticipantProfile(
        participant: CompetitionParticipant(
          id: cp.id,
          competitionId: cp.competitionId,
          playerId: cp.playerId,
          displayAlias: cp.displayAlias,
          groupLabel: cp.groupLabel,
          seed: cp.seed,
          status: ParticipantStatus.fromValue(cp.status),
          joinedAt: DateTime.fromMillisecondsSinceEpoch(cp.joinedAt, isUtc: true),
        ),
        player: Player(
          id: p.id,
          displayName: p.displayName,
          shortCode: p.shortCode,
          badgeColorKey: BadgeColorKey.fromValue(p.badgeColorKey),
          avatarKey: p.avatarKey,
          isArchived: p.isArchived,
          createdAt: DateTime.fromMillisecondsSinceEpoch(p.createdAt, isUtc: true),
          updatedAt: DateTime.fromMillisecondsSinceEpoch(p.updatedAt, isUtc: true),
        ),
      );
    }).toList();

    final completedMatchRows = await (_db.select(_db.matches)
          ..where(
            (t) =>
                t.competitionId.equals(comp.id) &
                t.status.equals(MatchStatus.completed.value),
          ))
        .get();

    final matchIds = completedMatchRows.map((m) => m.id).toList();
    final participantMap = <String, List<MatchParticipant>>{};
    if (matchIds.isNotEmpty) {
      final mpRows = await (_db.select(_db.matchParticipants)
            ..where((t) => t.matchId.isIn(matchIds)))
          .get();
      for (final r in mpRows) {
        participantMap.putIfAbsent(r.matchId, () => []).add(_mapMatchParticipant(r));
      }
    }

    final adapter = _detailsRegistry.requireByGameId(comp.gameId)
        as LocalGameDetailsAdapter<TDetails>;
    final detailsMap = await adapter.loadDetailsForMatches(_db, matchIds);

    final bundles = <MatchWithDetails<dynamic>>[];
    for (final row in completedMatchRows) {
      final details = detailsMap[row.id];
      if (details == null) continue;
      bundles.add(
        MatchWithDetails<dynamic>(
          match: _mapMatch(row),
          participants: participantMap[row.id] ?? const [],
          details: details,
        ),
      );
    }

    final adjustmentRows = await (_db.select(_db.pointAdjustments)
          ..where((t) => t.competitionId.equals(comp.id)))
        .get();
    final adjustments = adjustmentRows
        .map(
          (r) => PointAdjustment(
            id: r.id,
            competitionId: r.competitionId,
            competitionParticipantId: r.competitionParticipantId,
            pointsDelta: r.pointsDelta,
            reason: r.reason,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt, isUtc: true),
          ),
        )
        .toList();

    final now = DateTime.now().toUtc();
    final standings = gameModule.computeStandingsFromRaw(
      competition: comp,
      participants: profiles,
      completedMatches: bundles,
      adjustments: adjustments,
      now: now,
    );

    await (_db.delete(_db.standingsSnapshots)
          ..where((t) => t.competitionId.equals(comp.id)))
        .go();

    for (final row in standings) {
      await _db.into(_db.standingsSnapshots).insert(
            StandingsSnapshotsCompanion(
              competitionId: Value(row.competitionId),
              competitionParticipantId: Value(row.competitionParticipantId),
              rank: Value(row.rank),
              played: Value(row.played),
              wins: Value(row.wins),
              draws: Value(row.draws),
              losses: Value(row.losses),
              points: Value(row.points),
              recentFormJson: Value(
                jsonEncode(row.recentForm.map((e) => e.value).toList()),
              ),
              gameStatsJson: Value(jsonEncode(row.gameStats)),
              rebuiltAt: Value(row.rebuiltAt.millisecondsSinceEpoch),
            ),
          );
    }

    // Reconcile knockout bracket slots & competition completion timestamp.
    final allMatchesRows = await (_db.select(_db.matches)
          ..where((t) => t.competitionId.equals(comp.id)))
        .get();
    final allMatches = allMatchesRows.map(_mapMatch).toList();
    final allIds = allMatches.map((m) => m.id).toList();
    final allMpRows = allIds.isEmpty
        ? const <MatchParticipantRow>[]
        : await (_db.select(_db.matchParticipants)
              ..where((t) => t.matchId.isIn(allIds)))
            .get();
    final allMpMap = <String, List<MatchParticipant>>{};
    for (final r in allMpRows) {
      allMpMap.putIfAbsent(r.matchId, () => []).add(_mapMatchParticipant(r));
    }
    final allDetailsMap = await adapter.loadDetailsForMatches(_db, allIds);

    if (comp.format.hasKnockoutBracket) {
      final slotUpdates = _progressionPlanner.planUpdates(
        competition: comp,
        matches: allMatches,
        participantsByMatch: allMpMap,
        detailsByMatch: allDetailsMap,
        competitionParticipants: profiles,
        currentStandings: standings,
        gameModule: gameModule,
      );

      for (final upd in slotUpdates) {
        await (_db.delete(_db.matchParticipants)
              ..where((t) => t.matchId.equals(upd.matchId)))
            .go();
        if (upd.slot1ParticipantId != null) {
          await _db.into(_db.matchParticipants).insert(
                MatchParticipantsCompanion(
                  id: Value(_uuid.v4()),
                  matchId: Value(upd.matchId),
                  competitionParticipantId: Value(upd.slot1ParticipantId!),
                  slot: const Value(1),
                ),
              );
        }
        if (upd.slot2ParticipantId != null) {
          await _db.into(_db.matchParticipants).insert(
                MatchParticipantsCompanion(
                  id: Value(_uuid.v4()),
                  matchId: Value(upd.matchId),
                  competitionParticipantId: Value(upd.slot2ParticipantId!),
                  slot: const Value(2),
                ),
              );
        }
      }
    }

    if (comp.status != CompetitionStatus.archived) {
      final allBundles = [
        for (final m in allMatches)
          MatchWithDetails<dynamic>(
            match: m,
            participants: allMpMap[m.id] ?? const [],
            details: allDetailsMap[m.id],
          ),
      ];
      final isDone = _winnerService.isCompetitionCompleted(
        competition: comp,
        matches: allBundles,
      );
      if (isDone) {
        final completedTime = comp.completedAt ?? _clock();
        if (comp.status != CompetitionStatus.completed ||
            comp.completedAt == null) {
          await (_db.update(_db.competitions)
                ..where((t) => t.id.equals(comp.id)))
              .write(
            CompetitionsCompanion(
              status: Value(CompetitionStatus.completed.value),
              completedAt: Value(completedTime.millisecondsSinceEpoch),
              updatedAt: Value(_clock().millisecondsSinceEpoch),
            ),
          );
        }
      } else if (comp.status == CompetitionStatus.completed) {
        await (_db.update(_db.competitions)
              ..where((t) => t.id.equals(comp.id)))
            .write(
          CompetitionsCompanion(
            status: Value(CompetitionStatus.active.value),
            completedAt: const Value(null),
            updatedAt: Value(_clock().millisecondsSinceEpoch),
          ),
        );
      }
    }
  }

  Future<Competition> _requireCompetition(String competitionId) async {
    final row = await (_db.select(_db.competitions)
          ..where((t) => t.id.equals(competitionId)))
        .getSingleOrNull();
    if (row == null) {
      throw DomainValidationException('Competition "$competitionId" not found.');
    }
    return Competition(
      id: row.id,
      gameId: row.gameId,
      name: row.name,
      format: CompetitionFormat.fromValue(row.format),
      status: CompetitionStatus.fromValue(row.status),
      qualificationCutoff: row.qualificationCutoff,
      scoringConfigJson: jsonDecode(row.scoringConfigJson) as Map<String, dynamic>,
      completedAt: row.completedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.completedAt!, isUtc: true),
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt, isUtc: true),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
    );
  }

  MatchRecord _mapMatch(MatchRow row) {
    return MatchRecord(
      id: row.id,
      competitionId: row.competitionId,
      stage: MatchStage.fromValue(row.stage),
      roundNumber: row.roundNumber,
      matchLabel: row.matchLabel,
      venueLabel: row.venueLabel,
      bracketSlot: row.bracketSlot,
      feederMatch1Id: row.feederMatch1Id,
      feederMatch2Id: row.feederMatch2Id,
      status: MatchStatus.fromValue(row.status),
      scheduledAt: row.scheduledAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.scheduledAt!, isUtc: true),
      playedAt: row.playedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.playedAt!, isUtc: true),
      notes: row.notes,
      version: row.version,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt, isUtc: true),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
    );
  }

  void _validateGoalEvents<TDetails>({
    required List<MatchParticipant> participants,
    required TDetails details,
    required List<MatchGoalEvent> goalEvents,
  }) {
    if (details is! FootballMatchDetails) return;
    final slotByCp = {
      for (final p in participants) p.competitionParticipantId: p.slot,
    };
    final goalsBySlot = <int, int>{1: 0, 2: 0};
    final assistsBySlot = <int, int>{1: 0, 2: 0};
    for (final ev in goalEvents) {
      if (ev.goals < 0 || ev.assists < 0) {
        throw const DomainValidationException(
          'Player goals and assists cannot be negative.',
          code: 'negative_player_stats',
        );
      }
      final slot = slotByCp[ev.competitionParticipantId];
      if (slot == null) {
        throw const DomainValidationException(
          'Goal event references a team not playing in this match.',
          code: 'invalid_goal_event_team',
        );
      }
      goalsBySlot[slot] = (goalsBySlot[slot] ?? 0) + ev.goals;
      assistsBySlot[slot] = (assistsBySlot[slot] ?? 0) + ev.assists;
    }
    if ((goalsBySlot[1] ?? 0) > details.side1Goals ||
        (goalsBySlot[2] ?? 0) > details.side2Goals) {
      throw const DomainValidationException(
        'Logged player goals cannot exceed the team total goals.',
        code: 'player_goals_exceed_team_score',
      );
    }
    if ((assistsBySlot[1] ?? 0) > details.side1Goals ||
        (assistsBySlot[2] ?? 0) > details.side2Goals) {
      throw const DomainValidationException(
        'Logged player assists cannot exceed the team total goals.',
        code: 'player_assists_exceed_team_score',
      );
    }
  }

  MatchGoalEvent _mapGoalEvent(MatchGoalEventRow row) {
    return MatchGoalEvent(
      id: row.id,
      matchId: row.matchId,
      competitionId: row.competitionId,
      competitionParticipantId: row.competitionParticipantId,
      scorerPlayerId: row.scorerPlayerId,
      goals: row.goals,
      assists: row.assists,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
    );
  }

  MatchParticipant _mapMatchParticipant(MatchParticipantRow row) {
    return MatchParticipant(
      id: row.id,
      matchId: row.matchId,
      competitionParticipantId: row.competitionParticipantId,
      slot: row.slot,
      outcome: row.outcome == null ? null : MatchOutcome.fromValue(row.outcome!),
      pointsAwarded: row.pointsAwarded,
    );
  }
}

class _PlayerGoalAccumulator {
  _PlayerGoalAccumulator({
    required this.playerId,
    required this.competitionParticipantId,
  });

  final String playerId;
  final String competitionParticipantId;
  int goals = 0;
  int assists = 0;
}
