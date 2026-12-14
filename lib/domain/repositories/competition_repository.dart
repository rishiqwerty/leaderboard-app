import '../games/game_module.dart';
import '../models/competition.dart';
import '../models/football_events.dart';
import '../models/player.dart';
import '../models/standings.dart';
import '../services/schedule_generator.dart';

/// Aggregated metadata for displaying competitions in lists and home cards.
class CompetitionOverviewStats {
  const CompetitionOverviewStats({
    required this.competition,
    required this.participantCount,
    required this.totalMatches,
    required this.completedMatches,
  });

  final Competition competition;
  final int participantCount;
  final int totalMatches;
  final int completedMatches;
}

abstract interface class CompetitionRepository {
  Stream<List<Competition>> watchCompetitions({String? gameId, bool includeArchived = false});

  Stream<List<CompetitionOverviewStats>> watchCompetitionStats({
    String? gameId,
    bool includeArchived = false,
  });

  Future<List<Competition>> listCompetitions({String? gameId, bool includeArchived = false});

  Future<Competition?> findById(String id);

  Stream<Competition?> watchById(String id);

  Future<void> createCompetitionWithParticipants({
    required Competition competition,
    required List<Player> newPlayersToCreate,
    required List<CompetitionParticipant> participants,
    List<SquadMember> squadMembers = const [],
    List<GeneratedMatch> generatedMatches = const [],
    GameModule<dynamic>? gameModule,
  });

  Future<void> updateCompetition(Competition competition);

  Stream<List<ParticipantProfile>> watchParticipants(String competitionId);

  Future<List<ParticipantProfile>> listParticipants(String competitionId);

  Future<void> addParticipant(CompetitionParticipant participant);

  Future<void> updateParticipantStatus(
    String participantId,
    ParticipantStatus status,
  );

  Future<void> removeParticipantIfNoMatches(String participantId);

  Stream<List<StandingRow>> watchStandings(String competitionId);

  Future<List<StandingRow>> listStandings(String competitionId);

  Future<void> addPointAdjustment(PointAdjustment adjustment);

  Future<void> addPointAdjustmentsBatch(List<PointAdjustment> adjustments);

  Future<void> deletePointAdjustmentsByIds(List<String> adjustmentIds);

  Stream<List<PointAdjustment>> watchPointAdjustments(String competitionId);

  Future<List<PointAdjustment>> listPointAdjustments(String competitionId);
}
