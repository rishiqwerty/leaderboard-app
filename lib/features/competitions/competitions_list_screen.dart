import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../domain/models/competition.dart';
import '../../domain/repositories/competition_repository.dart';
import '../../games/cricket/cricket_module.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
import '../../ui/widgets/floating_glass_bottom_nav.dart';
import '../../ui/widgets/game_icon.dart';
import '../../ui/widgets/glass_app_bar.dart';
import '../../ui/widgets/status_pill.dart';
import '../../ui/widgets/surface_card.dart';
import '../../ui/widgets/tournament_logo.dart';

class CompetitionsListScreen extends ConsumerStatefulWidget {
  const CompetitionsListScreen({super.key, this.gameId});

  final String? gameId;

  @override
  ConsumerState<CompetitionsListScreen> createState() =>
      _CompetitionsListScreenState();
}

class _CompetitionsListScreenState
    extends ConsumerState<CompetitionsListScreen> {
  bool _showArchived = false;
  int _activeTab = 0; // 0 = Active / In Progress, 1 = Completed
  late final PageController _pageController = PageController(initialPage: 0);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    final target = index.clamp(0, 1);
    setState(() => _activeTab = target);
    if (_pageController.hasClients && _pageController.page?.round() != target) {
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  bool _isCompletedItem(CompetitionOverviewStats item) {
    final comp = item.competition;
    if (comp.status == CompetitionStatus.completed) return true;
    if (comp.isQuickMatch) return item.completedMatches >= 1;
    if (comp.isPointsTableOnly) return false;
    return item.totalMatches > 0 && item.completedMatches >= item.totalMatches;
  }

  Future<void> _changeTournamentLogo(
    BuildContext context,
    Competition comp,
    IconData fallbackIcon,
  ) async {
    final selection = await TournamentLogoPickerSheet.show(
      context,
      tournamentName: comp.name,
      initialLogoKey: comp.logoKey,
      initialCustomLogoPath: comp.customLogoPath,
      fallbackIcon: fallbackIcon,
    );
    if (selection == null || !mounted) return;

    final updated = comp.copyWithLogo(
      logoKey: selection.logoKey,
      customLogoPath: selection.customLogoPath,
      clearLogo: selection.isEmpty,
      updatedAt: DateTime.now().toUtc(),
    );
    await ref.read(competitionRepositoryProvider).updateCompetition(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            selection.isEmpty
                ? 'Reset ${comp.name} to default logo.'
                : 'Updated logo for ${comp.name}.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final gamesAsync = ref.watch(gamesCatalogueProvider);
    final selectedGame = gamesAsync.asData?.value
        .where((g) => g.id == widget.gameId)
        .firstOrNull;

    final statsStream =
        ref.watch(competitionRepositoryProvider).watchCompetitionStats(
              gameId: widget.gameId,
              includeArchived: _showArchived,
            );

    return StreamBuilder<List<CompetitionOverviewStats>>(
      stream: statsStream,
      builder: (context, snapshot) {
        final allItems = snapshot.data ?? const <CompetitionOverviewStats>[];
        final activeItems = allItems
            .where(
              (i) =>
                  i.competition.status != CompetitionStatus.archived &&
                  !_isCompletedItem(i),
            )
            .toList();
        final completedItems = allItems
            .where(
              (i) =>
                  i.competition.status == CompetitionStatus.archived ||
                  _isCompletedItem(i),
            )
            .toList();
        final baseSubtitle = selectedGame?.subtitle ?? 'Tournaments & matches';

        return Scaffold(
          extendBody: true,
          extendBodyBehindAppBar: true,
          appBar: GlassAppBar(
            title: selectedGame?.name ?? 'Competitions',
            subtitle:
                '$baseSubtitle · ${_activeTab == 0 ? 'Active' : 'Completed'}',
            leading: GlassCircleButton(
              icon: Symbols.arrow_back,
              tooltip: 'Back',
              onPressed: () => context.pop(),
            ),
            actions: [
              if (widget.gameId == CricketModule.gameSlug) ...[
                FilledButton.tonalIcon(
                  onPressed: () => context.push(
                    '${AppRoutes.createCompetition}?gameId=${CricketModule.gameSlug}&mode=match',
                  ),
                  icon: const Icon(Symbols.sports_cricket, size: 16),
                  label: const Text('Match'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: VarsityCobaltSpacing.gutterSm,
                    ),
                  ),
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterXs),
              ],
              GlassCircleButton(
                icon: Symbols.add,
                tooltip: widget.gameId == CricketModule.gameSlug
                    ? 'New cricket tournament'
                    : 'Create tournament',
                filled: true,
                onPressed: () => context.push(
                  widget.gameId == null
                      ? AppRoutes.createCompetition
                      : '${AppRoutes.createCompetition}?gameId=${widget.gameId}',
                ),
              ),
            ],
          ),
          body: SoftHeaderScrollBlend(
            topBarBottomPx:
                MediaQuery.paddingOf(context).top + GlassAppBar.barHeight,
            child: Column(
              children: [
                // Count summary & Archived filter strip
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    VarsityCobaltSpacing.pageMargin,
                    GlassAppBar.screenTopPadding(context),
                    VarsityCobaltSpacing.pageMargin,
                    VarsityCobaltSpacing.gutterXs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _activeTab == 0
                              ? '${activeItems.length} in progress'
                              : '${completedItems.length} finished',
                          style: VarsityCobaltTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                      FilterChip(
                        label: const Text('Include archived'),
                        visualDensity: VisualDensity.compact,
                        selected: _showArchived,
                        onSelected: (v) {
                          setState(() => _showArchived = v);
                          if (v && _activeTab != 1) {
                            _switchTab(1);
                          }
                        },
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: snapshot.connectionState == ConnectionState.waiting &&
                          !snapshot.hasData
                      ? const Padding(
                          padding: EdgeInsets.all(VarsityCobaltSpacing.pageMargin),
                          child: Column(
                            children: [
                              AppLoadingCard(),
                              SizedBox(height: VarsityCobaltSpacing.gutterSm),
                              AppLoadingCard(),
                            ],
                          ),
                        )
                      : snapshot.hasError
                      ? Center(
                          child: Text(
                            'Error loading competitions: ${snapshot.error}',
                          ),
                        )
                      : PageView(
                          controller: _pageController,
                          physics: const BouncingScrollPhysics(),
                          onPageChanged: (idx) {
                            if (_activeTab != idx) {
                              setState(() => _activeTab = idx);
                            }
                          },
                          children: [
                            _CompetitionsSectionList(
                              items: activeItems,
                              isCompletedSection: false,
                              gameIdFilter: widget.gameId,
                              games:
                                  gamesAsync.asData?.value ?? const [],
                              onChangeLogo: _changeTournamentLogo,
                              onToggleArchive: (comp, isArchived) async {
                                final updated = comp.copyWith(
                                  status: isArchived
                                      ? CompetitionStatus.active
                                      : CompetitionStatus.archived,
                                  updatedAt: DateTime.now().toUtc(),
                                );
                                await ref
                                    .read(competitionRepositoryProvider)
                                    .updateCompetition(updated);
                              },
                            ),
                            _CompetitionsSectionList(
                              items: completedItems,
                              isCompletedSection: true,
                              gameIdFilter: widget.gameId,
                              games:
                                  gamesAsync.asData?.value ?? const [],
                              onChangeLogo: _changeTournamentLogo,
                              onToggleArchive: (comp, isArchived) async {
                                final updated = comp.copyWith(
                                  status: isArchived
                                      ? CompetitionStatus.active
                                      : CompetitionStatus.archived,
                                  updatedAt: DateTime.now().toUtc(),
                                );
                                await ref
                                    .read(competitionRepositoryProvider)
                                    .updateCompetition(updated);
                              },
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: FloatingGlassBottomNav(
            currentIndex: _activeTab,
            onSelect: _switchTab,
            items: [
              FloatingGlassBottomNavItem(
                icon: Symbols.scoreboard,
                label: 'Active (${activeItems.length})',
              ),
              FloatingGlassBottomNavItem(
                icon: Symbols.emoji_events,
                label: 'Completed (${completedItems.length})',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CompetitionsSectionList extends StatelessWidget {
  const _CompetitionsSectionList({
    required this.items,
    required this.isCompletedSection,
    required this.gameIdFilter,
    required this.games,
    required this.onChangeLogo,
    required this.onToggleArchive,
  });

  final List<CompetitionOverviewStats> items;
  final bool isCompletedSection;
  final String? gameIdFilter;
  final List<dynamic> games;
  final Future<void> Function(
    BuildContext context,
    Competition comp,
    IconData fallbackIcon,
  ) onChangeLogo;
  final Future<void> Function(Competition comp, bool isArchived) onToggleArchive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            VarsityCobaltSpacing.pageMargin,
            VarsityCobaltSpacing.gutterSm,
            VarsityCobaltSpacing.pageMargin,
            VarsityCobaltSpacing.gutterXl + 88,
          ),
          child: AppEmptyStateCard(
            icon: isCompletedSection
                ? Symbols.emoji_events
                : (gameIdFilter == CricketModule.gameSlug
                      ? Symbols.sports_cricket
                      : Symbols.scoreboard),
            title: isCompletedSection
                ? 'No completed competitions yet'
                : (gameIdFilter == CricketModule.gameSlug
                      ? 'No active cricket matches or cups'
                      : 'No active competitions'),
            subtitle: isCompletedSection
                ? 'Finished tournaments and matches will move here automatically.'
                : 'Start a quick match or create a new tournament to get going.',
            action: isCompletedSection
                ? null
                : (gameIdFilter == CricketModule.gameSlug
                      ? Wrap(
                          alignment: WrapAlignment.center,
                          spacing: VarsityCobaltSpacing.gutterSm,
                          runSpacing: VarsityCobaltSpacing.gutterSm,
                          children: [
                            FilledButton.icon(
                              onPressed: () => context.push(
                                '${AppRoutes.createCompetition}?gameId=${CricketModule.gameSlug}&mode=match',
                              ),
                              icon: const Icon(
                                Symbols.sports_cricket,
                                size: 18,
                              ),
                              label: const Text('Quick Match'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context.push(
                                '${AppRoutes.createCompetition}?gameId=${CricketModule.gameSlug}',
                              ),
                              icon: const Icon(Symbols.emoji_events, size: 18),
                              label: const Text('New Tournament'),
                            ),
                          ],
                        )
                      : FilledButton.icon(
                          onPressed: () => context.push(
                            gameIdFilter == null
                                ? AppRoutes.createCompetition
                                : '${AppRoutes.createCompetition}?gameId=$gameIdFilter',
                          ),
                          icon: const Icon(Symbols.add, size: 18),
                          label: const Text('Create Tournament'),
                        )),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        VarsityCobaltSpacing.pageMargin,
        VarsityCobaltSpacing.gutterXs,
        VarsityCobaltSpacing.pageMargin,
        VarsityCobaltSpacing.gutterXl + 88,
      ),
      itemCount: items.length,
      separatorBuilder: (_, _) =>
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
      itemBuilder: (context, index) {
        final item = items[index];
        final comp = item.competition;
        final isArchived = comp.status == CompetitionStatus.archived;
        final isCompleted = comp.status == CompetitionStatus.completed ||
            (comp.isQuickMatch
                ? item.completedMatches >= 1
                : (!comp.isPointsTableOnly &&
                      item.totalMatches > 0 &&
                      item.completedMatches >= item.totalMatches));
        final matchingGame =
            games.where((g) => g.id == comp.gameId).firstOrNull;
        final fallbackIcon = matchingGame != null
            ? iconForGameKey(matchingGame.iconKey as String)
            : Symbols.emoji_events;
        final accentColor = isArchived
            ? scheme.outlineVariant
            : (isCompleted ? scheme.secondary : scheme.primary);
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return SurfaceCard(
          onTap: () => context.push(
            AppRoutes.competitionDetail(
              comp.id,
              tab: comp.isQuickMatch ? 1 : 0,
            ),
          ),
          padding: EdgeInsets.zero,
          borderRadius: VarsityCobaltRadii.lg,
          elevationShadow: !isArchived,
          borderColor: isCompleted
              ? scheme.secondary.withValues(alpha: 0.45)
              : scheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.45),
          child: Container(
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: accentColor, width: 4)),
            ),
            padding: const EdgeInsets.fromLTRB(
              14,
              12,
              6,
              12,
            ),
            child: Row(
              children: [
                Tooltip(
                  message: 'Change tournament logo',
                  child: InkWell(
                    onTap: () => onChangeLogo(context, comp, fallbackIcon),
                    borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                    child: TournamentLogo(
                      logoKey: comp.logoKey,
                      customLogoPath: comp.customLogoPath,
                      fallbackIcon: fallbackIcon,
                      size: 42,
                    ),
                  ),
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              comp.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: VarsityCobaltSpacing.gutterXs),
                          StatusPill(
                            label: comp.isQuickMatch
                                ? 'Single Match'
                                : (comp.isPointsTableOnly
                                      ? 'Points Table'
                                      : comp.format.label),
                            tone: isArchived
                                ? StatusPillTone.neutral
                                : (isCompleted
                                      ? StatusPillTone.success
                                      : StatusPillTone.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        comp.isQuickMatch
                            ? '${isCompleted ? 'Completed' : 'Ready / In progress'} · ${item.participantCount} teams'
                            : (comp.isPointsTableOnly
                                  ? '${item.participantCount} players · Round-by-round table'
                                  : '${item.participantCount} ${comp.gameId == 'football_team' || comp.gameId == 'cricket' ? 'teams' : 'players'} · ${item.completedMatches}/${item.totalMatches} matches'),
                        style: VarsityCobaltTypography.monoSm.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                      if (!comp.isPointsTableOnly && item.totalMatches > 0) ...[
                        const SizedBox(height: 7),
                        TournamentProgressBar(
                          progress: item.completedMatches / item.totalMatches,
                          completed: isCompleted,
                          height: 4,
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (action) async {
                    if (action == 'logo') {
                      await onChangeLogo(context, comp, fallbackIcon);
                    } else if (action == 'archive') {
                      await onToggleArchive(comp, isArchived);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'logo',
                      child: Text('Change logo'),
                    ),
                    PopupMenuItem(
                      value: 'archive',
                      child: Text(isArchived ? 'Restore' : 'Archive'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
