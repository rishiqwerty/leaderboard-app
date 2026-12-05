import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../domain/models/game_definition.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
import '../../ui/widgets/glass_app_bar.dart';
import '../../ui/widgets/status_pill.dart';

/// Phase 2 shared platform hub linking Game Catalogue, Tournaments, Players, and Settings/Backup.
/// Phase 4 enriches this screen with the full `home_sports_recent_games` live match card.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final gamesAsync = ref.watch(gamesCatalogueProvider);
    final statsAsync = ref.watch(allCompetitionStatsProvider);
    final playersAsync = ref.watch(activePlayersProvider);

    final stats = statsAsync.asData?.value ?? const [];
    final playerCount = playersAsync.asData?.value.length ?? 0;

    return Scaffold(
      appBar: GlassAppBar(
        title: 'Points Table',
        subtitle: 'Scoreboards & Knockouts',
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
          ),
          child: Icon(
            Symbols.emoji_events,
            size: 20,
            color: scheme.onPrimary,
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
      body: ListView(
        padding: const EdgeInsets.all(VarsityCobaltSpacing.pageMargin),
        children: [
          // Active tournaments quick section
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
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          if (stats.isEmpty)
            Container(
              padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Start your first tournament',
                    style: textTheme.headlineMedium?.copyWith(
                      color: scheme.onPrimary,
                    ),
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                  Text(
                    'Create an EA SPORTS FC 27 league, group cup, or knockout bracket offline.',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                  FilledButton.icon(
                    onPressed: () => context.push(AppRoutes.createCompetition),
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.secondaryContainer,
                      foregroundColor: scheme.onSecondaryContainer,
                    ),
                    icon: const Icon(Symbols.add, size: 18),
                    label: const Text('Create Tournament'),
                  ),
                ],
              ),
            )
          else
            ...stats.take(3).map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: VarsityCobaltSpacing.gutterSm),
                    child: InkWell(
                      onTap: () => context.push(
                        '${AppRoutes.competitions}?gameId=${item.competition.gameId}',
                      ),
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
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.competition.name,
                                    style: textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.competition.format.label} · ${item.participantCount} players',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(
                              label:
                                  '${item.completedMatches}/${item.totalMatches}',
                              tone: StatusPillTone.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

          const SizedBox(height: VarsityCobaltSpacing.section),

          // Platform Directory ("Choose a sport")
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
              const SizedBox(width: VarsityCobaltSpacing.gutterSm),
              Text(
                '$playerCount local players',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          gamesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Could not load sports: $e'),
            data: (games) => Column(
              children: games.map((game) {
                final compCount = stats
                    .where((s) => s.competition.gameId == game.id)
                    .length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: VarsityCobaltSpacing.gutterMd),
                  child: _GameDirectoryCard(
                    game: game,
                    competitionCount: compCount,
                    onTap: game.isActive
                        ? () => context.push(
                              '${AppRoutes.competitions}?gameId=${game.id}',
                            )
                        : null,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameDirectoryCard extends StatelessWidget {
  const _GameDirectoryCard({
    required this.game,
    required this.competitionCount,
    this.onTap,
  });

  final GameDefinition game;
  final int competitionCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final iconData = switch (game.iconKey) {
      'sports_soccer' => Symbols.sports_soccer,
      'sports_basketball' => Symbols.sports_basketball,
      'sports_tennis' => Symbols.sports_tennis,
      'sports_cricket' => Symbols.sports_cricket,
      _ => Symbols.sports_esports,
    };

    return Material(
      color: scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(
        game.isActive ? VarsityCobaltRadii.lg : VarsityCobaltRadii.md,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(
          game.isActive ? VarsityCobaltRadii.lg : VarsityCobaltRadii.md,
        ),
        child: Container(
          padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              game.isActive ? VarsityCobaltRadii.lg : VarsityCobaltRadii.md,
            ),
            border: Border.all(
              color: game.isActive
                  ? scheme.primary.withValues(alpha: 0.4)
                  : scheme.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: game.isActive
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                ),
                child: Icon(
                  iconData,
                  color: game.isActive
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant,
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
                            style: textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                        StatusPill(
                          label: game.isActive ? 'Live' : 'Soon',
                          tone: game.isActive
                              ? StatusPillTone.success
                              : StatusPillTone.neutral,
                          uppercase: game.isActive,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      game.isActive
                          ? '${game.subtitle} · $competitionCount tournaments'
                          : game.subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (game.isActive)
                Icon(Symbols.arrow_forward, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
