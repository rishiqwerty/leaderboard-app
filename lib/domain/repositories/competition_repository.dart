import '../games/game_module.dart';
import '../models/competition.dart';
import '../models/player.dart';
import '../models/standings.dart';

abstract interface class CompetitionRepository {
  Stream<List<Competition>> watchCompetitions({String? gameId, bool includeArchived = false});

  Future<List<Competition>> listCompetitions({String? gameId, bool includeArchived = false});

  Future<Competition?> findById(String id);

  Future<void> createCompetitionWithParticipants({
    required Competition competition,
    required List<Player> newPlayersToCreate,
    required List<CompetitionParticipant> participants,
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

  Future<List<PointAdjustment>> listPointAdjustments(String competitionId);
}
