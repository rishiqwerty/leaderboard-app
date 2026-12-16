import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../domain/games/game_module.dart';
import '../../domain/models/competition.dart';
import '../../domain/models/game_definition.dart';
import '../../domain/models/match_record.dart';
import '../../domain/models/player.dart';
import '../../domain/models/standings.dart';
import '../../domain/repositories/competition_repository.dart';
import '../../domain/services/tournament_winner_service.dart';
import '../../games/cricket/cricket_models.dart';
import '../../games/cricket/cricket_module.dart';
import '../../games/football/football_models.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
import '../../ui/widgets/animated_entrance.dart';
import '../../ui/widgets/game_icon.dart';
import '../../ui/widgets/glass_app_bar.dart';
import '../../ui/widgets/participant_avatar.dart';
import '../../ui/widgets/status_pill.dart';
import '../../ui/widgets/surface_card.dart';
import '../../ui/widgets/tournament_logo.dart';

/// Redesigned Home Hub organizing active play, tournaments, and sports cleanly.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime? _lastBackPressAt;

  void _handleHomeBackPress() {
    final now = DateTime.now();
    final recent =
        _lastBackPressAt != null &&
        now.difference(_lastBackPressAt!) <= const Duration(seconds: 2);
    if (recent) {
      SystemNavigator.pop();
      return;
    }
    _lastBackPressAt = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Press back again to exit'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gamesAsync = ref.watch(gamesCatalogueProvider);
    final statsAsync = ref.watch(allCompetitionStatsProvider);
    final recentAsync = ref.watch(recentMatchBundlesProvider);

    final stats =
        statsAsync.asData?.value ?? const <CompetitionOverviewStats>[];
    final recentMatches =
        recentAsync.asData?.value ?? const <MatchWithDetails<dynamic>>[];
    final statsByCompId = {for (final s in stats) s.competition.id: s};
    final olderMatches =
        recentMatches.length > 1 ? recentMatches.skip(1).take(4).toList() : const <MatchWithDetails<dynamic>>[];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleHomeBackPress();
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(
          title: 'Points Table',
          subtitle: 'Local scoreboards',
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
              border: Border.all(
                color: isDark
                    ? scheme.outlineVariant.withValues(alpha: 0.75)
                    : Colors.black.withValues(alpha: 0.08),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                VarsityCobaltRadii.standard - 1,
              ),
              child: Image.asset(
                'assets/images/app_logo.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          actions: [
            GlassCircleButton(
              icon: Symbols.group,
              tooltip: 'Players directory',
              onPressed: () => context.push(AppRoutes.players),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
            GlassCircleButton(
              icon: Symbols.settings,
              tooltip: 'Settings & backup',
              onPressed: () => context.push(AppRoutes.settings),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
            SizedBox(
              height: 36,
              child: FilledButton.icon(
                onPressed: () => context.push(AppRoutes.createCompetition),
                icon: const Icon(Symbols.add, size: 16),
                label: const Text('New'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: VarsityCobaltSpacing.gutterMd,
                  ),
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ],
        ),
        body: SoftHeaderScrollBlend(
          topBarBottomPx:
              MediaQuery.paddingOf(context).top + GlassAppBar.barHeight,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              VarsityCobaltSpacing.pageMargin,
              GlassAppBar.screenTopPadding(context),
              VarsityCobaltSpacing.pageMargin,
              VarsityCobaltSpacing.gutterXl,
            ),
            children: [
              // B. Recent Games / Continue Playing
              SectionHeader(
                title: 'Recent games',
                trailingText: recentMatches.isNotEmpty
                    ? 'Jump back in'
                    : (stats.isNotEmpty ? 'Continue' : 'Get started'),
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterSm),

              if (recentAsync.isLoading &&
                  !recentAsync.hasValue &&
                  stats.isEmpty)
                const AppLoadingCard(height: 156)
              else if (recentMatches.isEmpty)
                StaggeredEntrance(
                  index: 0,
                  child: _StarterOrActiveTournamentCard(
                    stats: stats,
                    onCreateTournament: () =>
                        context.push(AppRoutes.createCompetition),
                    onOpenCompetition: (id) =>
                        context.push(AppRoutes.competitionDetail(id)),
                  ),
                )
              else
                StaggeredEntrance(
                  index: 0,
                  child: _FeaturedRecentMatchCard(
                    bundle: recentMatches.first,
                    competitionName:
                        statsByCompId[recentMatches.first.match.competitionId]
                                ?.competition
                                .name ??
                            'Tournament',
                    onOpenTournament: () => context.push(
                      AppRoutes.competitionDetail(
                        recentMatches.first.match.competitionId,
                      ),
                    ),
                    onEnterScore: () {
                      final comp =
                          statsByCompId[recentMatches.first.match.competitionId]
                              ?.competition;
                      context.push(
                        AppRoutes.competitionDetail(
                          recentMatches.first.match.competitionId,
                          tab: (comp?.isQuickMatch ?? false) ? 1 : 2,
                          matchId: recentMatches.first.match.id,
                        ),
                      );
                    },
                  ),
                ),

              // C. Your Tournaments
              if (stats.isNotEmpty) ...[
                const SizedBox(height: VarsityCobaltSpacing.section),
                SectionHeader(
                  title: 'Your tournaments',
                  trailingText: 'Manage all',
                  onTrailingTap: () => context.push(AppRoutes.competitions),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                ...stats.take(3).toList().asMap().entries.map((entry) {
                  final idx = entry.key;
                  final item = entry.value;
                  final iconKey =
                      gamesAsync.asData?.value
                          .where((g) => g.id == item.competition.gameId)
                          .firstOrNull
                          ?.iconKey ??
                      'sports_esports';
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: idx == stats.take(3).length - 1
                          ? 0
                          : VarsityCobaltSpacing.gutterSm,
                    ),
                    child: StaggeredEntrance(
                      index: idx + 1,
                      child: _TournamentSummaryCard(
                        item: item,
                        fallbackIcon: iconForGameKey(iconKey),
                        onTap: () => context.push(
                          AppRoutes.competitionDetail(item.competition.id),
                        ),
                      ),
                    ),
                  );
                }),
              ],

              // D. Choose a Sport
              const SizedBox(height: VarsityCobaltSpacing.section),
              SectionHeader(
                title: 'Choose a sport',
                trailingText: gamesAsync.maybeWhen(
                  data: (games) {
                    final activeCount = games.where((g) => g.isActive).length;
                    return '$activeCount sports';
                  },
                  orElse: () => null,
                ),
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterSm),
              gamesAsync.when(
                loading: () => const AppLoadingCard(height: 120),
                error: (e, _) => AppEmptyStateCard(
                  icon: Symbols.error_outline,
                  title: 'Could not load sports',
                  subtitle: '$e',
                ),
                data: (games) {
                  final activeGames = games.where((g) => g.isActive).toList();
                  const spotlightIds = {'football_team', 'cricket'};
                  final spotlightGames = activeGames
                      .where((g) => spotlightIds.contains(g.id))
                      .toList();
                  final directoryGames = activeGames
                      .where((g) => !spotlightIds.contains(g.id))
                      .toList();

                  int countFor(GameDefinition game) => stats
                      .where((s) => s.competition.gameId == game.id)
                      .length;

                  String summaryFor(GameDefinition game) {
                    final compStats = stats
                        .where((s) => s.competition.gameId == game.id)
                        .toList();
                    if (compStats.isEmpty) return game.subtitle;
                    final totalPlayers = compStats.fold<int>(
                      0,
                      (sum, item) => sum + item.participantCount,
                    );
                    final isTeamSport =
                        ref
                            .read(gameRegistryProvider)
                            .findById(game.id)
                            ?.isTeamGame ??
                        false;
                    final entryWord = isTeamSport ? 'teams' : 'players';
                    final nouns = compStats.length == 1
                        ? (game.id == 'card_games' ? 'table' : 'tournament')
                        : (game.id == 'card_games' ? 'tables' : 'tournaments');
                    return '${compStats.length} $nouns · $totalPlayers $entryWord';
                  }

                  return Column(
                    children: [
                      if (spotlightGames.length == 2) ...[
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _FeaturedArenaTile(
                                  game: spotlightGames[0],
                                  summaryText: summaryFor(spotlightGames[0]),
                                  competitionCount: countFor(spotlightGames[0]),
                                  onTap: () => context.push(
                                    '${AppRoutes.competitions}?gameId=${spotlightGames[0].id}',
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: VarsityCobaltSpacing.gutterSm,
                              ),
                              Expanded(
                                child: _FeaturedArenaTile(
                                  game: spotlightGames[1],
                                  summaryText: summaryFor(spotlightGames[1]),
                                  competitionCount: countFor(spotlightGames[1]),
                                  onTap: () => context.push(
                                    '${AppRoutes.competitions}?gameId=${spotlightGames[1].id}',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else if (spotlightGames.length == 1) ...[
                        _FeaturedArenaTile(
                          game: spotlightGames.first,
                          summaryText: summaryFor(spotlightGames.first),
                          competitionCount: countFor(spotlightGames.first),
                          onTap: () => context.push(
                            '${AppRoutes.competitions}?gameId=${spotlightGames.first.id}',
                          ),
                        ),
                      ],
                      if (directoryGames.isNotEmpty) ...[
                        if (spotlightGames.isNotEmpty)
                          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                        _SportDirectoryPanel(
                          games: directoryGames,
                          summaryFor: summaryFor,
                          countFor: countFor,
                          onTapGame: (game) => context.push(
                            '${AppRoutes.competitions}?gameId=${game.id}',
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),

              // E. Recent Match History (older matches after hero)
              if (olderMatches.isNotEmpty) ...[
                const SizedBox(height: VarsityCobaltSpacing.section),
                const SectionHeader(title: 'Recent match history'),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                ...olderMatches.map(
                  (bundle) => Padding(
                    padding: const EdgeInsets.only(
                      bottom: VarsityCobaltSpacing.gutterSm,
                    ),
                    child: _CompactRecentMatchRow(
                      bundle: bundle,
                      competitionName:
                          statsByCompId[bundle.match.competitionId]
                                  ?.competition
                                  .name ??
                              'Tournament',
                      onTap: () => context.push(
                        AppRoutes.competitionDetail(
                          bundle.match.competitionId,
                          tab: (statsByCompId[bundle.match.competitionId]
                                      ?.competition
                                      .isQuickMatch ??
                                  false)
                              ? 1
                              : 0,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StarterOrActiveTournamentCard extends ConsumerWidget {
  const _StarterOrActiveTournamentCard({
    required this.stats,
    required this.onCreateTournament,
    required this.onOpenCompetition,
  });

  final List<CompetitionOverviewStats> stats;
  final VoidCallback onCreateTournament;
  final ValueChanged<String> onOpenCompetition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? scheme.primaryContainer : scheme.primary;
    final subInk = Colors.white.withValues(alpha: 0.86);
    final latest = stats.firstOrNull;
    final isTableOnly = latest?.competition.isPointsTableOnly ?? false;
    final isTeam =
        (latest == null
            ? null
            : ref
                  .read(gameRegistryProvider)
                  .findById(latest.competition.gameId)
                  ?.isTeamGame) ??
        false;
    final entrantWord = isTeam ? 'teams' : 'players';

    return TactileScale(
      onTap: latest == null
          ? onCreateTournament
          : () => onOpenCompetition(latest.competition.id),
      child: Material(
        color: cardBg,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
        child: InkWell(
          onTap: latest == null
              ? onCreateTournament
              : () => onOpenCompetition(latest.competition.id),
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
          child: Padding(
            padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (latest != null && latest.competition.hasLogo) ...[
                      TournamentLogo(
                        logoKey: latest.competition.logoKey,
                        customLogoPath: latest.competition.customLogoPath,
                        size: 40,
                        borderColor: Colors.white.withValues(alpha: 0.3),
                      ),
                      const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            latest == null
                                ? 'Start your first tournament'
                                : latest.competition.name,
                            style: textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            latest == null
                                ? 'Create Football, Digital Football, Fighting, Card Games, or 1v1 brackets offline.'
                                : (isTableOnly
                                      ? 'Points Table · ${latest.participantCount} $entrantWord'
                                      : '${latest.competition.format.label} · ${latest.participantCount} $entrantWord · ${latest.completedMatches}/${latest.totalMatches} matches'),
                            style: textTheme.bodySmall?.copyWith(color: subInk),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                FilledButton.icon(
                  onPressed: latest == null
                      ? onCreateTournament
                      : () => onOpenCompetition(latest.competition.id),
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.secondaryContainer,
                    foregroundColor: scheme.onSecondaryContainer,
                  ),
                  icon: Icon(
                    latest == null ? Symbols.add : Symbols.arrow_forward,
                    size: 18,
                  ),
                  label: Text(
                    latest == null ? 'Create Tournament' : 'Open Tournament',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedRecentMatchCard extends ConsumerWidget {
  const _FeaturedRecentMatchCard({
    required this.bundle,
    required this.competitionName,
    required this.onOpenTournament,
    required this.onEnterScore,
  });

  final MatchWithDetails<dynamic> bundle;
  final String competitionName;
  final VoidCallback onOpenTournament;
  final VoidCallback onEnterScore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final compAsync =
        ref.watch(competitionByIdProvider(bundle.match.competitionId));
    final profilesAsync =
        ref.watch(competitionParticipantsProvider(bundle.match.competitionId));
    final standingsAsync =
        ref.watch(competitionStandingsProvider(bundle.match.competitionId));
    final compMatchesAsync =
        ref.watch(competitionMatchBundlesProvider(bundle.match.competitionId));

    final comp = compAsync.asData?.value;
    final profiles =
        profilesAsync.asData?.value ?? const <ParticipantProfile>[];
    final standings = standingsAsync.asData?.value ?? const <StandingRow>[];
    final compMatches =
        compMatchesAsync.asData?.value ?? const <MatchWithDetails<dynamic>>[];
    final profileById = {for (final p in profiles) p.participant.id: p};

    final registry = ref.read(gameRegistryProvider);
    final module = comp == null ? null : registry.findById(comp.gameId);
    final isTeamGame = module?.isTeamGame ?? false;
    final gameLabel =
        comp == null ? 'Match' : resolveCompetitionGameName(comp, registry);
    final gameIcon = module != null
        ? iconForGameKey(module.definition.iconKey)
        : Symbols.sports_esports;

    TournamentWinner? tournamentWinner;
    if (comp != null && profiles.isNotEmpty && module != null) {
      tournamentWinner = ref.read(tournamentWinnerServiceProvider).resolveWinner(
            competition: comp,
            profiles: profiles,
            standings: standings,
            matches: compMatches,
            gameModule: module,
          );
    }

    final footballDetails = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    final cricketDetails = bundle.details is CricketMatchDetails
        ? bundle.details as CricketMatchDetails
        : null;
    final mp1 = bundle.participants.where((p) => p.slot == 1).firstOrNull;
    final mp2 = bundle.participants.where((p) => p.slot == 2).firstOrNull;
    final p1 = mp1 == null ? null : profileById[mp1.competitionParticipantId];
    final p2 = mp2 == null ? null : profileById[mp2.competitionParticipantId];

    final name1 =
        p1?.primaryDisplayName(isTeamGame: isTeamGame) ??
        (isTeamGame ? 'Team 1' : 'Player 1');
    final name2 =
        p2?.primaryDisplayName(isTeamGame: isTeamGame) ??
        (isTeamGame ? 'Team 2' : 'Player 2');

    final isLive = bundle.match.status == MatchStatus.inProgress;
    final isCompleted = bundle.match.status == MatchStatus.completed;
    final isTournamentDecidedMatch =
        tournamentWinner != null &&
        isCompleted &&
        (bundle.match.stage == MatchStage.finalRound ||
            comp?.format == CompetitionFormat.league);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? scheme.primaryContainer : scheme.primary;
    final subInk = Colors.white.withValues(alpha: 0.85);

    final s1 = cricketDetails != null
        ? cricketDetails.runsForSlot(1)
        : (footballDetails?.side1Goals ?? 0);
    final s2 = cricketDetails != null
        ? cricketDetails.runsForSlot(2)
        : (footballDetails?.side2Goals ?? 0);
    final pen1 = footballDetails?.penaltiesSide1;
    final pen2 = footballDetails?.penaltiesSide2;
    final penSuffix =
        (pen1 != null && pen2 != null) ? ' ($pen1-${pen2}p)' : '';
    final shortScore = cricketDetails != null
        ? CricketModule().formatScoreSummary(cricketDetails)
        : '$s1-$s2$penSuffix';

    final statusLabel = isLive
        ? 'LIVE'
        : (isTournamentDecidedMatch
              ? 'FINAL'
              : (isCompleted ? 'FULL TIME' : 'UPCOMING'));
    final statusTone = isLive
        ? StatusPillTone.success
        : (isCompleted ? StatusPillTone.primary : StatusPillTone.neutral);

    String matchResultLine() {
      if (cricketDetails != null) {
        return CricketModule.describeMatchResult(
          details: cricketDetails,
          team1Name: name1,
          team2Name: name2,
          isCompleted: isCompleted,
        );
      }
      if (!isLive && !isCompleted) {
        return bundle.match.matchLabel ?? bundle.match.stage.label;
      }
      if (s1 > s2) {
        return '$name1 ${isLive ? 'leads' : 'won'} $s1 - $s2';
      }
      if (s2 > s1) {
        return '$name2 ${isLive ? 'leads' : 'won'} $s2 - $s1';
      }
      if (pen1 != null && pen2 != null && pen1 != pen2) {
        final tieWinner = pen1 > pen2 ? name1 : name2;
        final label = module?.defaultTiebreakerLabel ?? 'Penalties';
        return '$tieWinner won on $label ($pen1-$pen2)';
      }
      return 'Level at $s1 - $s2';
    }

    final stageContext =
        bundle.match.matchLabel ?? bundle.match.stage.label;

    return TactileScale(
      onTap: isTournamentDecidedMatch ? onOpenTournament : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              cardBg,
              Color.lerp(cardBg, Colors.black, isDark ? 0.34 : 0.20) ?? cardBg,
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.14),
          ),
          boxShadow: [
            BoxShadow(
              color: cardBg.withValues(alpha: isDark ? 0.35 : 0.22),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
          child: InkWell(
            onTap: isTournamentDecidedMatch ? onOpenTournament : null,
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
          child: Padding(
            padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
            child: Column(
              children: [
                // Top context bar: Tournament logo, Tournament name + Stage, Status
                Row(
                  children: [
                    if (comp != null && comp.hasLogo)
                      TournamentLogo(
                        logoKey: comp.logoKey,
                        customLogoPath: comp.customLogoPath,
                        fallbackIcon: gameIcon,
                        size: 24,
                        borderColor: Colors.white.withValues(alpha: 0.3),
                      )
                    else
                      Icon(
                        gameIcon,
                        size: 16,
                        color: scheme.secondaryContainer,
                      ),
                    const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            competitionName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VarsityCobaltTypography.titleMd.copyWith(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '$gameLabel · $stageContext',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VarsityCobaltTypography.labelSm.copyWith(
                              color: subInk,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                    StatusPill(
                      label: statusLabel,
                      tone: statusTone,
                      showDot: isLive,
                      uppercase: true,
                    ),
                  ],
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterMd),

                // Center matchup + animated scoreboard
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          ParticipantAvatar(
                            shortCode: p1?.player.shortCode ?? 'P1',
                            colorKey:
                                p1?.player.badgeColorKey ??
                                BadgeColorKey.secondary,
                            avatarKey: p1?.player.avatarKey,
                          ),
                          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                          ParticipantNameLabel(
                            name: name1,
                            teamLabel: p1?.secondaryDisplayLabel(
                              isTeamGame: isTeamGame,
                            ),
                            textAlign: TextAlign.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            nameStyle: VarsityCobaltTypography.titleMd.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                            teamStyle: VarsityCobaltTypography.labelSm.copyWith(
                              color: subInk,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VarsityCobaltSpacing.gutterSm,
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (cricketDetails != null) ...[
                                Column(
                                  children: [
                                    Text(
                                      '${cricketDetails.runsForSlot(1)}/${cricketDetails.wicketsForSlot(1)}',
                                      style: VarsityCobaltTypography.titleMd
                                          .copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 20,
                                          ),
                                    ),
                                    Text(
                                      '(${cricketDetails.inningsForSlot(1).oversText})',
                                      style: VarsityCobaltTypography.monoSm
                                          .copyWith(color: subInk, fontSize: 10),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Text(
                                    'vs',
                                    style: VarsityCobaltTypography.labelSm
                                        .copyWith(color: subInk),
                                  ),
                                ),
                                Column(
                                  children: [
                                    Text(
                                      '${cricketDetails.runsForSlot(2)}/${cricketDetails.wicketsForSlot(2)}',
                                      style: VarsityCobaltTypography.titleMd
                                          .copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 20,
                                          ),
                                    ),
                                    Text(
                                      '(${cricketDetails.inningsForSlot(2).oversText})',
                                      style: VarsityCobaltTypography.monoSm
                                          .copyWith(color: subInk, fontSize: 10),
                                    ),
                                  ],
                                ),
                              ] else ...[
                                AnimatedScoreDigit(
                                  score: s1,
                                  style: VarsityCobaltTypography.scoreLgMobile
                                      .copyWith(color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Text(
                                    ':',
                                    style: VarsityCobaltTypography.headlineMd
                                        .copyWith(color: subInk),
                                  ),
                                ),
                                AnimatedScoreDigit(
                                  score: s2,
                                  style: VarsityCobaltTypography.scoreLgMobile
                                      .copyWith(color: Colors.white),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isLive
                                      ? scheme.secondary
                                      : scheme.secondaryContainer,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  matchResultLine(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: VarsityCobaltTypography.labelSm.copyWith(
                                    color: scheme.secondaryContainer,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          ParticipantAvatar(
                            shortCode: p2?.player.shortCode ?? 'P2',
                            colorKey:
                                p2?.player.badgeColorKey ??
                                BadgeColorKey.tertiary,
                            avatarKey: p2?.player.avatarKey,
                          ),
                          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                          ParticipantNameLabel(
                            name: name2,
                            teamLabel: p2?.secondaryDisplayLabel(
                              isTeamGame: isTeamGame,
                            ),
                            textAlign: TextAlign.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            nameStyle: VarsityCobaltTypography.titleMd.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                            teamStyle: VarsityCobaltTypography.labelSm.copyWith(
                              color: subInk,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterMd),

                // Footer: Decided winner summary OR 1 primary + 1 secondary action
                Container(
                  padding: const EdgeInsets.only(
                    top: VarsityCobaltSpacing.gutterSm,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                  ),
                  child: isTournamentDecidedMatch
                      ? Row(
                          children: [
                            Icon(
                              Symbols.emoji_events,
                              size: 18,
                              color: scheme.secondaryContainer,
                            ),
                            const SizedBox(width: VarsityCobaltSpacing.gutterXs),
                            Expanded(
                              child: Text(
                                comp?.format == CompetitionFormat.league
                                    ? 'Winner: ${tournamentWinner.profile.primaryDisplayName(isTeamGame: isTeamGame)} · ${tournamentWinner.summaryLabel.split('·').last.trim()}'
                                    : 'Winner: ${tournamentWinner.profile.primaryDisplayName(isTeamGame: isTeamGame)} · $shortScore',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: VarsityCobaltTypography.titleMd.copyWith(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Icon(
                              Symbols.chevron_right,
                              size: 18,
                              color: subInk,
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: onOpenTournament,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.30),
                                  ),
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.12,
                                  ),
                                ),
                                child: const Text('Tournament'),
                              ),
                            ),
                            const SizedBox(
                              width: VarsityCobaltSpacing.gutterSm,
                            ),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: onEnterScore,
                                style: FilledButton.styleFrom(
                                  backgroundColor: scheme.secondaryContainer,
                                  foregroundColor: scheme.onSecondaryContainer,
                                ),
                                icon: const Icon(
                                  Symbols.arrow_forward,
                                  size: 16,
                                ),
                                label: Text(
                                  isLive ? 'Update Score' : 'Enter Score',
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _TournamentSummaryCard extends ConsumerWidget {
  const _TournamentSummaryCard({
    required this.item,
    required this.fallbackIcon,
    required this.onTap,
  });

  final CompetitionOverviewStats item;
  final IconData fallbackIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final comp = item.competition;
    final isTableOnly = comp.isPointsTableOnly;
    final isCompleted = comp.status == CompetitionStatus.completed;
    final isTeam =
        ref.read(gameRegistryProvider).findById(comp.gameId)?.isTeamGame ??
        false;
    final entrantWord = isTeam ? 'teams' : 'players';

    final matches =
        ref
            .watch(competitionMatchBundlesProvider(comp.id))
            .asData
            ?.value ??
        const <MatchWithDetails<dynamic>>[];
    final profiles =
        ref.watch(competitionParticipantsProvider(comp.id)).asData?.value ??
        const <ParticipantProfile>[];
    final standings =
        ref.watch(competitionStandingsProvider(comp.id)).asData?.value ??
        const <StandingRow>[];
    final profileById = {for (final p in profiles) p.participant.id: p};

    final formatIcon = comp.isQuickMatch
        ? Symbols.sports_cricket
        : switch (comp.isPointsTableOnly ? null : comp.format) {
            null => Symbols.playing_cards,
            CompetitionFormat.knockout => Symbols.account_tree,
            CompetitionFormat.groupsKnockout => Symbols.workspaces,
            CompetitionFormat.league => Symbols.leaderboard,
          };
    final formatLabel = comp.isQuickMatch
        ? 'Single Match'
        : (isTableOnly ? 'Points Table' : comp.format.label);
    final progress =
        item.totalMatches > 0
            ? (item.completedMatches / item.totalMatches).clamp(0.0, 1.0)
            : (isCompleted ? 1.0 : 0.0);

    String? activityText;
    if (isCompleted && standings.isNotEmpty) {
      final champ = profileById[standings.first.competitionParticipantId];
      if (champ != null) {
        activityText =
            'Champion: ${champ.primaryDisplayName(isTeamGame: isTeam)}';
      }
    } else if (isTableOnly) {
      final maxRounds = standings.fold<int>(
        0,
        (mx, row) => row.played > mx ? row.played : mx,
      );
      activityText = maxRounds > 0
          ? '$maxRounds round${maxRounds == 1 ? '' : 's'} logged'
          : (comp.isLowestScoreWins ? 'Lowest score wins' : 'Highest score wins');
    } else if (matches.isNotEmpty) {
      final live = matches
          .where((m) => m.match.status == MatchStatus.inProgress)
          .firstOrNull;
      final next =
          live ??
          matches
              .where(
                (m) =>
                    m.match.status == MatchStatus.scheduled &&
                    m.participants.length == 2,
              )
              .firstOrNull;
      if (next != null && next.participants.length == 2) {
        final mp1 = next.participants.where((p) => p.slot == 1).firstOrNull;
        final mp2 = next.participants.where((p) => p.slot == 2).firstOrNull;
        final n1 = mp1 == null
            ? null
            : profileById[mp1.competitionParticipantId]?.primaryDisplayName(
                isTeamGame: isTeam,
              );
        final n2 = mp2 == null
            ? null
            : profileById[mp2.competitionParticipantId]?.primaryDisplayName(
                isTeamGame: isTeam,
              );
        if (n1 != null && n2 != null) {
          activityText = live != null ? 'Live: $n1 vs $n2' : 'Next: $n1 vs $n2';
        }
      }
    }

    return SurfaceCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      borderColor: isCompleted
          ? scheme.secondary.withValues(alpha: 0.45)
          : scheme.primary.withValues(alpha: 0.25),
      child: Container(
        padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: isCompleted ? scheme.secondary : scheme.primary,
              width: 4,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          Row(
            children: [
              TournamentLogo(
                logoKey: comp.logoKey,
                customLogoPath: comp.customLogoPath,
                fallbackIcon: fallbackIcon,
                size: 40,
              ),
              const SizedBox(width: VarsityCobaltSpacing.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comp.name,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          formatIcon,
                          size: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '$formatLabel · ${item.participantCount} $entrantWord',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: VarsityCobaltSpacing.gutterSm),
              StatusPill(
                label: isCompleted ? 'Completed' : 'Active',
                tone: isCompleted
                    ? StatusPillTone.success
                    : StatusPillTone.primary,
                showDot: !isCompleted,
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          if (!isTableOnly && item.totalMatches > 0) ...[
            TournamentProgressBar(
              progress: progress,
              completed: isCompleted,
            ),
            const SizedBox(height: 6),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isTableOnly
                    ? 'Round-by-round table'
                    : '${item.completedMatches}/${item.totalMatches}',
                style: VarsityCobaltTypography.monoSm.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
              if (activityText != null)
                Flexible(
                  child: Text(
                    activityText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: textTheme.bodySmall?.copyWith(
                      color: isCompleted ? scheme.secondary : scheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

class _CompactRecentMatchRow extends ConsumerWidget {
  const _CompactRecentMatchRow({
    required this.bundle,
    required this.competitionName,
    required this.onTap,
  });

  final MatchWithDetails<dynamic> bundle;
  final String competitionName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final profilesAsync =
        ref.watch(competitionParticipantsProvider(bundle.match.competitionId));
    final profileById = {
      for (final p in (profilesAsync.asData?.value ?? const <ParticipantProfile>[]))
        p.participant.id: p,
    };
    final footballDetails = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    final cricketDetails = bundle.details is CricketMatchDetails
        ? bundle.details as CricketMatchDetails
        : null;
    final mp1 = bundle.participants.where((p) => p.slot == 1).firstOrNull;
    final mp2 = bundle.participants.where((p) => p.slot == 2).firstOrNull;
    final p1Profile =
        mp1 == null ? null : profileById[mp1.competitionParticipantId];
    final p2Profile =
        mp2 == null ? null : profileById[mp2.competitionParticipantId];
    final comp = ref
        .watch(competitionByIdProvider(bundle.match.competitionId))
        .asData
        ?.value;
    final module = comp == null
        ? null
        : ref.read(gameRegistryProvider).findById(comp.gameId);
    final isTeamGame = module?.isTeamGame ?? false;
    final p1 = p1Profile?.primaryDisplayName(isTeamGame: isTeamGame) ?? 'P1';
    final p2 = p2Profile?.primaryDisplayName(isTeamGame: isTeamGame) ?? 'P2';
    final isLive = bundle.match.status == MatchStatus.inProgress;
    final isCompleted = bundle.match.status == MatchStatus.completed;
    final leftLabel = isLive
        ? (footballDetails?.minuteMark != null
              ? "${footballDetails!.minuteMark}'"
              : 'LIVE')
        : (isCompleted ? 'FT' : 'UP');
    final s1Text = cricketDetails != null
        ? '${cricketDetails.runsForSlot(1)}/${cricketDetails.wicketsForSlot(1)}'
        : '${footballDetails?.side1Goals ?? 0}';
    final s2Text = cricketDetails != null
        ? '${cricketDetails.runsForSlot(2)}/${cricketDetails.wicketsForSlot(2)}'
        : '${footballDetails?.side2Goals ?? 0}';

    return SurfaceCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: VarsityCobaltSpacing.gutterMd,
          vertical: VarsityCobaltSpacing.gutterMd,
        ),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: isLive
                  ? scheme.secondary
                  : (isCompleted ? scheme.primary : scheme.outlineVariant),
              width: 4,
            ),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(
                leftLabel,
                style: VarsityCobaltTypography.monoSm.copyWith(
                  color: isLive ? scheme.secondary : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (p1Profile != null) ...[
                        ParticipantAvatar(
                          shortCode: p1Profile.player.shortCode,
                          colorKey: p1Profile.player.badgeColorKey,
                          avatarKey: p1Profile.player.avatarKey,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          p1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      Text(
                        s1Text,
                        style: VarsityCobaltTypography.monoMd.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isLive ? scheme.secondary : scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      if (p2Profile != null) ...[
                        ParticipantAvatar(
                          shortCode: p2Profile.player.shortCode,
                          colorKey: p2Profile.player.badgeColorKey,
                          avatarKey: p2Profile.player.avatarKey,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          p2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      Text(
                        s2Text,
                        style: VarsityCobaltTypography.monoMd.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isLive ? scheme.secondary : scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    competitionName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontSize: 11,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
            Icon(
              Symbols.chevron_right,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedArenaTile extends StatelessWidget {
  const _FeaturedArenaTile({
    required this.game,
    required this.summaryText,
    required this.competitionCount,
    required this.onTap,
  });

  final GameDefinition game;
  final String summaryText;
  final int competitionCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SurfaceCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      borderRadius: VarsityCobaltRadii.lg,
      elevationShadow: true,
      borderColor: scheme.outlineVariant.withValues(alpha: isDark ? 0.38 : 0.45),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _FieldMotifPainter(
                    gameId: game.id,
                    color: scheme.primary.withValues(
                      alpha: isDark ? 0.11 : 0.07,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(
                            alpha: isDark ? 0.16 : 0.10,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          iconForGameKey(game.iconKey),
                          size: 21,
                          color: scheme.primary,
                        ),
                      ),
                      if (competitionCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(
                              VarsityCobaltRadii.full,
                            ),
                          ),
                          child: Text(
                            '$competitionCount',
                            style: VarsityCobaltTypography.monoSm.copyWith(
                              color: scheme.onSecondaryContainer,
                              fontWeight: FontWeight.w800,
                              fontSize: 10.5,
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Icon(
                            Symbols.arrow_forward,
                            size: 16,
                            color: scheme.outline,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        summaryText,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontSize: 11.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldMotifPainter extends CustomPainter {
  const _FieldMotifPainter({required this.gameId, required this.color});

  final String gameId;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    if (gameId == 'cricket') {
      // Subtle popping crease + three stumps silhouette in bottom-right corner
      final baseY = size.height * 0.92;
      final rightX = size.width * 0.94;
      canvas.drawLine(
        Offset(size.width * 0.56, size.height * 0.68),
        Offset(rightX, size.height * 0.68),
        paint,
      );
      for (var i = 0; i < 3; i++) {
        final x = size.width * (0.72 + i * 0.065);
        canvas.drawLine(
          Offset(x, size.height * 0.44),
          Offset(x, baseY),
          paint,
        );
      }
      canvas.drawCircle(
        Offset(size.width * 0.85, size.height * 0.86),
        size.width * 0.24,
        paint,
      );
    } else {
      // Minimalist football pitch center circle & arc in bottom-right corner
      final center = Offset(size.width * 0.86, size.height * 0.78);
      canvas.drawCircle(center, size.width * 0.26, paint);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: size.width * 0.42),
        math.pi,
        math.pi * 0.55,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FieldMotifPainter oldDelegate) =>
      oldDelegate.gameId != gameId || oldDelegate.color != color;
}

class _SportDirectoryPanel extends StatelessWidget {
  const _SportDirectoryPanel({
    required this.games,
    required this.summaryFor,
    required this.countFor,
    required this.onTapGame,
  });

  final List<GameDefinition> games;
  final String Function(GameDefinition game) summaryFor;
  final int Function(GameDefinition game) countFor;
  final ValueChanged<GameDefinition> onTapGame;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SurfaceCard(
      padding: EdgeInsets.zero,
      borderRadius: VarsityCobaltRadii.lg,
      borderColor: scheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              VarsityCobaltSpacing.gutterMd,
              11,
              VarsityCobaltSpacing.gutterMd,
              9,
            ),
            child: Row(
              children: [
                Text(
                  'CONSOLE, 1V1 & TABLETOP',
                  style: VarsityCobaltTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 10,
                    letterSpacing: 0.9,
                  ),
                ),
                const Spacer(),
                Text(
                  '${games.length} modes',
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.25),
          ),
          for (var i = 0; i < games.length; i++) ...[
            _SportDirectoryRow(
              game: games[i],
              summaryText: summaryFor(games[i]),
              competitionCount: countFor(games[i]),
              onTap: () => onTapGame(games[i]),
            ),
            if (i < games.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                indent: 62,
                color: scheme.outlineVariant.withValues(alpha: 0.22),
              ),
          ],
        ],
      ),
    );
  }
}

class _SportDirectoryRow extends StatelessWidget {
  const _SportDirectoryRow({
    required this.game,
    required this.summaryText,
    required this.competitionCount,
    required this.onTap,
  });

  final GameDefinition game;
  final String summaryText;
  final int competitionCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: VarsityCobaltSpacing.gutterMd,
          vertical: 12,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                iconForGameKey(game.iconKey),
                size: 18,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.name,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    summaryText,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
            if (competitionCount > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
                ),
                child: Text(
                  '$competitionCount',
                  style: VarsityCobaltTypography.monoSm.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
            Icon(
              Symbols.chevron_right,
              size: 18,
              color: scheme.outline,
            ),
          ],
        ),
      ),
    );
  }
}
