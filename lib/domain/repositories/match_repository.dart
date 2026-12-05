import '../games/game_module.dart';
import '../models/football_events.dart';
import '../models/match_record.dart';

abstract interface class MatchRepository {
  Stream<List<MatchRecord>> watchCompetitionMatches(String competitionId);

  Stream<List<MatchWithDetails<dynamic>>> watchCompetitionMatchBundles(
    String competitionId,
  );

  Stream<List<MatchWithDetails<dynamic>>> watchRecentMatchBundles({
    int limit = 5,
  });

  Stream<List<MatchGoalEvent>> watchMatchGoalEvents(String matchId);

  Stream<List<PlayerGoalStat>> watchCompetitionPlayerGoalStats(
    String competitionId,
  );

  Future<List<MatchRecord>> listCompetitionMatches(String competitionId);

  Future<List<MatchRecord>> listRecentMatches({int limit = 5});

  Future<MatchRecord?> findMatchById(String matchId);

  Future<List<MatchParticipant>> listMatchParticipants(String matchId);

  Future<void> saveMatchWithDetails<TDetails>({
    required MatchRecord match,
    required List<MatchParticipant> participants,
    required TDetails details,
    required GameModule<TDetails> gameModule,
    List<MatchGoalEvent>? goalEvents,
    int? expectedVersion,
  });

  Future<void> transitionMatchStatus<TDetails>({
    required String matchId,
    required MatchStatus nextStatus,
    required GameModule<TDetails> gameModule,
    String? notes,
  });

  Future<void> rebuildCompetitionStandings<TDetails>({
    required String competitionId,
    required GameModule<TDetails> gameModule,
  });
}
