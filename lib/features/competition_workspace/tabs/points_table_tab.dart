import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../app/providers.dart';
import '../../../domain/games/game_module.dart';
import '../../../domain/models/competition.dart';
import '../../../domain/models/football_events.dart';
import '../../../domain/models/match_record.dart';
import '../../../domain/models/player.dart';
import '../../../domain/models/standings.dart';
import '../../../games/cricket/cricket_models.dart';
import '../../../games/cricket/cricket_module.dart';
import '../../../games/football/football_models.dart';
import '../../../ui/theme/varsity_cobalt_tokens.dart';
import '../../../ui/widgets/glass_app_bar.dart';
import '../../../ui/widgets/participant_avatar.dart';
import '../widgets/card_round_sheet.dart';

class PointsTableTab extends ConsumerStatefulWidget {
  const PointsTableTab({
    super.key,
    required this.competition,
    required this.profiles,
    required this.standings,
  });

  final Competition competition;
  final List<ParticipantProfile> profiles;
  final List<StandingRow> standings;

  @override
  ConsumerState<PointsTableTab> createState() => _PointsTableTabState();
}

class _PointsTableTabState extends ConsumerState<PointsTableTab> {
  String _activeGroup = 'all';
  String _sortBy = 'pts';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (!widget.competition.format.hasStandingsTable) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Symbols.account_tree, size: 40, color: scheme.primary),
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
              Text('Knockout-only tournament', style: textTheme.titleMedium),
              const SizedBox(height: VarsityCobaltSpacing.gutterXs),
              Text(
                'Switch to the Bracket or Matches tab to view ties and scores.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    final profileById = {
      for (final p in widget.profiles) p.participant.id: p,
    };
    final groups = widget.profiles
        .map((p) => p.participant.groupLabel)
        .whereType<String>()
        .where((g) => g.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    final isTableOnly = widget.competition.isPointsTableOnly;
    final isCricket = widget.competition.gameId == CricketModule.gameSlug;
    final lowestWins = widget.competition.isLowestScoreWins;
    final isLocked =
        widget.competition.isScoreLockedAt(DateTime.now().toUtc());
    final filtered = widget.standings.where((row) {
      if (_activeGroup == 'all') return true;
      return profileById[row.competitionParticipantId]?.participant.groupLabel ==
          _activeGroup;
    }).toList();

    filtered.sort((a, b) {
      if (!isTableOnly && _sortBy == 'gd') {
        if (isCricket) {
          final nrrA = (a.gameStats['nrr'] ?? 0).toDouble();
          final nrrB = (b.gameStats['nrr'] ?? 0).toDouble();
          final cmp = nrrB.compareTo(nrrA);
          if (cmp != 0) return cmp;
        } else {
          final gdA = (a.gameStats['gd'] ?? 0).toInt();
          final gdB = (b.gameStats['gd'] ?? 0).toInt();
          final cmp = gdB.compareTo(gdA);
          if (cmp != 0) return cmp;
        }
      }
      final ptsCmp =
          lowestWins ? a.points.compareTo(b.points) : b.points.compareTo(a.points);
      if (ptsCmp != 0) return ptsCmp;
      return a.rank.compareTo(b.rank);
    });

    final cutoff = widget.competition.qualificationCutoff;
    final module = ref
        .read(gameRegistryProvider)
        .requireById(widget.competition.gameId);
    final isTeamGame = module.isTeamGame;
    final scoreUnit = module.scoreUnitFor(widget.competition);
    final footballConfig = isCricket
        ? null
        : FootballScoringConfig.fromJson(widget.competition.scoringConfigJson);
    final cricketConfig = isCricket
        ? CricketScoringConfig.fromJson(widget.competition.scoringConfigJson)
        : null;
    final playerGoalStats = (isTeamGame && !isCricket)
        ? (ref
                .watch(
                  competitionPlayerGoalStatsProvider(widget.competition.id),
                )
                .asData
                ?.value ??
            const <PlayerGoalStat>[])
        : const <PlayerGoalStat>[];
    final cricketLeaders = isCricket
        ? _aggregateCricketLeaders(
            ref
                    .watch(
                      competitionMatchBundlesProvider(widget.competition.id),
                    )
                    .asData
                    ?.value ??
                const [],
            profileById,
          )
        : null;
    final squadPlayerLookup = <String, ({Player player, String teamName})>{
      for (final p in widget.profiles)
        for (final m in p.squadMembers)
          m.id: (player: m, teamName: p.primaryLabel),
    };

    // Top scorers derived from Goals For (GF) in 1v1 FC 27 competitions.
    final topScorers = (!isTeamGame && !isTableOnly)
        ? ([...widget.standings]
            ..sort((a, b) => (b.gameStats['gf'] ?? 0)
                .toInt()
                .compareTo((a.gameStats['gf'] ?? 0).toInt())))
        : const <StandingRow>[];
    final adjustments = isTableOnly
        ? (ref
                .watch(
                  competitionPointAdjustmentsProvider(widget.competition.id),
                )
                .asData
                ?.value ??
            const <PointAdjustment>[])
        : const <PointAdjustment>[];

    return ListView(
      padding: EdgeInsets.fromLTRB(
        VarsityCobaltSpacing.pageMargin,
        GlassAppBar.nestedTabTopPadding(context),
        VarsityCobaltSpacing.pageMargin,
        VarsityCobaltSpacing.gutterXl + 88,
      ),
      children: [
        if (isTableOnly) ...[
          Row(
            children: [
              if (!isLocked)
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => showLogCardRoundSheet(
                      context: context,
                      ref: ref,
                      competition: widget.competition,
                      profiles: widget.profiles,
                      standings: widget.standings,
                    ),
                    icon: const Icon(Symbols.add_task, size: 18),
                    label: const Text('Log Round Scores'),
                  ),
                ),
              if (!isLocked) const SizedBox(width: VarsityCobaltSpacing.gutterSm),
              if (!isLocked ||
                  widget.competition.status != CompetitionStatus.completed)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => toggleFinishPointsTable(
                      context: context,
                      ref: ref,
                      competition: widget.competition,
                    ),
                    icon: Icon(
                      widget.competition.status == CompetitionStatus.completed
                          ? Symbols.lock_open
                          : Symbols.emoji_events,
                      size: 18,
                    ),
                    label: Text(
                      widget.competition.status == CompetitionStatus.completed
                          ? 'Reopen Table'
                          : 'Crown Winner',
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
        ] else ...[
          // Filter & Sort Controls
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChipPill(
                        label: 'All (${widget.standings.length})',
                        selected: _activeGroup == 'all',
                        onTap: () => setState(() => _activeGroup = 'all'),
                      ),
                      ...groups.map(
                        (g) => Padding(
                          padding: const EdgeInsets.only(
                            left: VarsityCobaltSpacing.gutterXs,
                          ),
                          child: _FilterChipPill(
                            label: 'Group $g',
                            selected: _activeGroup == g,
                            onTap: () => setState(() => _activeGroup = g),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: VarsityCobaltSpacing.gutterSm),
              InkWell(
                onTap: () {
                  setState(() => _sortBy = _sortBy == 'pts' ? 'gd' : 'pts');
                },
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: VarsityCobaltSpacing.gutterSm,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest,
                    borderRadius:
                        BorderRadius.circular(VarsityCobaltRadii.standard),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Symbols.swap_vert, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        _sortBy == 'gd'
                            ? (isCricket ? 'NRR' : 'GD')
                            : 'PTS',
                        style: VarsityCobaltTypography.labelSm.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
        ],

        // Full Standings Table
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
            border: Border.all(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: VarsityCobaltSpacing.gutterMd,
                  vertical: VarsityCobaltSpacing.gutterSm,
                ),
                color: scheme.surfaceContainerLow,
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(
                        '#',
                        style: VarsityCobaltTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        isTeamGame ? 'TEAM' : 'PLAYER',
                        style: VarsityCobaltTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    _TableHeaderCell(isTableOnly ? 'RNDS' : 'MP', scheme.onSurfaceVariant, width: isTableOnly ? 38 : 28),
                    _TableHeaderCell(isTableOnly ? 'BEST' : 'W', scheme.onSurfaceVariant, width: isTableOnly ? 38 : 28),
                    if (!isTableOnly) ...[
                      _TableHeaderCell(isCricket ? 'T' : 'D', scheme.onSurfaceVariant),
                      _TableHeaderCell(
                        isCricket ? 'NRR' : 'GD',
                        scheme.onSurfaceVariant,
                        width: isCricket ? 48 : 34,
                      ),
                    ],
                    _TableHeaderCell('PTS', scheme.primary, width: isTableOnly ? 44 : 28),
                  ],
                ),
              ),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
                  child: Text(
                    'No participants in this view yet.',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                ...filtered.asMap().entries.map((entry) {
                  final rank = entry.key + 1;
                  final row = entry.value;
                  final profile = profileById[row.competitionParticipantId];
                  final isQualifying = cutoff != null &&
                      rank <= (_activeGroup == 'all' ? cutoff : (cutoff / 2).ceil());
                  final gd = (row.gameStats['gd'] ?? 0).toInt();
                  final nrr = (row.gameStats['nrr'] ?? 0).toDouble();
                  final gdText = isCricket
                      ? formatNetRunRate(nrr)
                      : (gd > 0 ? '+$gd' : '$gd');
                  final gdColor = isCricket
                      ? (nrr > 0.0005
                            ? scheme.secondary
                            : (nrr < -0.0005
                                  ? scheme.error
                                  : scheme.onSurfaceVariant))
                      : (gd > 0
                            ? scheme.secondary
                            : (gd < 0 ? scheme.error : scheme.onSurfaceVariant));

                  return InkWell(
                    onTap: profile == null
                        ? null
                        : () => _showParticipantStatsSheet(
                              context,
                              profile,
                              row,
                            ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VarsityCobaltSpacing.gutterMd,
                        vertical: VarsityCobaltSpacing.gutterMd,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: scheme.surfaceContainer),
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: 20,
                                height: 20,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isQualifying
                                      ? scheme.secondaryContainer
                                      : scheme.surfaceContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$rank',
                                  style: VarsityCobaltTypography.monoSm.copyWith(
                                    fontSize: 11,
                                    color: isQualifying
                                        ? scheme.onSecondaryContainer
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                if (profile != null) ...[
                                  ParticipantAvatar(
                                    shortCode: profile.player.shortCode,
                                    colorKey: profile.player.badgeColorKey,
                                    avatarKey: profile.player.avatarKey,
                                    size: 24,
                                  ),
                                  const SizedBox(
                                    width: VarsityCobaltSpacing.gutterSm,
                                  ),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ParticipantNameLabel(
                                        name: profile?.primaryLabel ?? 'Player',
                                        teamLabel: profile?.secondaryLabel,
                                      ),
                                      if (row.recentForm.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        _FormDots(form: row.recentForm),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _TableNumCell('${row.played}', scheme.onSurfaceVariant, width: isTableOnly ? 38 : 28),
                          _TableNumCell('${row.wins}', scheme.onSurfaceVariant, width: isTableOnly ? 38 : 28),
                          if (!isTableOnly) ...[
                            _TableNumCell('${row.draws}', scheme.onSurfaceVariant),
                            _TableNumCell(
                              gdText,
                              gdColor,
                              width: isCricket ? 48 : 34,
                            ),
                          ],
                          _TableNumCell(
                            row.points == row.points.roundToDouble()
                                ? '${row.points.toInt()}'
                                : row.points.toStringAsFixed(1),
                            scheme.onSurface,
                            bold: true,
                            width: isTableOnly ? 44 : 28,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterSm),

        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (cutoff != null)
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: scheme.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterXs),
                  Text(
                    'Top $cutoff qualify',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              )
            else
              const SizedBox.shrink(),
            Text(
              isTableOnly
                  ? (lowestWins ? 'Lowest score wins · $scoreUnit' : 'Highest score wins · $scoreUnit')
                  : (isCricket
                        ? 'W=${cricketConfig!.winPoints.toInt()} · T=${cricketConfig.drawPoints.toInt()}'
                        : 'W=${footballConfig!.winPoints.toInt()} · D=${footballConfig.drawPoints.toInt()}'),
              style: VarsityCobaltTypography.monoSm.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),

        if (isTableOnly && adjustments.isNotEmpty) ...[
          const SizedBox(height: VarsityCobaltSpacing.section),
          Text('Round log', style: textTheme.titleMedium),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          ..._buildRoundHistoryCards(
            context,
            scheme,
            textTheme,
            adjustments,
            profileById,
            module,
            isLocked: isLocked,
          ),
        ],

        // Cricket batting & bowling leaders
        if (isCricket && cricketLeaders != null && (cricketLeaders.batters.isNotEmpty || cricketLeaders.bowlers.isNotEmpty)) ...[
          if (cricketLeaders.batters.isNotEmpty) ...[
            const SizedBox(height: VarsityCobaltSpacing.section),
            _buildCricketLeaderSection(
              context,
              scheme: scheme,
              textTheme: textTheme,
              title: 'Top run scorers',
              headerRight: 'RUNS · BALLS',
              rows: cricketLeaders.batters.take(5).toList(),
            ),
          ],
          if (cricketLeaders.bowlers.isNotEmpty) ...[
            const SizedBox(height: VarsityCobaltSpacing.section),
            _buildCricketLeaderSection(
              context,
              scheme: scheme,
              textTheme: textTheme,
              title: 'Top wicket takers',
              headerRight: 'WKTS · ECON',
              rows: cricketLeaders.bowlers.take(5).toList(),
            ),
          ],
        ],

        // Top Scorers Card (individual player goals/assists in Team Football; 1v1 GF otherwise)
        if (isTeamGame && !isCricket && playerGoalStats.isNotEmpty) ...[
          const SizedBox(height: VarsityCobaltSpacing.section),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Top scorers & assists',
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: VarsityCobaltSpacing.gutterSm),
              Text(
                'G · A',
                style: VarsityCobaltTypography.labelSm.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: playerGoalStats.take(5).toList().asMap().entries.map((e) {
                final rank = e.key + 1;
                final stat = e.value;
                final info = squadPlayerLookup[stat.playerId];
                final playerName = info?.player.displayName ?? 'Player';
                final teamName = info?.teamName ??
                    profileById[stat.competitionParticipantId]?.primaryLabel;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: VarsityCobaltSpacing.gutterMd,
                    vertical: VarsityCobaltSpacing.gutterMd,
                  ),
                  decoration: e.key == 0
                      ? null
                      : BoxDecoration(
                          border: Border(
                            top: BorderSide(color: scheme.surfaceContainer),
                          ),
                        ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: rank == 1
                              ? scheme.secondaryContainer
                              : scheme.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$rank',
                          style: VarsityCobaltTypography.monoSm.copyWith(
                            color: rank == 1
                                ? scheme.onSecondaryContainer
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                      Expanded(
                        child: ParticipantNameLabel(
                          name: playerName,
                          teamLabel: teamName,
                          nameStyle: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          teamStyle: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: VarsityCobaltSpacing.gutterSm,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: rank == 1
                              ? scheme.primary
                              : scheme.surfaceContainer,
                          borderRadius:
                              BorderRadius.circular(VarsityCobaltRadii.full),
                        ),
                        child: Text(
                          '${stat.goals}G · ${stat.assists}A',
                          style: VarsityCobaltTypography.monoSm.copyWith(
                            color: rank == 1
                                ? scheme.onPrimary
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ] else if (!isTeamGame && topScorers.isNotEmpty) ...[
          const SizedBox(height: VarsityCobaltSpacing.section),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Top scorers',
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: VarsityCobaltSpacing.gutterSm),
              Text(
                scoreUnit.toUpperCase(),
                style: VarsityCobaltTypography.labelSm.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: topScorers.take(3).toList().asMap().entries.map((e) {
                final rank = e.key + 1;
                final row = e.value;
                final profile = profileById[row.competitionParticipantId];
                final gf = (row.gameStats['gf'] ?? 0).toInt();
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: VarsityCobaltSpacing.gutterMd,
                    vertical: VarsityCobaltSpacing.gutterMd,
                  ),
                  decoration: e.key == 0
                      ? null
                      : BoxDecoration(
                          border: Border(
                            top: BorderSide(color: scheme.surfaceContainer),
                          ),
                        ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: rank == 1
                              ? scheme.secondaryContainer
                              : scheme.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$rank',
                          style: VarsityCobaltTypography.monoSm.copyWith(
                            color: rank == 1
                                ? scheme.onSecondaryContainer
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                      Expanded(
                        child: ParticipantNameLabel(
                          name: profile?.primaryLabel ?? 'Player',
                          teamLabel: profile?.secondaryLabel,
                          nameStyle: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          teamStyle: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: VarsityCobaltSpacing.gutterSm,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: rank == 1
                              ? scheme.primary
                              : scheme.surfaceContainer,
                          borderRadius:
                              BorderRadius.circular(VarsityCobaltRadii.full),
                        ),
                        child: Text(
                          '$gf',
                          style: VarsityCobaltTypography.monoSm.copyWith(
                            color: rank == 1
                                ? scheme.onPrimary
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _showParticipantStatsSheet(
    BuildContext context,
    ParticipantProfile profile,
    StandingRow row,
  ) async {
    final gf = (row.gameStats['gf'] ?? 0).toInt();
    final ga = (row.gameStats['ga'] ?? 0).toInt();
    final gd = (row.gameStats['gd'] ?? 0).toInt();
    final nrr = (row.gameStats['nrr'] ?? 0).toDouble();
    final wicketsTaken = (row.gameStats['wicketsTaken'] ?? 0).toInt();
    final winPct = (row.gameStats['winPct'] ?? 0).toDouble();
    final isTableOnly = widget.competition.isPointsTableOnly;
    final isCricket = widget.competition.gameId == CricketModule.gameSlug;
    final ptsLabel = row.points == row.points.roundToDouble()
        ? '${row.points.toInt()}'
        : row.points.toStringAsFixed(1);

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            VarsityCobaltSpacing.pageMargin,
            VarsityCobaltSpacing.gutterSm,
            VarsityCobaltSpacing.pageMargin,
            VarsityCobaltSpacing.gutterXl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ParticipantAvatar(
                    shortCode: profile.player.shortCode,
                    colorKey: profile.player.badgeColorKey,
                    avatarKey: profile.player.avatarKey,
                    size: 40,
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ParticipantNameLabel(
                          name: profile.primaryLabel,
                          teamLabel: profile.secondaryLabel,
                          nameStyle:
                              Theme.of(sheetCtx).textTheme.headlineMedium,
                          teamStyle:
                              Theme.of(sheetCtx).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(sheetCtx)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Rank #${row.rank} · $ptsLabel pts',
                          style: Theme.of(sheetCtx).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterLg),
              Wrap(
                spacing: VarsityCobaltSpacing.gutterMd,
                runSpacing: VarsityCobaltSpacing.gutterSm,
                children: isTableOnly
                    ? [
                        _MiniStatChip('ROUNDS', '${row.played}'),
                        _MiniStatChip('BEST ROUND', '${row.wins}'),
                        _MiniStatChip('TOTAL PTS', ptsLabel),
                      ]
                    : (isCricket
                          ? [
                              _MiniStatChip('MP', '${row.played}'),
                              _MiniStatChip('W', '${row.wins}'),
                              _MiniStatChip('T', '${row.draws}'),
                              _MiniStatChip('L', '${row.losses}'),
                              _MiniStatChip('RUNS FOR', '$gf'),
                              _MiniStatChip('RUNS AGST', '$ga'),
                              _MiniStatChip('WKTS', '$wicketsTaken'),
                              _MiniStatChip('NRR', formatNetRunRate(nrr)),
                              _MiniStatChip('WIN %', '${winPct.toStringAsFixed(0)}%'),
                            ]
                          : [
                              _MiniStatChip('MP', '${row.played}'),
                              _MiniStatChip('W', '${row.wins}'),
                              _MiniStatChip('D', '${row.draws}'),
                              _MiniStatChip('L', '${row.losses}'),
                              _MiniStatChip('GF', '$gf'),
                              _MiniStatChip('GA', '$ga'),
                              _MiniStatChip('GD', gd > 0 ? '+$gd' : '$gd'),
                              _MiniStatChip('WIN %', '${winPct.toStringAsFixed(0)}%'),
                            ]),
              ),
              if (profile.squadMembers.isNotEmpty) ...[
                const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                Text(
                  'Squad (${profile.squadMembers.length})',
                  style: Theme.of(sheetCtx).textTheme.titleSmall,
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                Wrap(
                  spacing: VarsityCobaltSpacing.gutterXs,
                  runSpacing: VarsityCobaltSpacing.gutterXs,
                  children: profile.squadMembers
                      .map((m) => Chip(label: Text(m.displayName)))
                      .toList(),
                ),
              ],
              const SizedBox(height: VarsityCobaltSpacing.gutterLg),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  _openPointAdjustmentDialog(context, profile);
                },
                icon: const Icon(Symbols.tune, size: 18),
                label: const Text('Manual Point Adjustment'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openPointAdjustmentDialog(
    BuildContext context,
    ParticipantProfile profile,
  ) async {
    final deltaCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Adjust points · ${profile.primaryLabel}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: deltaCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(signed: true, decimal: true),
              decoration: const InputDecoration(
                labelText: 'Points delta (e.g. -1 or +2)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'Audit reason (required)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Apply'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final delta = double.tryParse(deltaCtrl.text.trim());
    final reason = reasonCtrl.text.trim();
    if (delta == null || reason.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a valid number and reason.')),
        );
      }
      return;
    }

    await ref.read(competitionRepositoryProvider).addPointAdjustment(
          PointAdjustment(
            id: ref.read(uuidProvider).v4(),
            competitionId: widget.competition.id,
            competitionParticipantId: profile.participant.id,
            pointsDelta: delta,
            reason: reason,
            createdAt: DateTime.now().toUtc(),
          ),
        );
    final module =
        ref.read(gameRegistryProvider).requireById(widget.competition.gameId);
    await ref.read(matchRepositoryProvider).rebuildCompetitionStandings(
          competitionId: widget.competition.id,
          gameModule: module,
        );
  }

  List<Widget> _buildRoundHistoryCards(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme,
    List<PointAdjustment> adjustments,
    Map<String, ParticipantProfile> profileById,
    GameModule<dynamic> module, {
    required bool isLocked,
  }) {
    final grouped = <String, List<PointAdjustment>>{};
    for (final adj in adjustments) {
      grouped.putIfAbsent('${adj.reason}__${adj.createdAt.millisecondsSinceEpoch}', () => []).add(adj);
    }

    return grouped.entries.map((entry) {
      final items = entry.value;
      final label = items.first.reason;
      final idsToDelete = items.map((a) => a.id).toList();
      return Padding(
        padding: const EdgeInsets.only(bottom: VarsityCobaltSpacing.gutterSm),
        child: Container(
          padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!isLocked)
                    IconButton(
                      icon: const Icon(Symbols.delete_outline, size: 18),
                      tooltip: 'Remove round',
                      visualDensity: VisualDensity.compact,
                      onPressed: () async {
                        await ref
                            .read(competitionRepositoryProvider)
                            .deletePointAdjustmentsByIds(idsToDelete);
                        await ref
                            .read(matchRepositoryProvider)
                            .rebuildCompetitionStandings(
                              competitionId: widget.competition.id,
                              gameModule: module,
                            );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: VarsityCobaltSpacing.gutterSm,
                runSpacing: 6,
                children: items.map((adj) {
                  final name =
                      profileById[adj.competitionParticipantId]?.primaryLabel ??
                      'Player';
                  final val = adj.pointsDelta == adj.pointsDelta.roundToDouble()
                      ? '${adj.pointsDelta.toInt()}'
                      : adj.pointsDelta.toStringAsFixed(1);
                  final signedVal = adj.pointsDelta > 0 ? '+$val' : val;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(
                        VarsityCobaltRadii.standard,
                      ),
                    ),
                    child: Text(
                      '$name: $signedVal',
                      style: VarsityCobaltTypography.monoSm.copyWith(
                        color: adj.pointsDelta < 0
                            ? scheme.error
                            : (adj.pointsDelta > 0
                                  ? scheme.secondary
                                  : scheme.onSurfaceVariant),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  ({
    List<({String name, String? team, String badge})> batters,
    List<({String name, String? team, String badge})> bowlers,
  }) _aggregateCricketLeaders(
    List<MatchWithDetails<dynamic>> bundles,
    Map<String, ParticipantProfile> profileById,
  ) {
    final batAcc = <String, ({String name, String? team, int runs, int balls})>{};
    final bowlAcc =
        <String, ({String name, String? team, int wickets, int runs, int balls})>{};

    for (final b in bundles) {
      if (b.match.status != MatchStatus.completed) continue;
      final d = b.details;
      if (d is! CricketMatchDetails) continue;
      final slotTeam = <int, String?>{
        for (final mp in b.participants)
          mp.slot: profileById[mp.competitionParticipantId]?.primaryLabel,
      };
      for (final inn in [d.innings1, d.innings2]) {
        final batTeam = slotTeam[inn.battingSlot];
        final bowlTeam = slotTeam[inn.battingSlot == 1 ? 2 : 1];
        for (final bat in inn.batters) {
          final key = bat.playerId ?? '${bat.name.toLowerCase()}::$batTeam';
          final prev = batAcc[key];
          batAcc[key] = (
            name: bat.name,
            team: batTeam,
            runs: (prev?.runs ?? 0) + bat.runs,
            balls: (prev?.balls ?? 0) + bat.balls,
          );
        }
        for (final bowl in inn.bowlers) {
          final key = bowl.playerId ?? '${bowl.name.toLowerCase()}::$bowlTeam';
          final prev = bowlAcc[key];
          bowlAcc[key] = (
            name: bowl.name,
            team: bowlTeam,
            wickets: (prev?.wickets ?? 0) + bowl.wickets,
            runs: (prev?.runs ?? 0) + bowl.runsConceded,
            balls: (prev?.balls ?? 0) + bowl.legalBalls,
          );
        }
      }
    }

    final batters = batAcc.values.where((b) => b.runs > 0 || b.balls > 0).toList()
      ..sort((a, b) {
        final cmp = b.runs.compareTo(a.runs);
        return cmp != 0 ? cmp : a.balls.compareTo(b.balls);
      });
    final bowlers = bowlAcc.values
        .where((b) => b.wickets > 0 || b.balls > 0)
        .toList()
      ..sort((a, b) {
        final cmp = b.wickets.compareTo(a.wickets);
        return cmp != 0 ? cmp : a.runs.compareTo(b.runs);
      });

    return (
      batters: batters
          .map((e) => (
                name: e.name,
                team: e.team,
                badge: '${e.runs} (${e.balls}b)',
              ))
          .toList(),
      bowlers: bowlers
          .map((e) {
            final econ = e.balls == 0
                ? '0.0'
                : (e.runs / (e.balls / 6.0)).toStringAsFixed(1);
            return (
              name: e.name,
              team: e.team,
              badge: '${e.wickets}W · $econ',
            );
          })
          .toList(),
    );
  }

  Widget _buildCricketLeaderSection(
    BuildContext context, {
    required ColorScheme scheme,
    required TextTheme textTheme,
    required String title,
    required String headerRight,
    required List<({String name, String? team, String badge})> rows,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
            Text(
              headerRight,
              style: VarsityCobaltTypography.labelSm.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterSm),
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            children: rows.asMap().entries.map((e) {
              final rank = e.key + 1;
              final item = e.value;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: VarsityCobaltSpacing.gutterMd,
                  vertical: VarsityCobaltSpacing.gutterMd,
                ),
                decoration: e.key == 0
                    ? null
                    : BoxDecoration(
                        border: Border(
                          top: BorderSide(color: scheme.surfaceContainer),
                        ),
                      ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: rank == 1
                            ? scheme.secondaryContainer
                            : scheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$rank',
                        style: VarsityCobaltTypography.monoSm.copyWith(
                          color: rank == 1
                              ? scheme.onSecondaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                    Expanded(
                      child: ParticipantNameLabel(
                        name: item.name,
                        teamLabel: item.team,
                        nameStyle: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        teamStyle: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VarsityCobaltSpacing.gutterSm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: rank == 1
                            ? scheme.primary
                            : scheme.surfaceContainer,
                        borderRadius:
                            BorderRadius.circular(VarsityCobaltRadii.full),
                      ),
                      child: Text(
                        item.badge,
                        style: VarsityCobaltTypography.monoSm.copyWith(
                          color: rank == 1 ? scheme.onPrimary : scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: VarsityCobaltSpacing.gutterMd,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
          border: selected ? null : Border.all(color: scheme.outlineVariant),
        ),
        child: Text(
          label,
          style: VarsityCobaltTypography.labelSm.copyWith(
            color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _FormDots extends StatelessWidget {
  const _FormDots({required this.form});

  final List<MatchOutcome> form;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lastThree =
        form.length > 3 ? form.sublist(form.length - 3) : form;
    return Row(
      children: lastThree.map((outcome) {
        final color = switch (outcome) {
          MatchOutcome.win => scheme.secondary,
          MatchOutcome.draw => scheme.outline,
          MatchOutcome.loss => scheme.error,
        };
        return Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        );
      }).toList(),
    );
  }
}

class _TableHeaderCell extends StatelessWidget {
  const _TableHeaderCell(this.text, this.color, {this.width = 28});

  final String text;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        textAlign: TextAlign.right,
        style: VarsityCobaltTypography.labelSm.copyWith(color: color),
      ),
    );
  }
}

class _TableNumCell extends StatelessWidget {
  const _TableNumCell(
    this.text,
    this.color, {
    this.bold = false,
    this.width = 28,
  });

  final String text;
  final Color color;
  final bool bold;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        textAlign: TextAlign.right,
        style: (bold
                ? VarsityCobaltTypography.monoMd
                : VarsityCobaltTypography.monoSm)
            .copyWith(color: color),
      ),
    );
  }
}

class _MiniStatChip extends StatelessWidget {
  const _MiniStatChip(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: VarsityCobaltSpacing.gutterMd,
        vertical: VarsityCobaltSpacing.gutterSm,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: VarsityCobaltTypography.labelSm.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: VarsityCobaltTypography.monoMd.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
