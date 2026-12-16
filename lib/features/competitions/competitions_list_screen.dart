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

    final statsStream = ref.watch(competitionRepositoryProvider).watchCompetitionStats(
          gameId: widget.gameId,
          includeArchived: _showArchived,
        );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: selectedGame?.name ?? 'Competitions',
        subtitle: selectedGame?.subtitle ?? 'Tournaments & leagues',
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
          Padding(
            padding: EdgeInsets.fromLTRB(
              VarsityCobaltSpacing.pageMargin,
              GlassAppBar.screenTopPadding(context),
              VarsityCobaltSpacing.pageMargin,
              VarsityCobaltSpacing.gutterSm,
            ),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Active'),
                  selected: !_showArchived,
                  onSelected: (_) => setState(() => _showArchived = false),
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                FilterChip(
                  label: const Text('Include archived'),
                  selected: _showArchived,
                  onSelected: (_) => setState(() => _showArchived = true),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<CompetitionOverviewStats>>(
              stream: statsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(VarsityCobaltSpacing.pageMargin),
                    child: Column(
                      children: [
                        AppLoadingCard(),
                        SizedBox(height: VarsityCobaltSpacing.gutterSm),
                        AppLoadingCard(),
                      ],
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error loading competitions: ${snapshot.error}'),
                  );
                }

                final items = snapshot.data ?? const [];
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(VarsityCobaltSpacing.pageMargin),
                      child: AppEmptyStateCard(
                        icon: widget.gameId == CricketModule.gameSlug
                            ? Symbols.sports_cricket
                            : Symbols.emoji_events,
                        title: widget.gameId == CricketModule.gameSlug
                            ? 'No cricket matches or cups yet'
                            : 'No competitions yet',
                        subtitle: widget.gameId == CricketModule.gameSlug
                            ? 'Start a quick head-to-head match or organize an NRR cup tournament.'
                            : 'Create a league, groups + knockout cup, or bracket tournament.',
                        action: widget.gameId == CricketModule.gameSlug
                            ? Wrap(
                                alignment: WrapAlignment.center,
                                spacing: VarsityCobaltSpacing.gutterSm,
                                runSpacing: VarsityCobaltSpacing.gutterSm,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () => context.push(
                                      '${AppRoutes.createCompetition}?gameId=${CricketModule.gameSlug}&mode=match',
                                    ),
                                    icon: const Icon(Symbols.sports_cricket, size: 18),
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
                                  widget.gameId == null
                                      ? AppRoutes.createCompetition
                                      : '${AppRoutes.createCompetition}?gameId=${widget.gameId}',
                                ),
                                icon: const Icon(Symbols.add, size: 18),
                                label: const Text('Create Tournament'),
                              ),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    VarsityCobaltSpacing.pageMargin,
                    VarsityCobaltSpacing.gutterSm,
                    VarsityCobaltSpacing.pageMargin,
                    VarsityCobaltSpacing.gutterXl,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final comp = item.competition;
                    final isArchived = comp.status == CompetitionStatus.archived;
                    final matchingGame = gamesAsync.asData?.value
                        .where((g) => g.id == comp.gameId)
                        .firstOrNull;
                    final fallbackIcon = matchingGame != null
                        ? iconForGameKey(matchingGame.iconKey)
                        : Symbols.emoji_events;

                    return SurfaceCard(
                      padding: EdgeInsets.zero,
                      borderColor: isArchived
                          ? scheme.outlineVariant
                          : scheme.primary.withValues(alpha: 0.35),
                      child: ListTile(
                        onTap: () => context.push(
                          AppRoutes.competitionDetail(
                            comp.id,
                            tab: comp.isQuickMatch ? 1 : 0,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: VarsityCobaltSpacing.gutterLg,
                          vertical: VarsityCobaltSpacing.gutterSm,
                        ),
                        leading: Tooltip(
                          message: 'Change tournament logo',
                          child: InkWell(
                            onTap: () => _changeTournamentLogo(
                              context,
                              comp,
                              fallbackIcon,
                            ),
                            borderRadius: BorderRadius.circular(
                              VarsityCobaltRadii.md,
                            ),
                            child: TournamentLogo(
                              logoKey: comp.logoKey,
                              customLogoPath: comp.customLogoPath,
                              fallbackIcon: fallbackIcon,
                              size: 42,
                            ),
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                comp.name,
                                style: Theme.of(context).textTheme.titleMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                            StatusPill(
                              label: comp.isQuickMatch
                                  ? 'Single Match'
                                  : (comp.isPointsTableOnly
                                        ? 'Points Table'
                                        : comp.format.label),
                              tone: isArchived
                                  ? StatusPillTone.neutral
                                  : StatusPillTone.success,
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                comp.isQuickMatch
                                    ? '${item.completedMatches == 1 ? 'Completed' : 'Ready / In progress'} · ${item.participantCount} teams'
                                    : (comp.isPointsTableOnly
                                          ? '${item.participantCount} players · Round-by-round table'
                                          : '${item.participantCount} ${comp.gameId == 'football_team' || comp.gameId == 'cricket' ? 'teams' : 'players'} · ${item.completedMatches}/${item.totalMatches} matches'),
                                style: VarsityCobaltTypography.monoSm.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              if (!comp.isPointsTableOnly &&
                                  item.totalMatches > 0) ...[
                                const SizedBox(height: 6),
                                TournamentProgressBar(
                                  progress:
                                      item.completedMatches / item.totalMatches,
                                  completed:
                                      comp.status == CompetitionStatus.completed,
                                  height: 4,
                                ),
                              ],
                            ],
                          ),
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (action) async {
                            if (action == 'logo') {
                              await _changeTournamentLogo(
                                context,
                                comp,
                                fallbackIcon,
                              );
                            } else if (action == 'archive') {
                              final updated = comp.copyWith(
                                status: isArchived
                                    ? CompetitionStatus.active
                                    : CompetitionStatus.archived,
                                updatedAt: DateTime.now().toUtc(),
                              );
                              await ref
                                  .read(competitionRepositoryProvider)
                                  .updateCompetition(updated);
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
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      ),
    );
  }
}
