import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../domain/games/game_module.dart';
import '../../domain/models/game_definition.dart';
import '../../domain/models/match_record.dart';
import '../../domain/models/player.dart';
import '../../domain/models/standings.dart';
import '../../domain/repositories/competition_repository.dart';
import '../../domain/services/tournament_winner_service.dart';
import '../../games/football/football_models.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
import '../../ui/widgets/animated_entrance.dart';
import '../../ui/widgets/game_icon.dart';
import '../../ui/widgets/glass_app_bar.dart';
import '../../ui/widgets/participant_avatar.dart';
import '../../ui/widgets/status_pill.dart';
import '../../ui/widgets/tournament_logo.dart';

/// Home Hub matching `docs/design/home_sports_recent_games/code.html`.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime? _lastBackPressAt;

  void _handleHomeBackPress() {
    final now = DateTime.now();
    final recent = _lastBackPressAt != null &&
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
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gamesAsync = ref.watch(gamesCatalogueProvider);
    final statsAsync = ref.watch(allCompetitionStatsProvider);
    final recentAsync = ref.watch(recentMatchBundlesProvider);

    final stats = statsAsync.asData?.value ?? const <CompetitionOverviewStats>[];
    final recentMatches =
        recentAsync.asData?.value ?? const <MatchWithDetails<dynamic>>[];
    final statsByCompId = {for (final s in stats) s.competition.id: s};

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
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
            border: Border.all(
              color: isDark
                  ? scheme.outlineVariant.withValues(alpha: 0.75)
                  : Colors.black.withValues(alpha: 0.08),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md - 1),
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
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.createCompetition),
            icon: const Icon(Symbols.add, size: 16),
            label: const Text('New'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: VarsityCobaltSpacing.gutterMd,
                vertical: VarsityCobaltSpacing.gutterSm,
              ),
              shape: const StadiumBorder(),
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
          // Recent Games Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Recent games',
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                recentMatches.isNotEmpty ? 'Jump back in' : 'Get started',
                style: VarsityCobaltTypography.labelSm.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),

          if (recentMatches.isEmpty) ...[
            StaggeredEntrance(
              index: 0,
              child: _StarterOrActiveTournamentCard(
                stats: stats,
                onCreateTournament: () =>
                    context.push(AppRoutes.createCompetition),
                onOpenCompetition: (id) =>
                    context.push(AppRoutes.competitionDetail(id)),
              ),
            ),
          ] else ...[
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
                onEnterScore: () => context.push(
                  AppRoutes.competitionDetail(
                    recentMatches.first.match.competitionId,
                    tab: 2,
                    matchId: recentMatches.first.match.id,
                  ),
                ),
              ),
            ),
            if (recentMatches.length > 1) ...[
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
              _CompactRecentMatchRow(
                bundle: recentMatches[1],
                competitionName:
                    statsByCompId[recentMatches[1].match.competitionId]
                            ?.competition
                            .name ??
                        'Tournament',
                onTap: () => context.push(
                  AppRoutes.competitionDetail(
                    recentMatches[1].match.competitionId,
                  ),
                ),
              ),
            ],
          ],

          // Active Tournaments Quick Links
          if (stats.isNotEmpty) ...[
            const SizedBox(height: VarsityCobaltSpacing.section),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Your tournaments',
                    style: textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: () => context.push(AppRoutes.competitions),
                  child: const Text('Manage all'),
                ),
              ],
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterXs),
            ...stats.take(3).map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(
                      bottom: VarsityCobaltSpacing.gutterSm,
                    ),
                    child: InkWell(
                      onTap: () => context.push(
                        AppRoutes.competitionDetail(item.competition.id),
                      ),
                      borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                      child: Container(
                        padding:
                            const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLowest,
                          borderRadius:
                              BorderRadius.circular(VarsityCobaltRadii.md),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            TournamentLogo(
                              logoKey: item.competition.logoKey,
                              customLogoPath: item.competition.customLogoPath,
                              fallbackIcon: iconForGameKey(
                                gamesAsync.asData?.value
                                        .where(
                                          (g) => g.id == item.competition.gameId,
                                        )
                                        .firstOrNull
                                        ?.iconKey ??
                                    'sports_esports',
                              ),
                              size: 40,
                            ),
                            const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.competition.name,
                                    style: textTheme.titleMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.competition.isPointsTableOnly
                                        ? 'Points Table · ${item.participantCount} players'
                                        : '${item.competition.format.label} · ${item.participantCount} players',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(
                              label: item.competition.isPointsTableOnly
                                  ? 'TABLE'
                                  : '${item.completedMatches}/${item.totalMatches}',
                              tone: StatusPillTone.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ],

          const SizedBox(height: VarsityCobaltSpacing.section),

          // All Sports Directory ("Choose a sport")
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Choose a sport',
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              gamesAsync.maybeWhen(
                data: (games) {
                  final activeCount = games.where((g) => g.isActive).length;
                  final soonCount = games.length - activeCount;
                  return Text(
                    '$activeCount active · $soonCount soon',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          gamesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Could not load sports: $e'),
            data: (games) {
              final activeGames = games.where((g) => g.isActive).toList();
              final upcoming = games.where((g) => !g.isActive).toList();
              final primaryActive = activeGames.take(2).toList();
              final compactActive = activeGames.skip(2).toList();

              String summaryFor(GameDefinition game) {
                final compStats = stats
                    .where((s) => s.competition.gameId == game.id)
                    .toList();
                final totalPlayers = compStats.fold<int>(
                  0,
                  (sum, item) => sum + item.participantCount,
                );
                final entryWord =
                    game.id == 'football_team' ? 'teams' : 'players';
                return '${compStats.length} tournaments · $totalPlayers $entryWord';
              }

              return Column(
                children: [
                  ...primaryActive.map(
                    (game) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: VarsityCobaltSpacing.gutterMd,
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
                  if (compactActive.isNotEmpty) ...[
                    for (var i = 0; i < compactActive.length; i += 2) ...[
                      Row(
                        children: [
                          Expanded(
                            child: _ActiveCompactSportCard(
                              game: compactActive[i],
                              summaryText: summaryFor(compactActive[i]),
                              onTap: () => context.push(
                                '${AppRoutes.competitions}?gameId=${compactActive[i].id}',
                              ),
                            ),
                          ),
                          const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                          Expanded(
                            child: i + 1 < compactActive.length
                                ? _ActiveCompactSportCard(
                                    game: compactActive[i + 1],
                                    summaryText:
                                        summaryFor(compactActive[i + 1]),
                                    onTap: () => context.push(
                                      '${AppRoutes.competitions}?gameId=${compactActive[i + 1].id}',
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                      const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                    ],
                  ],
                  if (upcoming.length >= 2)
                    Row(
                      children: [
                        Expanded(
                          child: _ComingSoonCompactCard(game: upcoming[0]),
                        ),
                        const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                        Expanded(
                          child: _ComingSoonCompactCard(game: upcoming[1]),
                        ),
                      ],
                    ),
                  if (upcoming.length > 2) ...[
                    const SizedBox(height: VarsityCobaltSpacing.gutterMd),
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
        ],
      ),
      ),
      ),
    );
  }
}

class _StarterOrActiveTournamentCard extends StatelessWidget {
  const _StarterOrActiveTournamentCard({
    required this.stats,
    required this.onCreateTournament,
    required this.onOpenCompetition,
  });

  final List<CompetitionOverviewStats> stats;
  final VoidCallback onCreateTournament;
  final ValueChanged<String> onOpenCompetition;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? scheme.primaryContainer : scheme.primary;
    final subInk = Colors.white.withValues(alpha: 0.85);
    final latest = stats.firstOrNull;

    return Material(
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
              if (latest != null && latest.competition.hasLogo) ...[
                Row(
                  children: [
                    TournamentLogo(
                      logoKey: latest.competition.logoKey,
                      customLogoPath: latest.competition.customLogoPath,
                      size: 40,
                      borderColor: Colors.white.withValues(alpha: 0.3),
                    ),
                    const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                    Expanded(
                      child: Text(
                        latest.competition.name,
                        style: textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ] else
                Text(
                  latest == null
                      ? 'Start your first tournament'
                      : latest.competition.name,
                  style: textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
              const SizedBox(height: VarsityCobaltSpacing.gutterXs),
              Text(
                latest == null
                    ? 'Create a Football, Digital Football, Fighting, Wrestling, or custom 1v1 tournament offline.'
                    : (latest.competition.isPointsTableOnly
                          ? 'Points Table · ${latest.participantCount} players'
                          : '${latest.competition.format.label} · ${latest.participantCount} players · ${latest.completedMatches}/${latest.totalMatches} matches played'),
                style: textTheme.bodySmall?.copyWith(color: subInk),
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

    final details = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    final mp1 = bundle.participants.where((p) => p.slot == 1).firstOrNull;
    final mp2 = bundle.participants.where((p) => p.slot == 2).firstOrNull;
    final p1 = mp1 == null ? null : profileById[mp1.competitionParticipantId];
    final p2 = mp2 == null ? null : profileById[mp2.competitionParticipantId];

    final isLive = bundle.match.status == MatchStatus.inProgress;
    final isTournamentDecidedMatch = tournamentWinner != null &&
        bundle.match.status == MatchStatus.completed &&
        (bundle.match.stage == MatchStage.finalRound ||
            comp?.format == CompetitionFormat.league);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? scheme.primaryContainer : scheme.primary;
    final subInk = Colors.white.withValues(alpha: 0.85);

    final penSuffix = details != null &&
            details.penaltiesSide1 != null &&
            details.penaltiesSide2 != null
        ? ' (${details.penaltiesSide1}-${details.penaltiesSide2}p)'
        : '';
    final shortScore =
        '${details?.side1Goals ?? 0}-${details?.side2Goals ?? 0}$penSuffix';

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
      child: InkWell(
        onTap: isTournamentDecidedMatch ? onOpenTournament : null,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
        child: Padding(
          padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
          child: Column(
            children: [
              Row(
                children: [
                  if (comp != null && comp.hasLogo)
                    TournamentLogo(
                      logoKey: comp.logoKey,
                      customLogoPath: comp.customLogoPath,
                      fallbackIcon: gameIcon,
                      size: 22,
                      borderColor: Colors.white.withValues(alpha: 0.3),
                    )
                  else
                    Icon(
                      gameIcon,
                      size: 16,
                      color: scheme.secondaryContainer,
                    ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterXs),
                  Expanded(
                    child: Text(
                      '$competitionName · $gameLabel'.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VarsityCobaltTypography.labelSm.copyWith(color: subInk),
                    ),
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  StatusPill(
                    label: isLive
                        ? 'LIVE'
                        : (isTournamentDecidedMatch ? 'FINAL' : 'FT'),
                    tone: StatusPillTone.success,
                    uppercase: true,
                  ),
                ],
              ),
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    ParticipantAvatar(
                      shortCode: p1?.player.shortCode ?? 'P1',
                      colorKey: p1?.player.badgeColorKey ?? BadgeColorKey.secondary,
                      avatarKey: p1?.player.avatarKey,
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                    ParticipantNameLabel(
                      name: p1?.primaryDisplayName(isTeamGame: isTeamGame) ??
                          (isTeamGame ? 'Team 1' : 'Player 1'),
                      teamLabel: p1?.secondaryDisplayLabel(isTeamGame: isTeamGame),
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
                child: Row(
                  children: [
                    Text(
                      '${details?.side1Goals ?? 0}',
                      style: VarsityCobaltTypography.scoreLgMobile.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        ':',
                        style: VarsityCobaltTypography.headlineMd.copyWith(
                          color: subInk,
                        ),
                      ),
                    ),
                    Text(
                      '${details?.side2Goals ?? 0}',
                      style: VarsityCobaltTypography.scoreLgMobile.copyWith(
                        color: Colors.white,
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
                      colorKey: p2?.player.badgeColorKey ?? BadgeColorKey.tertiary,
                      avatarKey: p2?.player.avatarKey,
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                    ParticipantNameLabel(
                      name: p2?.primaryDisplayName(isTeamGame: isTeamGame) ??
                          (isTeamGame ? 'Team 2' : 'Player 2'),
                      teamLabel: p2?.secondaryDisplayLabel(isTeamGame: isTeamGame),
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
          Container(
            padding: const EdgeInsets.only(top: VarsityCobaltSpacing.gutterSm),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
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
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.12),
                          ),
                          child: const Text('Tournament'),
                        ),
                      ),
                      const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onEnterScore,
                          style: FilledButton.styleFrom(
                            backgroundColor: scheme.secondaryContainer,
                            foregroundColor: scheme.onSecondaryContainer,
                          ),
                          icon: const Icon(Symbols.arrow_forward, size: 16),
                          label: const Text('Enter Score'),
                        ),
                      ),
                    ],
                  ),
          ),
            ],
          ),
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
    final details = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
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
    final t1 = p1Profile?.secondaryDisplayLabel(isTeamGame: isTeamGame);
    final t2 = p2Profile?.secondaryDisplayLabel(isTeamGame: isTeamGame);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      child: Container(
        padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: scheme.primary,
              ),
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
                  if (t1 != null || t2 != null)
                    Text(
                      '${t1 ?? p1} vs ${t2 ?? p2}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                    ),
                  Text(
                    '$competitionName · ${bundle.match.status == MatchStatus.inProgress ? 'Live' : 'Full Time'}',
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
                '${details?.side1Goals ?? 0} - ${details?.side2Goals ?? 0}',
                style: VarsityCobaltTypography.monoSm.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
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

    return Material(
      color: scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
        child: Container(
          padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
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
                            style: textTheme.headlineMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                        const StatusPill(
                          label: 'Live',
                          tone: StatusPillTone.success,
                          uppercase: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summaryText,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Symbols.arrow_forward,
                  size: 20,
                  color: scheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveCompactSportCard extends StatelessWidget {
  const _ActiveCompactSportCard({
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

    return Material(
      color: scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        child: Container(
          padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(
                        VarsityCobaltRadii.standard,
                      ),
                    ),
                    child: Icon(
                      iconForGameKey(game.iconKey),
                      size: 20,
                      color: scheme.onPrimary,
                    ),
                  ),
                  const StatusPill(
                    label: 'Live',
                    tone: StatusPillTone.success,
                    uppercase: true,
                  ),
                ],
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComingSoonCompactCard extends StatelessWidget {
  const _ComingSoonCompactCard({required this.game});

  final GameDefinition game;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final icon = iconForGameKey(game.iconKey);

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius:
                      BorderRadius.circular(VarsityCobaltRadii.standard),
                ),
                child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
              ),
              const StatusPill(label: 'Soon'),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          Text(
            game.name,
            style: textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            game.subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ComingSoonWideCard extends StatelessWidget {
  const _ComingSoonWideCard({required this.game});

  final GameDefinition game;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
            ),
            child: Icon(
              Symbols.sports_cricket,
              size: 20,
              color: scheme.secondary,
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
          const StatusPill(label: 'Soon'),
        ],
      ),
    );
  }
}
