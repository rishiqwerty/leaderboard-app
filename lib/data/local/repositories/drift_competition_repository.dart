import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../domain/games/game_module.dart';
import '../../../domain/models/competition.dart';
import '../../../domain/models/football_events.dart';
import '../../../domain/models/game_definition.dart';
import '../../../domain/models/match_record.dart';
import '../../../domain/models/player.dart';
import '../../../domain/models/standings.dart';
import '../../../domain/models/validation_result.dart';
import '../../../domain/repositories/competition_repository.dart';
import '../../../domain/services/schedule_generator.dart';
import '../app_database.dart';
import '../game_details_adapter.dart';

class DriftCompetitionRepository implements CompetitionRepository {
  DriftCompetitionRepository(this._db, [this._detailsRegistry]);

  final AppDatabase _db;
  final LocalGameDetailsRegistry? _detailsRegistry;

  @override
  Stream<List<Competition>> watchCompetitions({
    String? gameId,
    bool includeArchived = false,
  }) {
    final query = _buildCompetitionsQuery(gameId: gameId, includeArchived: includeArchived);
    return query.watch().map((rows) => rows.map(_mapCompetition).toList());
  }

  @override
  Stream<List<CompetitionOverviewStats>> watchCompetitionStats({
    String? gameId,
    bool includeArchived = false,
  }) {
    final triggerStream = _db
        .customSelect(
          'SELECT 1',
          readsFrom: {
            _db.competitions,
            _db.competitionParticipants,
            _db.matches,
          },
        )
        .watch();
    return triggerStream.asyncMap((_) async {
      final compRows = await _buildCompetitionsQuery(
        gameId: gameId,
        includeArchived: includeArchived,
      ).get();
      final comps = compRows.map(_mapCompetition).toList();
      final results = <CompetitionOverviewStats>[];
      for (final comp in comps) {
        final cpRows = await (_db.select(_db.competitionParticipants)
              ..where((t) => t.competitionId.equals(comp.id)))
            .get();
        final matchRows = await (_db.select(_db.matches)
              ..where((t) => t.competitionId.equals(comp.id)))
            .get();
        final playableMatches = matchRows
            .where((m) =>
                m.status != MatchStatus.cancelled.value &&
                m.status != MatchStatus.voided.value)
            .toList();
        final completedCount = playableMatches
            .where((m) => m.status == MatchStatus.completed.value)
            .length;
        results.add(
          CompetitionOverviewStats(
            competition: comp,
            participantCount: cpRows.length,
            totalMatches: playableMatches.length,
            completedMatches: completedCount,
          ),
        );
      }
      return results;
    });
  }

  @override
  Future<List<Competition>> listCompetitions({
    String? gameId,
    bool includeArchived = false,
  }) async {
    final query = _buildCompetitionsQuery(gameId: gameId, includeArchived: includeArchived);
    final rows = await query.get();
    return rows.map(_mapCompetition).toList();
  }

  SimpleSelectStatement<$CompetitionsTable, CompetitionRow> _buildCompetitionsQuery({
    String? gameId,
    required bool includeArchived,
  }) {
    final query = _db.select(_db.competitions);
    if (gameId != null) {
      query.where((t) => t.gameId.equals(gameId));
    }
    if (!includeArchived) {
      query.where((t) => t.status.isNotValue(CompetitionStatus.archived.value));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query;
  }

  @override
  Future<Competition?> findById(String id) async {
    final row = await (_db.select(_db.competitions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _mapCompetition(row);
  }

  @override
  Stream<Competition?> watchById(String id) {
    final query = _db.select(_db.competitions)..where((t) => t.id.equals(id));
    return query
        .watchSingleOrNull()
        .map((row) => row == null ? null : _mapCompetition(row));
  }

  @override
  Future<void> createCompetitionWithParticipants({
    required Competition competition,
    required List<Player> newPlayersToCreate,
    required List<CompetitionParticipant> participants,
    List<SquadMember> squadMembers = const [],
    List<GeneratedMatch> generatedMatches = const [],
    GameModule<dynamic>? gameModule,
  }) async {
    if (competition.name.trim().isEmpty) {
      throw const DomainValidationException('Competition name cannot be empty.');
    }

    await _db.transaction(() async {
      for (final player in newPlayersToCreate) {
        final trimmedName = player.displayName.trim();
        if (trimmedName.isEmpty) {
          throw const DomainValidationException('Player name cannot be empty.');
        }
        await _db.into(_db.players).insertOnConflictUpdate(
              PlayersCompanion(
                id: Value(player.id),
                displayName: Value(trimmedName),
                shortCode: Value(
                  player.shortCode.trim().isEmpty
                      ? Player.deriveShortCode(trimmedName)
                      : player.shortCode.trim().toUpperCase(),
                ),
                badgeColorKey: Value(player.badgeColorKey.value),
                avatarKey: Value(player.avatarKey),
                isArchived: Value(player.isArchived),
                createdAt: Value(player.createdAt.millisecondsSinceEpoch),
                updatedAt: Value(player.updatedAt.millisecondsSinceEpoch),
              ),
            );
      }

      await _db.into(_db.competitions).insert(
            CompetitionsCompanion(
              id: Value(competition.id),
              gameId: Value(competition.gameId),
              name: Value(competition.name.trim()),
              format: Value(competition.format.value),
              status: Value(competition.status.value),
              qualificationCutoff: Value(competition.qualificationCutoff),
              scoringConfigJson: Value(jsonEncode(competition.scoringConfigJson)),
              completedAt: Value(competition.completedAt?.millisecondsSinceEpoch),
              createdAt: Value(competition.createdAt.millisecondsSinceEpoch),
              updatedAt: Value(competition.updatedAt.millisecondsSinceEpoch),
            ),
          );

      for (final p in participants) {
        await _db.into(_db.competitionParticipants).insert(
              CompetitionParticipantsCompanion(
                id: Value(p.id),
                competitionId: Value(competition.id),
                playerId: Value(p.playerId),
                displayAlias: Value(p.displayAlias),
                groupLabel: Value(p.groupLabel),
                seed: Value(p.seed),
                status: Value(p.status.value),
                joinedAt: Value(p.joinedAt.millisecondsSinceEpoch),
              ),
            );
      }

      for (final m in squadMembers) {
        await _db.into(_db.competitionSquadMembers).insert(
              CompetitionSquadMembersCompanion(
                id: Value(m.id),
                competitionId: Value(competition.id),
                competitionParticipantId: Value(m.competitionParticipantId),
                playerId: Value(m.playerId),
                roleLabel: Value(m.roleLabel),
                joinedAt: Value(m.joinedAt.millisecondsSinceEpoch),
              ),
            );
      }

      final detailsAdapter = _detailsRegistry?.requireByGameId(competition.gameId);
      for (final bundle in generatedMatches) {
        final m = bundle.match;
        await _db.into(_db.matches).insert(
              MatchesCompanion(
                id: Value(m.id),
                competitionId: Value(competition.id),
                stage: Value(m.stage.value),
                roundNumber: Value(m.roundNumber),
                matchLabel: Value(m.matchLabel),
                venueLabel: Value(m.venueLabel),
                bracketSlot: Value(m.bracketSlot),
                feederMatch1Id: Value(m.feederMatch1Id),
                feederMatch2Id: Value(m.feederMatch2Id),
                status: Value(m.status.value),
                scheduledAt: Value(m.scheduledAt?.millisecondsSinceEpoch),
                playedAt: Value(m.playedAt?.millisecondsSinceEpoch),
                notes: Value(m.notes),
                version: Value(m.version),
                createdAt: Value(m.createdAt.millisecondsSinceEpoch),
                updatedAt: Value(m.updatedAt.millisecondsSinceEpoch),
              ),
            );

        for (final mp in bundle.participants) {
          await _db.into(_db.matchParticipants).insert(
                MatchParticipantsCompanion(
                  id: Value(mp.id),
                  matchId: Value(m.id),
                  competitionParticipantId: Value(mp.competitionParticipantId),
                  slot: Value(mp.slot),
                  outcome: Value(mp.outcome?.value),
                  pointsAwarded: Value(mp.pointsAwarded),
                ),
              );
        }

        if (gameModule != null && detailsAdapter != null) {
          final defaultDetails = gameModule.createDefaultDetailsForCompetition(
            competition,
            m.id,
            m.createdAt,
          );
          await detailsAdapter.upsertDetails(_db, m.id, defaultDetails);
        }
      }

      if (gameModule != null && participants.isNotEmpty) {
        final profiles = <ParticipantProfile>[];
        for (final cp in participants) {
          final playerRow = await (_db.select(_db.players)
                ..where((t) => t.id.equals(cp.playerId)))
              .getSingle();
          profiles.add(
            ParticipantProfile(
              participant: cp,
              player: Player(
                id: playerRow.id,
                displayName: playerRow.displayName,
                shortCode: playerRow.shortCode,
                badgeColorKey: BadgeColorKey.fromValue(playerRow.badgeColorKey),
                isArchived: playerRow.isArchived,
                createdAt: DateTime.fromMillisecondsSinceEpoch(
                  playerRow.createdAt,
                  isUtc: true,
                ),
                updatedAt: DateTime.fromMillisecondsSinceEpoch(
                  playerRow.updatedAt,
                  isUtc: true,
                ),
              ),
            ),
          );
        }
        final rows = gameModule.computeStandingsFromRaw(
          competition: competition,
          participants: profiles,
          completedMatches: const [],
          adjustments: const [],
          now: competition.createdAt,
        );
        for (final row in rows) {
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
                  recentFormJson: const Value('[]'),
                  gameStatsJson: Value(jsonEncode(row.gameStats)),
                  rebuiltAt: Value(row.rebuiltAt.millisecondsSinceEpoch),
                ),
              );
        }
      }
    });
  }

  @override
  Future<void> updateCompetition(Competition competition) async {
    if (competition.name.trim().isEmpty) {
      throw const DomainValidationException('Competition name cannot be empty.');
    }
    await (_db.update(_db.competitions)..where((t) => t.id.equals(competition.id)))
        .write(
      CompetitionsCompanion(
        name: Value(competition.name.trim()),
        format: Value(competition.format.value),
        status: Value(competition.status.value),
        qualificationCutoff: Value(competition.qualificationCutoff),
        scoringConfigJson: Value(jsonEncode(competition.scoringConfigJson)),
        completedAt: Value(competition.completedAt?.millisecondsSinceEpoch),
        updatedAt: Value(competition.updatedAt.millisecondsSinceEpoch),
      ),
    );
  }

  @override
  Stream<List<ParticipantProfile>> watchParticipants(String competitionId) {
    final query = _participantsJoinQuery(competitionId);
    return query.watch().asyncMap((rows) async {
      final squadsByCp = await _loadSquadMembersMap(competitionId);
      return rows
          .map((row) => _mapJoinedParticipant(row, squadsByCp))
          .toList();
    });
  }

  @override
  Future<List<ParticipantProfile>> listParticipants(String competitionId) async {
    final rows = await _participantsJoinQuery(competitionId).get();
    final squadsByCp = await _loadSquadMembersMap(competitionId);
    return rows.map((row) => _mapJoinedParticipant(row, squadsByCp)).toList();
  }

  Future<Map<String, List<Player>>> _loadSquadMembersMap(
    String competitionId,
  ) async {
    final squadRows = await (_db.select(_db.competitionSquadMembers).join([
      innerJoin(
        _db.players,
        _db.players.id.equalsExp(_db.competitionSquadMembers.playerId),
      ),
    ])
          ..where(
            _db.competitionSquadMembers.competitionId.equals(competitionId),
          )
          ..orderBy([
            OrderingTerm.asc(_db.competitionSquadMembers.joinedAt),
          ]))
        .get();
    final result = <String, List<Player>>{};
    for (final row in squadRows) {
      final sm = row.readTable(_db.competitionSquadMembers);
      final p = row.readTable(_db.players);
      result.putIfAbsent(sm.competitionParticipantId, () => []).add(
            Player(
              id: p.id,
              displayName: p.displayName,
              shortCode: p.shortCode,
              badgeColorKey: BadgeColorKey.fromValue(p.badgeColorKey),
              avatarKey: p.avatarKey,
              isArchived: p.isArchived,
              createdAt: DateTime.fromMillisecondsSinceEpoch(
                p.createdAt,
                isUtc: true,
              ),
              updatedAt: DateTime.fromMillisecondsSinceEpoch(
                p.updatedAt,
                isUtc: true,
              ),
            ),
          );
    }
    return result;
  }

  JoinedSelectStatement<HasResultSet, dynamic> _participantsJoinQuery(
    String competitionId,
  ) {
    final query = _db.select(_db.competitionParticipants).join([
      innerJoin(
        _db.players,
        _db.players.id.equalsExp(_db.competitionParticipants.playerId),
      ),
    ])
      ..where(_db.competitionParticipants.competitionId.equals(competitionId))
      ..orderBy([OrderingTerm.asc(_db.competitionParticipants.joinedAt)]);
    return query;
  }

  @override
  Future<void> addParticipant(CompetitionParticipant participant) async {
    await _db.into(_db.competitionParticipants).insert(
          CompetitionParticipantsCompanion(
            id: Value(participant.id),
            competitionId: Value(participant.competitionId),
            playerId: Value(participant.playerId),
            displayAlias: Value(participant.displayAlias),
            groupLabel: Value(participant.groupLabel),
            seed: Value(participant.seed),
            status: Value(participant.status.value),
            joinedAt: Value(participant.joinedAt.millisecondsSinceEpoch),
          ),
        );
  }

  @override
  Future<void> updateParticipantStatus(
    String participantId,
    ParticipantStatus status,
  ) async {
    await (_db.update(_db.competitionParticipants)
          ..where((t) => t.id.equals(participantId)))
        .write(CompetitionParticipantsCompanion(status: Value(status.value)));
  }

  @override
  Future<void> removeParticipantIfNoMatches(String participantId) async {
    final matchRefs = await (_db.select(_db.matchParticipants)
          ..where((t) => t.competitionParticipantId.equals(participantId)))
        .get();
    if (matchRefs.isNotEmpty) {
      throw const DomainValidationException(
        'Cannot remove a participant who already has match records. Withdraw them instead.',
        code: 'participant_has_matches',
      );
    }
    await (_db.delete(_db.competitionParticipants)
          ..where((t) => t.id.equals(participantId)))
        .go();
  }

  @override
  Stream<List<StandingRow>> watchStandings(String competitionId) {
    final query = _db.select(_db.standingsSnapshots)
      ..where((t) => t.competitionId.equals(competitionId))
      ..orderBy([(t) => OrderingTerm.asc(t.rank)]);
    return query.watch().map((rows) => rows.map(_mapStanding).toList());
  }

  @override
  Future<List<StandingRow>> listStandings(String competitionId) async {
    final query = _db.select(_db.standingsSnapshots)
      ..where((t) => t.competitionId.equals(competitionId))
      ..orderBy([(t) => OrderingTerm.asc(t.rank)]);
    final rows = await query.get();
    return rows.map(_mapStanding).toList();
  }

  @override
  Future<void> addPointAdjustment(PointAdjustment adjustment) async {
    if (adjustment.reason.trim().isEmpty) {
      throw const DomainValidationException('Point adjustment requires a reason.');
    }
    await _db.into(_db.pointAdjustments).insert(
          PointAdjustmentsCompanion(
            id: Value(adjustment.id),
            competitionId: Value(adjustment.competitionId),
            competitionParticipantId: Value(adjustment.competitionParticipantId),
            pointsDelta: Value(adjustment.pointsDelta),
            reason: Value(adjustment.reason.trim()),
            createdAt: Value(adjustment.createdAt.millisecondsSinceEpoch),
          ),
        );
  }

  @override
  Future<void> addPointAdjustmentsBatch(
    List<PointAdjustment> adjustments,
  ) async {
    if (adjustments.isEmpty) return;
    await _db.transaction(() async {
      for (final adjustment in adjustments) {
        if (adjustment.reason.trim().isEmpty) {
          throw const DomainValidationException(
            'Point adjustment requires a reason.',
          );
        }
        await _db.into(_db.pointAdjustments).insert(
              PointAdjustmentsCompanion(
                id: Value(adjustment.id),
                competitionId: Value(adjustment.competitionId),
                competitionParticipantId:
                    Value(adjustment.competitionParticipantId),
                pointsDelta: Value(adjustment.pointsDelta),
                reason: Value(adjustment.reason.trim()),
                createdAt: Value(adjustment.createdAt.millisecondsSinceEpoch),
              ),
            );
      }
    });
  }

  @override
  Future<void> deletePointAdjustmentsByIds(List<String> adjustmentIds) async {
    if (adjustmentIds.isEmpty) return;
    await (_db.delete(_db.pointAdjustments)
          ..where((t) => t.id.isIn(adjustmentIds)))
        .go();
  }

  @override
  Stream<List<PointAdjustment>> watchPointAdjustments(String competitionId) {
    final query = _db.select(_db.pointAdjustments)
      ..where((t) => t.competitionId.equals(competitionId))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map(
          (rows) => rows
              .map(
                (r) => PointAdjustment(
                  id: r.id,
                  competitionId: r.competitionId,
                  competitionParticipantId: r.competitionParticipantId,
                  pointsDelta: r.pointsDelta,
                  reason: r.reason,
                  createdAt: DateTime.fromMillisecondsSinceEpoch(
                    r.createdAt,
                    isUtc: true,
                  ),
                ),
              )
              .toList(),
        );
  }

  @override
  Future<List<PointAdjustment>> listPointAdjustments(String competitionId) async {
    final rows = await (_db.select(_db.pointAdjustments)
          ..where((t) => t.competitionId.equals(competitionId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return rows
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
  }

  Competition _mapCompetition(CompetitionRow row) {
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

  ParticipantProfile _mapJoinedParticipant(
    TypedResult row,
    Map<String, List<Player>> squadsByCp,
  ) {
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
      squadMembers: squadsByCp[cp.id] ?? const [],
    );
  }

  StandingRow _mapStanding(StandingsSnapshotRow row) {
    final rawForm = jsonDecode(row.recentFormJson) as List<dynamic>;
    final rawStats = jsonDecode(row.gameStatsJson) as Map<String, dynamic>;
    return StandingRow(
      competitionId: row.competitionId,
      competitionParticipantId: row.competitionParticipantId,
      rank: row.rank,
      played: row.played,
      wins: row.wins,
      draws: row.draws,
      losses: row.losses,
      points: row.points,
      recentForm: rawForm.map((e) => MatchOutcome.fromValue(e.toString())).toList(),
      gameStats: {
        for (final entry in rawStats.entries) entry.key: entry.value as num,
      },
      rebuiltAt: DateTime.fromMillisecondsSinceEpoch(row.rebuiltAt, isUtc: true),
    );
  }
}
