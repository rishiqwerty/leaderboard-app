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
                    final soonCount = games.length - activeCount;
                    return '$activeCount live · $soonCount soon';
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
                  final upcoming = games.where((g) => !g.isActive).toList();
                  final primaryActive = activeGames.take(2).toList();
                  final compactActive = activeGames.skip(2).toList();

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
                        ref.read(gameRegistryProvider).findById(game.id)?.isTeamGame ??
                        false;
                    final entryWord = isTeamSport ? 'teams' : 'players';
                    final nouns = compStats.length == 1
                        ? (game.id == 'card_games' ? 'table' : 'tournament')
                        : (game.id == 'card_games' ? 'tables' : 'tournaments');
                    return '${compStats.length} $nouns · $totalPlayers $entryWord';
                  }

                  return Column(
                    children: [
                      ...primaryActive.map(
                        (game) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: VarsityCobaltSpacing.gutterSm,
                          ),
                          child: _ActiveSportCard(
                            game: game,
                            summaryText: summaryFor(game),
                            onTap: () => context.push(
                              '${AppRoutes.competitions}?gameId=${game.id}',
                            ),
                          ),
                        ),
                      ),
                      if (compactActive.isNotEmpty)
                        for (var i = 0; i < compactActive.length; i += 2) ...[
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _SportGridCard(
                                    game: compactActive[i],
                                    summaryText: summaryFor(compactActive[i]),
                                    isAvailable: true,
                                    onTap: () => context.push(
                                      '${AppRoutes.competitions}?gameId=${compactActive[i].id}',
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: VarsityCobaltSpacing.gutterSm,
                                ),
                                Expanded(
                                  child: i + 1 < compactActive.length
                                      ? _SportGridCard(
                                          game: compactActive[i + 1],
                                          summaryText:
                                              summaryFor(compactActive[i + 1]),
                                          isAvailable: true,
                                          onTap: () => context.push(
                                            '${AppRoutes.competitions}?gameId=${compactActive[i + 1].id}',
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                        ],
                      if (upcoming.length >= 2)
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _SportGridCard(
                                  game: upcoming[0],
                                  summaryText: upcoming[0].subtitle,
                                  isAvailable: false,
                                ),
                              ),
                              const SizedBox(
                                width: VarsityCobaltSpacing.gutterSm,
                              ),
                              Expanded(
                                child: _SportGridCard(
                                  game: upcoming[1],
                                  summaryText: upcoming[1].subtitle,
                                  isAvailable: false,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (upcoming.length > 2) ...[
                        const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                        ...upcoming.skip(2).map(
                          (g) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: VarsityCobaltSpacing.gutterSm,
                            ),
                            child: _ComingSoonWideCard(game: g),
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
      child: Material(
        color: cardBg,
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
                          const SizedBox(height: 2),
                          Text(
                            matchResultLine(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VarsityCobaltTypography.labelSm.copyWith(
                              color: scheme.secondaryContainer,
                              fontSize: 10,
                            ),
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
      borderColor: isCompleted
          ? scheme.secondary.withValues(alpha: 0.45)
          : scheme.primary.withValues(alpha: 0.25),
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
    final icon = module != null
        ? iconForGameKey(module.definition.iconKey)
        : Symbols.sports_esports;
    final p1 = p1Profile?.primaryDisplayName(isTeamGame: isTeamGame) ?? 'P1';
    final p2 = p2Profile?.primaryDisplayName(isTeamGame: isTeamGame) ?? 'P2';
    final statusText = switch (bundle.match.status) {
      MatchStatus.inProgress => 'LIVE',
      MatchStatus.completed => 'FULL TIME',
      _ => 'UPCOMING',
    };

    return SurfaceCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: scheme.primary),
          ),
          const SizedBox(width: VarsityCobaltSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$p1 vs $p2',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  '$competitionName · $statusText',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: VarsityCobaltSpacing.gutterSm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: VarsityCobaltSpacing.gutterSm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
            ),
            child: Text(
              cricketDetails != null
                  ? CricketModule().formatScoreSummary(cricketDetails)
                  : '${footballDetails?.side1Goals ?? 0} - ${footballDetails?.side2Goals ?? 0}',
              style: VarsityCobaltTypography.monoSm.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveSportCard extends StatelessWidget {
  const _ActiveSportCard({
    required this.game,
    required this.summaryText,
    required this.onTap,
  });

  final GameDefinition game;
  final String summaryText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      onTap: onTap,
      borderRadius: VarsityCobaltRadii.lg,
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
      borderColor: scheme.primary.withValues(alpha: 0.35),
      elevationShadow: true,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
            ),
            child: Icon(
              iconForGameKey(game.iconKey),
              size: 24,
              color: scheme.onPrimary,
            ),
          ),
          const SizedBox(width: VarsityCobaltSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        game.name,
                        style: textTheme.headlineMedium?.copyWith(fontSize: 18),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                    const StatusPill(
                      label: 'Live',
                      tone: StatusPillTone.success,
                      showDot: true,
                      uppercase: true,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  summaryText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: VarsityCobaltSpacing.gutterSm),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Symbols.arrow_forward,
              size: 18,
              color: scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SportGridCard extends StatelessWidget {
  const _SportGridCard({
    required this.game,
    required this.summaryText,
    required this.isAvailable,
    this.onTap,
  });

  final GameDefinition game;
  final String summaryText;
  final bool isAvailable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final icon = iconForGameKey(game.iconKey);

    final card = SurfaceCard(
      onTap: isAvailable ? onTap : null,
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      borderColor: isAvailable
          ? scheme.primary.withValues(alpha: 0.30)
          : scheme.outlineVariant,
      backgroundColor: isAvailable
          ? scheme.surfaceContainerLowest
          : scheme.surfaceContainerLowest.withValues(alpha: 0.7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isAvailable
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(
                    VarsityCobaltRadii.standard,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isAvailable
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant,
                ),
              ),
              isAvailable
                  ? const StatusPill(
                      label: 'Live',
                      tone: StatusPillTone.success,
                      showDot: true,
                      uppercase: true,
                    )
                  : const StatusPill(
                      label: 'Soon',
                      uppercase: true,
                    ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                game.name,
                style: textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                summaryText,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );

    if (isAvailable) return card;
    return Opacity(opacity: 0.74, child: card);
  }
}

class _ComingSoonWideCard extends StatelessWidget {
  const _ComingSoonWideCard({required this.game});

  final GameDefinition game;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Opacity(
      opacity: 0.74,
      child: SurfaceCard(
        backgroundColor: scheme.surfaceContainerLowest.withValues(alpha: 0.7),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(
                  VarsityCobaltRadii.standard,
                ),
              ),
              child: Icon(
                iconForGameKey(game.iconKey),
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(game.name, style: textTheme.titleMedium),
                  Text(
                    game.subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const StatusPill(label: 'Soon', uppercase: true),
          ],
        ),
      ),
    );
  }
}
