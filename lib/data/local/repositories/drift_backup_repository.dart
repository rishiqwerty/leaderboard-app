import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../domain/games/game_module.dart';
import '../../../domain/models/validation_result.dart';
import '../../../domain/repositories/backup_repository.dart';
import '../../../domain/repositories/match_repository.dart';
import '../app_database.dart';

class DriftBackupRepository implements BackupRepository {
  DriftBackupRepository(this._db, this._gameRegistry, this._matchRepository);

  static const int currentBackupVersion = 1;

  final AppDatabase _db;
  final GameRegistry _gameRegistry;
  final MatchRepository _matchRepository;

  @override
  Future<String> exportToJson() async {
    final players = await _db.select(_db.players).get();
    final competitions = await _db.select(_db.competitions).get();
    final compParticipants = await _db.select(_db.competitionParticipants).get();
    final squadMembers = await _db.select(_db.competitionSquadMembers).get();
    final matches = await _db.select(_db.matches).get();
    final matchParticipants = await _db.select(_db.matchParticipants).get();
    final footballDetails = await _db.select(_db.footballMatchDetailsTable).get();
    final cricketDetails = await _db.select(_db.cricketMatchDetailsTable).get();
    final matchGoalEvents = await _db.select(_db.matchGoalEvents).get();
    final adjustments = await _db.select(_db.pointAdjustments).get();
    final settings = await _db.select(_db.appSettingsTable).get();

    final payload = {
      'backupVersion': currentBackupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'data': {
        'players': players
            .map((p) => {
                  'id': p.id,
                  'displayName': p.displayName,
                  'shortCode': p.shortCode,
                  'badgeColorKey': p.badgeColorKey,
                  'avatarKey': p.avatarKey,
                  'isArchived': p.isArchived,
                  'createdAt': p.createdAt,
                  'updatedAt': p.updatedAt,
                })
            .toList(),
        'competitions': competitions
            .map((c) => {
                  'id': c.id,
                  'gameId': c.gameId,
                  'name': c.name,
                  'format': c.format,
                  'status': c.status,
                  'qualificationCutoff': c.qualificationCutoff,
                  'scoringConfigJson': c.scoringConfigJson,
                  'completedAt': c.completedAt,
                  'createdAt': c.createdAt,
                  'updatedAt': c.updatedAt,
                })
            .toList(),
        'competitionParticipants': compParticipants
            .map((cp) => {
                  'id': cp.id,
                  'competitionId': cp.competitionId,
                  'playerId': cp.playerId,
                  'displayAlias': cp.displayAlias,
                  'groupLabel': cp.groupLabel,
                  'seed': cp.seed,
                  'status': cp.status,
                  'joinedAt': cp.joinedAt,
                })
            .toList(),
        'competitionSquadMembers': squadMembers
            .map((sm) => {
                  'id': sm.id,
                  'competitionId': sm.competitionId,
                  'competitionParticipantId': sm.competitionParticipantId,
                  'playerId': sm.playerId,
                  'roleLabel': sm.roleLabel,
                  'joinedAt': sm.joinedAt,
                })
            .toList(),
        'matches': matches
            .map((m) => {
                  'id': m.id,
                  'competitionId': m.competitionId,
                  'stage': m.stage,
                  'roundNumber': m.roundNumber,
                  'matchLabel': m.matchLabel,
                  'venueLabel': m.venueLabel,
                  'bracketSlot': m.bracketSlot,
                  'feederMatch1Id': m.feederMatch1Id,
                  'feederMatch2Id': m.feederMatch2Id,
                  'status': m.status,
                  'scheduledAt': m.scheduledAt,
                  'playedAt': m.playedAt,
                  'notes': m.notes,
                  'version': m.version,
                  'createdAt': m.createdAt,
                  'updatedAt': m.updatedAt,
                })
            .toList(),
        'matchParticipants': matchParticipants
            .map((mp) => {
                  'id': mp.id,
                  'matchId': mp.matchId,
                  'competitionParticipantId': mp.competitionParticipantId,
                  'slot': mp.slot,
                  'outcome': mp.outcome,
                  'pointsAwarded': mp.pointsAwarded,
                })
            .toList(),
        'footballMatchDetails': footballDetails
            .map((d) => {
                  'matchId': d.matchId,
                  'side1Goals': d.side1Goals,
                  'side2Goals': d.side2Goals,
                  'periodLabel': d.periodLabel,
                  'minuteMark': d.minuteMark,
                  'penaltiesSide1': d.penaltiesSide1,
                  'penaltiesSide2': d.penaltiesSide2,
                  'updatedAt': d.updatedAt,
                })
            .toList(),
        'cricketMatchDetails': cricketDetails
            .map((d) => {
                  'matchId': d.matchId,
                  'payloadJson': d.payloadJson,
                  'updatedAt': d.updatedAt,
                })
            .toList(),
        'matchGoalEvents': matchGoalEvents
            .map((e) => {
                  'id': e.id,
                  'matchId': e.matchId,
                  'competitionId': e.competitionId,
                  'competitionParticipantId': e.competitionParticipantId,
                  'scorerPlayerId': e.scorerPlayerId,
                  'goals': e.goals,
                  'assists': e.assists,
                  'updatedAt': e.updatedAt,
                })
            .toList(),
        'pointAdjustments': adjustments
            .map((a) => {
                  'id': a.id,
                  'competitionId': a.competitionId,
                  'competitionParticipantId': a.competitionParticipantId,
                  'pointsDelta': a.pointsDelta,
                  'reason': a.reason,
                  'createdAt': a.createdAt,
                })
            .toList(),
        'appSettings': settings
            .map((s) => {
                  'key': s.key,
                  'value': s.value,
                  'updatedAt': s.updatedAt,
                })
            .toList(),
      },
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  @override
  Future<BackupRestoreSummary> restoreFromJson(String jsonPayload) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonPayload);
    } on FormatException {
      throw const DomainValidationException('Backup file is not valid JSON.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const DomainValidationException('Backup root must be a JSON object.');
    }

    final version = decoded['backupVersion'];
    if (version != currentBackupVersion) {
      throw DomainValidationException(
        'Unsupported backup version: $version.',
      );
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const DomainValidationException('Backup payload missing "data" section.');
    }

    final players = _requireList(data, 'players');
    final competitions = _requireList(data, 'competitions');
    final compParticipants = _requireList(data, 'competitionParticipants');
    final matches = _requireList(data, 'matches');
    final matchParticipants = _requireList(data, 'matchParticipants');
    final footballDetails = _requireList(data, 'footballMatchDetails');
    final cricketDetails =
        data['cricketMatchDetails'] is List ? _requireList(data, 'cricketMatchDetails') : const <Map<String, dynamic>>[];
    final squadMembers = _requireList(data, 'competitionSquadMembers');
    final matchGoalEvents = _requireList(data, 'matchGoalEvents');
    final adjustments = _requireList(data, 'pointAdjustments');
    final settings = _requireList(data, 'appSettings');

    final knownGames = (await _db.select(_db.games).get()).map((g) => g.id).toSet();
    for (final c in competitions) {
      final gameId = c['gameId']?.toString();
      if (gameId == null || !knownGames.contains(gameId)) {
        throw DomainValidationException(
          'Backup references unknown game "$gameId".',
        );
      }
    }

    await _db.transaction(() async {
      await _db.delete(_db.standingsSnapshots).go();
      await _db.delete(_db.pointAdjustments).go();
      await _db.delete(_db.matchGoalEvents).go();
      await _db.delete(_db.cricketMatchDetailsTable).go();
      await _db.delete(_db.footballMatchDetailsTable).go();
      await _db.delete(_db.matchParticipants).go();
      await _db.delete(_db.matches).go();
      await _db.delete(_db.competitionSquadMembers).go();
      await _db.delete(_db.competitionParticipants).go();
      await _db.delete(_db.competitions).go();
      await _db.delete(_db.players).go();
      await _db.delete(_db.appSettingsTable).go();

      for (final p in players) {
        await _db.into(_db.players).insert(
              PlayersCompanion(
                id: Value(p['id'] as String),
                displayName: Value(p['displayName'] as String),
                shortCode: Value(p['shortCode'] as String),
                badgeColorKey: Value(p['badgeColorKey'] as String),
                avatarKey: Value(p['avatarKey'] as String?),
                isArchived: Value(p['isArchived'] as bool),
                createdAt: Value(p['createdAt'] as int),
                updatedAt: Value(p['updatedAt'] as int),
              ),
            );
      }

      for (final c in competitions) {
        await _db.into(_db.competitions).insert(
              CompetitionsCompanion(
                id: Value(c['id'] as String),
                gameId: Value(c['gameId'] as String),
                name: Value(c['name'] as String),
                format: Value(c['format'] as String),
                status: Value(c['status'] as String),
                qualificationCutoff: Value(c['qualificationCutoff'] as int?),
                scoringConfigJson: Value(c['scoringConfigJson'] as String),
                completedAt: Value(c['completedAt'] as int?),
                createdAt: Value(c['createdAt'] as int),
                updatedAt: Value(c['updatedAt'] as int),
              ),
            );
      }

      for (final cp in compParticipants) {
        await _db.into(_db.competitionParticipants).insert(
              CompetitionParticipantsCompanion(
                id: Value(cp['id'] as String),
                competitionId: Value(cp['competitionId'] as String),
                playerId: Value(cp['playerId'] as String),
                displayAlias: Value(cp['displayAlias'] as String?),
                groupLabel: Value(cp['groupLabel'] as String?),
                seed: Value(cp['seed'] as int?),
                status: Value(cp['status'] as String),
                joinedAt: Value(cp['joinedAt'] as int),
              ),
            );
      }

      for (final sm in squadMembers) {
        await _db.into(_db.competitionSquadMembers).insert(
              CompetitionSquadMembersCompanion(
                id: Value(sm['id'] as String),
                competitionId: Value(sm['competitionId'] as String),
                competitionParticipantId:
                    Value(sm['competitionParticipantId'] as String),
                playerId: Value(sm['playerId'] as String),
                roleLabel: Value(sm['roleLabel'] as String?),
                joinedAt: Value(sm['joinedAt'] as int),
              ),
            );
      }

      for (final m in matches) {
        await _db.into(_db.matches).insert(
              MatchesCompanion(
                id: Value(m['id'] as String),
                competitionId: Value(m['competitionId'] as String),
                stage: Value(m['stage'] as String),
                roundNumber: Value(m['roundNumber'] as int),
                matchLabel: Value(m['matchLabel'] as String?),
                venueLabel: Value(m['venueLabel'] as String?),
                bracketSlot: Value(m['bracketSlot'] as int?),
                feederMatch1Id: Value(m['feederMatch1Id'] as String?),
                feederMatch2Id: Value(m['feederMatch2Id'] as String?),
                status: Value(m['status'] as String),
                scheduledAt: Value(m['scheduledAt'] as int?),
                playedAt: Value(m['playedAt'] as int?),
                notes: Value(m['notes'] as String?),
                version: Value(m['version'] as int),
                createdAt: Value(m['createdAt'] as int),
                updatedAt: Value(m['updatedAt'] as int),
              ),
            );
      }

      for (final mp in matchParticipants) {
        await _db.into(_db.matchParticipants).insert(
              MatchParticipantsCompanion(
                id: Value(mp['id'] as String),
                matchId: Value(mp['matchId'] as String),
                competitionParticipantId:
                    Value(mp['competitionParticipantId'] as String),
                slot: Value(mp['slot'] as int),
                outcome: Value(mp['outcome'] as String?),
                pointsAwarded: Value((mp['pointsAwarded'] as num?)?.toDouble()),
              ),
            );
      }

      for (final d in footballDetails) {
        await _db.into(_db.footballMatchDetailsTable).insert(
              FootballMatchDetailsTableCompanion(
                matchId: Value(d['matchId'] as String),
                side1Goals: Value(d['side1Goals'] as int),
                side2Goals: Value(d['side2Goals'] as int),
                periodLabel: Value(d['periodLabel'] as String?),
                minuteMark: Value(d['minuteMark'] as int?),
                penaltiesSide1: Value(d['penaltiesSide1'] as int?),
                penaltiesSide2: Value(d['penaltiesSide2'] as int?),
                updatedAt: Value(d['updatedAt'] as int),
              ),
            );
      }

      for (final d in cricketDetails) {
        await _db.into(_db.cricketMatchDetailsTable).insert(
              CricketMatchDetailsTableCompanion(
                matchId: Value(d['matchId'] as String),
                payloadJson: Value(d['payloadJson'] as String),
                updatedAt: Value(d['updatedAt'] as int),
              ),
            );
      }

      for (final e in matchGoalEvents) {
        await _db.into(_db.matchGoalEvents).insert(
              MatchGoalEventsCompanion(
                id: Value(e['id'] as String),
                matchId: Value(e['matchId'] as String),
                competitionId: Value(e['competitionId'] as String),
                competitionParticipantId:
                    Value(e['competitionParticipantId'] as String),
                scorerPlayerId: Value(e['scorerPlayerId'] as String),
                goals: Value(e['goals'] as int),
                assists: Value(e['assists'] as int),
                updatedAt: Value(e['updatedAt'] as int),
              ),
            );
      }

      for (final a in adjustments) {
        await _db.into(_db.pointAdjustments).insert(
              PointAdjustmentsCompanion(
                id: Value(a['id'] as String),
                competitionId: Value(a['competitionId'] as String),
                competitionParticipantId:
                    Value(a['competitionParticipantId'] as String),
                pointsDelta: Value((a['pointsDelta'] as num).toDouble()),
                reason: Value(a['reason'] as String),
                createdAt: Value(a['createdAt'] as int),
              ),
            );
      }

      for (final s in settings) {
        await _db.into(_db.appSettingsTable).insert(
              AppSettingsTableCompanion(
                key: Value(s['key'] as String),
                value: Value(s['value'] as String),
                updatedAt: Value(s['updatedAt'] as int),
              ),
            );
      }

      for (final c in competitions) {
        final compId = c['id'] as String;
        final gameId = c['gameId'] as String;
        final module = _gameRegistry.findById(gameId);
        if (module != null) {
          await _matchRepository.rebuildCompetitionStandings(
            competitionId: compId,
            gameModule: module,
          );
        }
      }
    });

    return BackupRestoreSummary(
      playersCount: players.length,
      competitionsCount: competitions.length,
      matchesCount: matches.length,
    );
  }

  List<Map<String, dynamic>> _requireList(
    Map<String, dynamic> data,
    String key,
  ) {
    final raw = data[key];
    if (raw == null) return const [];
    if (raw is! List) {
      throw DomainValidationException('Backup field "$key" must be a list.');
    }
    return raw.map((item) {
      if (item is! Map<String, dynamic>) {
        throw DomainValidationException(
          'Backup item inside "$key" must be a JSON object.',
        );
      }
      return item;
    }).toList();
  }
}
