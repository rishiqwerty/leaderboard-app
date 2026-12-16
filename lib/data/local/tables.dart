// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

/// Shared game catalogue table.
@DataClassName('GameRow')
class Games extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get subtitle => text()();
  TextColumn get iconKey => text()();
  TextColumn get status => text().check(
        status.isIn(['active', 'coming_soon', 'disabled']),
      )();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Global local player directory.
@DataClassName('PlayerRow')
class Players extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text()();
  TextColumn get shortCode => text()();
  TextColumn get badgeColorKey => text()();
  TextColumn get avatarKey => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Competitions / tournaments belonging to a single game.
@DataClassName('CompetitionRow')
class Competitions extends Table {
  TextColumn get id => text()();
  TextColumn get gameId =>
      text().references(Games, #id, onDelete: KeyAction.restrict)();
  TextColumn get name => text()();
  TextColumn get format => text().check(
        format.isIn(['league', 'groups_knockout', 'knockout']),
      )();
  TextColumn get status => text().check(
        status.isIn(['draft', 'active', 'completed', 'archived']),
      )();
  IntColumn get qualificationCutoff => integer().nullable().check(
        qualificationCutoff.isNull() |
            qualificationCutoff.isBiggerOrEqualValue(1),
      )();
  TextColumn get scoringConfigJson => text()();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Player memberships inside a competition.
@DataClassName('CompetitionParticipantRow')
class CompetitionParticipants extends Table {
  TextColumn get id => text()();
  TextColumn get competitionId =>
      text().references(Competitions, #id, onDelete: KeyAction.cascade)();
  TextColumn get playerId =>
      text().references(Players, #id, onDelete: KeyAction.restrict)();
  TextColumn get displayAlias => text().nullable()();
  TextColumn get groupLabel => text().nullable()();
  IntColumn get seed => integer().nullable()();
  TextColumn get status => text().check(
        status.isIn(['active', 'withdrawn']),
      )();
  IntColumn get joinedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {competitionId, playerId},
      ];
}

/// Multi-player squad memberships assigned to a team participant in team sports.
@DataClassName('CompetitionSquadMemberRow')
class CompetitionSquadMembers extends Table {
  TextColumn get id => text()();
  TextColumn get competitionId =>
      text().references(Competitions, #id, onDelete: KeyAction.cascade)();
  TextColumn get competitionParticipantId => text().references(
        CompetitionParticipants,
        #id,
        onDelete: KeyAction.cascade,
      )();
  TextColumn get playerId =>
      text().references(Players, #id, onDelete: KeyAction.restrict)();
  TextColumn get roleLabel => text().nullable()();
  IntColumn get joinedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {competitionId, playerId},
      ];
}

/// Optional per-player goal and assist tally for a team match.
@DataClassName('MatchGoalEventRow')
class MatchGoalEvents extends Table {
  TextColumn get id => text()();
  TextColumn get matchId =>
      text().references(Matches, #id, onDelete: KeyAction.cascade)();
  TextColumn get competitionId =>
      text().references(Competitions, #id, onDelete: KeyAction.cascade)();
  TextColumn get competitionParticipantId => text().references(
        CompetitionParticipants,
        #id,
        onDelete: KeyAction.cascade,
      )();
  TextColumn get scorerPlayerId =>
      text().references(Players, #id, onDelete: KeyAction.restrict)();
  IntColumn get goals => integer()
      .withDefault(const Constant(0))
      .check(goals.isBiggerOrEqualValue(0))();
  IntColumn get assists => integer()
      .withDefault(const Constant(0))
      .check(assists.isBiggerOrEqualValue(0))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {matchId, scorerPlayerId},
      ];
}

/// Game-agnostic match/session records.
@DataClassName('MatchRow')
class Matches extends Table {
  TextColumn get id => text()();
  TextColumn get competitionId =>
      text().references(Competitions, #id, onDelete: KeyAction.cascade)();
  TextColumn get stage => text().check(
        stage.isIn([
          'league',
          'group',
          'play_in',
          'round_of_16',
          'quarter_final',
          'semi_final',
          'final',
        ]),
      )();
  IntColumn get roundNumber => integer().withDefault(const Constant(1))();
  TextColumn get matchLabel => text().nullable()();
  TextColumn get venueLabel => text().nullable()();
  IntColumn get bracketSlot => integer().nullable()();
  TextColumn get feederMatch1Id => text().nullable()();
  TextColumn get feederMatch2Id => text().nullable()();
  TextColumn get status => text().check(
        status.isIn([
          'scheduled',
          'in_progress',
          'completed',
          'cancelled',
          'voided',
        ]),
      )();
  IntColumn get scheduledAt => integer().nullable()();
  IntColumn get playedAt => integer().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Participant assignments and derived outcomes per match.
@DataClassName('MatchParticipantRow')
class MatchParticipants extends Table {
  TextColumn get id => text()();
  TextColumn get matchId =>
      text().references(Matches, #id, onDelete: KeyAction.cascade)();
  TextColumn get competitionParticipantId => text().references(
        CompetitionParticipants,
        #id,
        onDelete: KeyAction.restrict,
      )();
  IntColumn get slot => integer().check(slot.isBiggerOrEqualValue(1))();
  TextColumn get outcome => text().nullable().check(
        outcome.isNull() | outcome.isIn(['win', 'draw', 'loss']),
      )();
  RealColumn get pointsAwarded => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {matchId, competitionParticipantId},
        {matchId, slot},
      ];
}

/// Football (EA SPORTS FC 27) module-specific match details.
@DataClassName('FootballMatchDetailRow')
class FootballMatchDetailsTable extends Table {
  @override
  String get tableName => 'football_match_details';

  TextColumn get matchId =>
      text().references(Matches, #id, onDelete: KeyAction.cascade)();
  IntColumn get side1Goals => integer()
      .withDefault(const Constant(0))
      .check(side1Goals.isBiggerOrEqualValue(0))();
  IntColumn get side2Goals => integer()
      .withDefault(const Constant(0))
      .check(side2Goals.isBiggerOrEqualValue(0))();
  TextColumn get periodLabel => text().nullable()();
  IntColumn get minuteMark => integer().nullable().check(
        minuteMark.isNull() | minuteMark.isBiggerOrEqualValue(0),
      )();
  IntColumn get penaltiesSide1 => integer().nullable().check(
        penaltiesSide1.isNull() | penaltiesSide1.isBiggerOrEqualValue(0),
      )();
  IntColumn get penaltiesSide2 => integer().nullable().check(
        penaltiesSide2.isNull() | penaltiesSide2.isBiggerOrEqualValue(0),
      )();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {matchId};
}

/// Cricket module-specific match details (toss, innings, overs, balls, batting, bowling).
@DataClassName('CricketMatchDetailRow')
class CricketMatchDetailsTable extends Table {
  @override
  String get tableName => 'cricket_match_details';

  TextColumn get matchId =>
      text().references(Matches, #id, onDelete: KeyAction.cascade)();
  TextColumn get payloadJson => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {matchId};
}

/// Auditable manual point adjustments.
@DataClassName('PointAdjustmentRow')
class PointAdjustments extends Table {
  TextColumn get id => text()();
  TextColumn get competitionId =>
      text().references(Competitions, #id, onDelete: KeyAction.cascade)();
  TextColumn get competitionParticipantId => text().references(
        CompetitionParticipants,
        #id,
        onDelete: KeyAction.restrict,
      )();
  RealColumn get pointsDelta => real()();
  TextColumn get reason => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Rebuildable derived standings snapshot per competition participant.
@DataClassName('StandingsSnapshotRow')
class StandingsSnapshots extends Table {
  TextColumn get competitionId =>
      text().references(Competitions, #id, onDelete: KeyAction.cascade)();
  TextColumn get competitionParticipantId => text().references(
        CompetitionParticipants,
        #id,
        onDelete: KeyAction.cascade,
      )();
  IntColumn get rank => integer()();
  IntColumn get played => integer().withDefault(const Constant(0))();
  IntColumn get wins => integer().withDefault(const Constant(0))();
  IntColumn get draws => integer().withDefault(const Constant(0))();
  IntColumn get losses => integer().withDefault(const Constant(0))();
  RealColumn get points => real().withDefault(const Constant(0))();
  TextColumn get recentFormJson => text().withDefault(const Constant('[]'))();
  TextColumn get gameStatsJson => text().withDefault(const Constant('{}'))();
  IntColumn get rebuiltAt => integer()();

  @override
  Set<Column> get primaryKey => {competitionId, competitionParticipantId};
}

/// Non-sensitive local application settings.
@DataClassName('AppSettingRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {key};
}
