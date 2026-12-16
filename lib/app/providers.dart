import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/local/app_database.dart';
import '../data/local/game_details_adapter.dart';
import '../data/local/repositories/drift_backup_repository.dart';
import '../data/local/repositories/drift_competition_repository.dart';
import '../data/local/repositories/drift_game_repository.dart';
import '../data/local/repositories/drift_match_repository.dart';
import '../data/local/repositories/drift_player_repository.dart';
import '../data/local/repositories/drift_settings_repository.dart';
import '../domain/games/game_module.dart';
import '../domain/models/app_settings.dart';
import '../domain/models/competition.dart';
import '../domain/models/football_events.dart';
import '../domain/models/game_definition.dart';
import '../domain/models/player.dart';
import '../domain/models/player_career_stats.dart';
import '../domain/models/standings.dart';
import '../domain/repositories/backup_repository.dart';
import '../domain/repositories/competition_repository.dart';
import '../domain/repositories/game_repository.dart';
import '../domain/repositories/match_repository.dart';
import '../domain/repositories/player_repository.dart';
import '../domain/repositories/settings_repository.dart';
import '../domain/services/schedule_generator.dart';
import '../domain/services/tournament_winner_service.dart';
import '../games/cricket/cricket_module.dart';
import '../games/football/football_module.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('appDatabaseProvider must be overridden in main().');
});

final uuidProvider = Provider<Uuid>((ref) => const Uuid());

final scheduleGeneratorProvider = Provider<ScheduleGenerator>(
  (ref) => const ScheduleGenerator(),
);

final tournamentWinnerServiceProvider = Provider<TournamentWinnerService>(
  (ref) => const TournamentWinnerService(),
);

final gameRegistryProvider = Provider<GameRegistry>((ref) {
  return GameRegistry(const [
    FootballTeamModule(),
    FootballModule(),
    TekkenModule(),
    WweModule(),
    CardGameModule(),
    CricketModule(),
    Custom1v1Module(),
  ]);
});

final gameDetailsRegistryProvider = Provider<LocalGameDetailsRegistry>((ref) {
  return LocalGameDetailsRegistry(const [
    FootballLocalDetailsAdapter(gameId: FootballTeamModule.gameSlug),
    FootballLocalDetailsAdapter(gameId: FootballModule.gameSlug),
    FootballLocalDetailsAdapter(gameId: TekkenModule.gameSlug),
    FootballLocalDetailsAdapter(gameId: WweModule.gameSlug),
    FootballLocalDetailsAdapter(gameId: CardGameModule.gameSlug),
    CricketLocalDetailsAdapter(gameId: CricketModule.gameSlug),
    FootballLocalDetailsAdapter(gameId: Custom1v1Module.gameSlug),
  ]);
});

final gameRepositoryProvider = Provider<GameRepository>((ref) {
  return DriftGameRepository(ref.watch(appDatabaseProvider));
});

final playerRepositoryProvider = Provider<PlayerRepository>((ref) {
  return DriftPlayerRepository(ref.watch(appDatabaseProvider));
});

final competitionRepositoryProvider = Provider<CompetitionRepository>((ref) {
  return DriftCompetitionRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(gameDetailsRegistryProvider),
  );
});

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return DriftMatchRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(gameDetailsRegistryProvider),
  );
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return DriftSettingsRepository(ref.watch(appDatabaseProvider));
});

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return DriftBackupRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(gameRegistryProvider),
    ref.watch(matchRepositoryProvider),
  );
});

final appSettingsProvider = StreamProvider<AppSettings>((ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});

final gamesCatalogueProvider = StreamProvider<List<GameDefinition>>((ref) {
  return ref.watch(gameRepositoryProvider).watchGames();
});

final activePlayersProvider = StreamProvider<List<Player>>((ref) {
  return ref.watch(playerRepositoryProvider).watchPlayers(includeArchived: false);
});

final allPlayersProvider = StreamProvider<List<Player>>((ref) {
  return ref.watch(playerRepositoryProvider).watchPlayers(includeArchived: true);
});

final playerCareerStatsProvider =
    StreamProvider<List<PlayerCareerSummary>>((ref) {
  return ref.watch(playerRepositoryProvider).watchPlayerCareerStats();
});

final allCompetitionStatsProvider =
    StreamProvider<List<CompetitionOverviewStats>>((ref) {
  return ref.watch(competitionRepositoryProvider).watchCompetitionStats(
        includeArchived: false,
      );
});

final competitionByIdProvider =
    StreamProvider.family<Competition?, String>((ref, competitionId) {
  return ref.watch(competitionRepositoryProvider).watchById(competitionId);
});

final competitionParticipantsProvider =
    StreamProvider.family<List<ParticipantProfile>, String>((ref, competitionId) {
  return ref.watch(competitionRepositoryProvider).watchParticipants(competitionId);
});

final competitionStandingsProvider =
    StreamProvider.family<List<StandingRow>, String>((ref, competitionId) {
  return ref.watch(competitionRepositoryProvider).watchStandings(competitionId);
});

final competitionMatchBundlesProvider =
    StreamProvider.family<List<MatchWithDetails<dynamic>>, String>(
        (ref, competitionId) {
  return ref
      .watch(matchRepositoryProvider)
      .watchCompetitionMatchBundles(competitionId);
});

final recentMatchBundlesProvider =
    StreamProvider<List<MatchWithDetails<dynamic>>>((ref) {
  return ref.watch(matchRepositoryProvider).watchRecentMatchBundles(limit: 5);
});

final matchGoalEventsProvider =
    StreamProvider.family<List<MatchGoalEvent>, String>((ref, matchId) {
  return ref.watch(matchRepositoryProvider).watchMatchGoalEvents(matchId);
});

final competitionPlayerGoalStatsProvider =
    StreamProvider.family<List<PlayerGoalStat>, String>((ref, competitionId) {
  return ref
      .watch(matchRepositoryProvider)
      .watchCompetitionPlayerGoalStats(competitionId);
});

final competitionPointAdjustmentsProvider =
    StreamProvider.family<List<PointAdjustment>, String>((ref, competitionId) {
  return ref
      .watch(competitionRepositoryProvider)
      .watchPointAdjustments(competitionId);
});
