import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../domain/games/game_module.dart';
import '../../../domain/models/competition.dart';
import '../../../domain/models/match_record.dart';
import '../../../games/cricket/cricket_models.dart';
import '../../../games/football/football_models.dart';
import '../../../ui/theme/varsity_cobalt_tokens.dart';
import '../../../ui/widgets/glass_app_bar.dart';
import '../../../ui/widgets/participant_avatar.dart';
import '../../../ui/widgets/status_pill.dart';

enum _BracketViewMode { rounds, chart }

class KnockoutBracketTab extends StatefulWidget {
  const KnockoutBracketTab({
    super.key,
    required this.competition,
    required this.profiles,
    required this.matches,
    required this.onOpenMatch,
    this.onChartModeChanged,
  });

  final Competition competition;
  final List<ParticipantProfile> profiles;
  final List<MatchWithDetails<dynamic>> matches;
  final ValueChanged<String?> onOpenMatch;
  final ValueChanged<bool>? onChartModeChanged;

  @override
  State<KnockoutBracketTab> createState() => _KnockoutBracketTabState();
}

class _KnockoutBracketTabState extends State<KnockoutBracketTab> {
  _BracketViewMode _viewMode = _BracketViewMode.rounds;
  MatchStage? _selectedStage;
  String? _highlightedParticipantId;
  final TransformationController _chartController = TransformationController();

  @override
  void dispose() {
    _chartController.dispose();
    super.dispose();
  }

  void _toggleHighlight(String participantId) {
    setState(() {
      _highlightedParticipantId = _highlightedParticipantId == participantId
          ? null
          : participantId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (!widget.competition.format.hasKnockoutBracket) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Symbols.leaderboard, size: 40, color: scheme.primary),
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
              Text('League-only tournament', style: textTheme.titleMedium),
              const SizedBox(height: VarsityCobaltSpacing.gutterXs),
              Text(
                'This competition uses a round-robin points table without a knockout bracket.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final koMatches =
        widget.matches.where((m) => m.match.stage.isKnockout).toList()..sort((
          a,
          b,
        ) {
          final rCmp = a.match.roundNumber.compareTo(b.match.roundNumber);
          if (rCmp != 0) return rCmp;
          return (a.match.bracketSlot ?? 0).compareTo(b.match.bracketSlot ?? 0);
        });

    if (koMatches.isEmpty) {
      return const Center(child: Text('No knockout rounds configured.'));
    }

    final profileById = {for (final p in widget.profiles) p.participant.id: p};

    return Column(
      children: [
        // Top View Mode Toggle (Rounds vs Zoomable Chart)
        Padding(
          padding: EdgeInsets.fromLTRB(
            VarsityCobaltSpacing.pageMargin,
            GlassAppBar.nestedTabTopPadding(context),
            VarsityCobaltSpacing.pageMargin,
            VarsityCobaltSpacing.gutterSm,
          ),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<_BracketViewMode>(
                  segments: const [
                    ButtonSegment(
                      value: _BracketViewMode.rounds,
                      icon: Icon(Symbols.view_agenda, size: 16),
                      label: Text('Rounds'),
                    ),
                    ButtonSegment(
                      value: _BracketViewMode.chart,
                      icon: Icon(Symbols.account_tree, size: 16),
                      label: Text('Chart'),
                    ),
                  ],
                  selected: {_viewMode},
                  onSelectionChanged: (sel) {
                    final next = sel.first;
                    setState(() => _viewMode = next);
                    widget.onChartModeChanged?.call(
                      next == _BracketViewMode.chart,
                    );
                  },
                ),
              ),
              if (_viewMode == _BracketViewMode.chart) ...[
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                IconButton(
                  tooltip: 'Reset zoom',
                  onPressed: () {
                    _chartController.value = Matrix4.identity();
                  },
                  icon: const Icon(Symbols.fit_screen, size: 20),
                ),
              ],
            ],
          ),
        ),

        Expanded(
          child: _viewMode == _BracketViewMode.rounds
              ? _buildRoundsView(context, koMatches, profileById)
              : _buildChartView(context, koMatches, profileById),
        ),
      ],
    );
  }

  Widget _buildRoundsView(
    BuildContext context,
    List<MatchWithDetails<dynamic>> koMatches,
    Map<String, ParticipantProfile> profileById,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final stages = <MatchStage>[];
    for (final m in koMatches) {
      if (!stages.contains(m.match.stage)) stages.add(m.match.stage);
    }

    final activeStage =
        _selectedStage != null && stages.contains(_selectedStage)
        ? _selectedStage!
        : stages.first;
    final stageMatches = koMatches
        .where((m) => m.match.stage == activeStage)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        VarsityCobaltSpacing.pageMargin,
        VarsityCobaltSpacing.gutterSm,
        VarsityCobaltSpacing.pageMargin,
        VarsityCobaltSpacing.gutterXl + 88,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterXs),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
          ),
          child: Row(
            children: stages.map((stage) {
              final selected = stage == activeStage;
              return Expanded(
                child: InkWell(
                  onTap: () => setState(() => _selectedStage = stage),
                  borderRadius: BorderRadius.circular(VarsityCobaltRadii.sm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: VarsityCobaltSpacing.gutterSm,
                      horizontal: VarsityCobaltSpacing.gutterXs,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? scheme.surfaceContainerLowest
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        VarsityCobaltRadii.sm,
                      ),
                      border: selected
                          ? Border.all(color: scheme.outlineVariant)
                          : null,
                    ),
                    child: Text(
                      _shortStageName(stage),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VarsityCobaltTypography.labelLg.copyWith(
                        fontSize: 13,
                        color: selected
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterLg),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(activeStage.label, style: textTheme.titleMedium),
            Builder(
              builder: (context) {
                final byeCount = stageMatches
                    .where((m) =>
                        m.match.status == MatchStatus.cancelled &&
                        m.match.notes == 'Bye')
                    .length;
                final playable = stageMatches
                    .where((m) =>
                        !(m.match.status == MatchStatus.cancelled &&
                            m.match.notes == 'Bye'))
                    .toList();
                final decidedCount = playable
                    .where((m) => m.match.status == MatchStatus.completed)
                    .length;
                final suffix = byeCount > 0
                    ? ' · $byeCount bye${byeCount == 1 ? '' : 's'}'
                    : '';
                return Text(
                  '$decidedCount/${playable.length} decided$suffix',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterMd),
        if (activeStage == MatchStage.finalRound && stageMatches.length == 1)
          _FinalSpotlightCard(
            bundle: stageMatches.first,
            competitionName: widget.competition.name,
            profileById: profileById,
            onOpenScorekeeper: () =>
                widget.onOpenMatch(stageMatches.first.match.id),
          )
        else
          ...stageMatches.map(
            (bundle) => Padding(
              padding: const EdgeInsets.only(
                bottom: VarsityCobaltSpacing.gutterMd,
              ),
              child: _BracketTieCard(
                bundle: bundle,
                profileById: profileById,
                onTap:
                    bundle.participants.length == 2 &&
                        bundle.match.status != MatchStatus.cancelled
                    ? () => widget.onOpenMatch(bundle.match.id)
                    : null,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildChartView(
    BuildContext context,
    List<MatchWithDetails<dynamic>> koMatches,
    Map<String, ParticipantProfile> profileById,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Collect players participating in knockout for the quick highlight strip.
    final koParticipantIds = <String>{
      for (final m in koMatches)
        for (final p in m.participants) p.competitionParticipantId,
    };
    final koProfiles = widget.profiles
        .where((p) => koParticipantIds.contains(p.participant.id))
        .toList();

    final layout = _computeChartLayout(koMatches);

    return Column(
      children: [
        // Dramatic Path Highlight Selector Strip
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: VarsityCobaltSpacing.pageMargin,
            vertical: VarsityCobaltSpacing.gutterSm,
          ),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _highlightedParticipantId == null
                          ? 'Pinch to zoom · Tap a player to trace their path'
                          : 'Tracing ${profileById[_highlightedParticipantId]?.primaryLabel ?? 'player'}\'s path',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: _highlightedParticipantId == null
                            ? scheme.onSurfaceVariant
                            : scheme.primary,
                        fontWeight: _highlightedParticipantId == null
                            ? FontWeight.w400
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (_highlightedParticipantId != null) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () =>
                          setState(() => _highlightedParticipantId = null),
                      child: Text(
                        'Clear',
                        style: VarsityCobaltTypography.labelSm.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (koProfiles.isNotEmpty) ...[
                const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: koProfiles.map((profile) {
                      final selected =
                          _highlightedParticipantId == profile.participant.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          avatar: ParticipantAvatar(
                            shortCode: profile.player.shortCode,
                            colorKey: profile.player.badgeColorKey,
                            avatarKey: profile.player.avatarKey,
                            size: 20,
                          ),
                          label: Text(profile.primaryLabel),
                          selected: selected,
                          selectedColor: scheme.secondaryContainer,
                          labelStyle: VarsityCobaltTypography.labelSm.copyWith(
                            color: selected
                                ? scheme.onSecondaryContainer
                                : scheme.onSurface,
                          ),
                          onSelected: (_) =>
                              _toggleHighlight(profile.participant.id),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Interactive Zoomable & Pannable Bracket Canvas
        Expanded(
          child: InteractiveViewer(
            transformationController: _chartController,
            constrained: false,
            boundaryMargin: const EdgeInsets.fromLTRB(80, 60, 80, 140),
            minScale: 0.4,
            maxScale: 2.2,
            child: SizedBox(
              width: layout.canvasWidth,
              height: layout.canvasHeight,
              child: Stack(
                children: [
                  CustomPaint(
                    size: Size(layout.canvasWidth, layout.canvasHeight),
                    painter: _BracketConnectorsPainter(
                      nodes: layout.nodes,
                      matchesById: {for (final m in koMatches) m.match.id: m},
                      highlightedParticipantId: _highlightedParticipantId,
                      scheme: scheme,
                    ),
                  ),
                  for (final node in layout.nodes)
                    Positioned(
                      left: node.rect.left,
                      top: node.rect.top,
                      width: node.rect.width,
                      height: node.rect.height,
                      child: _ChartMatchNode(
                        bundle: node.bundle,
                        profileById: profileById,
                        highlightedParticipantId: _highlightedParticipantId,
                        onSelectPlayer: _toggleHighlight,
                        onOpenMatch: () {
                          if (node.bundle.participants.length == 2 &&
                              node.bundle.match.status !=
                                  MatchStatus.cancelled) {
                            widget.onOpenMatch(node.bundle.match.id);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  _ChartLayout _computeChartLayout(List<MatchWithDetails<dynamic>> koMatches) {
    const double cardW = 204;
    const double cardH = 116;
    const double colGap = 44;
    const double rowGap = 18;
    const double pad = 24;

    final rounds = koMatches.map((m) => m.match.roundNumber).toSet().toList()
      ..sort();
    final roundToCol = {for (var i = 0; i < rounds.length; i++) rounds[i]: i};

    final byRound = <int, List<MatchWithDetails<dynamic>>>{};
    for (final m in koMatches) {
      byRound.putIfAbsent(m.match.roundNumber, () => []).add(m);
    }

    final nodeByMatchId = <String, _ChartNode>{};
    final allNodes = <_ChartNode>[];

    for (var colIdx = 0; colIdx < rounds.length; colIdx++) {
      final roundNum = rounds[colIdx];
      final roundMatches = byRound[roundNum]!
        ..sort(
          (a, b) =>
              (a.match.bracketSlot ?? 0).compareTo(b.match.bracketSlot ?? 0),
        );
      final left = pad + colIdx * (cardW + colGap);
      var minNextY = pad;

      for (var rowIdx = 0; rowIdx < roundMatches.length; rowIdx++) {
        final m = roundMatches[rowIdx];
        double top;

        final f1 = m.match.feederMatch1Id != null
            ? nodeByMatchId[m.match.feederMatch1Id!]
            : null;
        final f2 = m.match.feederMatch2Id != null
            ? nodeByMatchId[m.match.feederMatch2Id!]
            : null;

        if (f1 != null && f2 != null) {
          top = ((f1.rect.center.dy + f2.rect.center.dy) / 2) - (cardH / 2);
        } else if (f1 != null) {
          top = f1.rect.top;
        } else if (f2 != null) {
          top = f2.rect.top;
        } else {
          top = pad + rowIdx * (cardH + rowGap);
        }

        if (top < minNextY) {
          top = minNextY;
        }
        minNextY = top + cardH + rowGap;

        final node = _ChartNode(
          bundle: m,
          column: roundToCol[roundNum]!,
          rect: Rect.fromLTWH(left, top, cardW, cardH),
        );
        nodeByMatchId[m.match.id] = node;
        allNodes.add(node);
      }
    }

    var maxRight = 390.0;
    var maxBottom = 420.0;
    for (final n in allNodes) {
      maxRight = math.max(maxRight, n.rect.right + pad);
      maxBottom = math.max(maxBottom, n.rect.bottom + pad);
    }

    return _ChartLayout(
      nodes: allNodes,
      canvasWidth: maxRight,
      canvasHeight: maxBottom,
    );
  }

  String _shortStageName(MatchStage stage) {
    return switch (stage) {
      MatchStage.playIn => 'Play-In',
      MatchStage.roundOf16 => 'R16',
      MatchStage.quarterFinal => 'Quarters',
      MatchStage.semiFinal => 'Semis',
      MatchStage.finalRound => 'Final',
      _ => stage.label,
    };
  }
}

class _ChartLayout {
  const _ChartLayout({
    required this.nodes,
    required this.canvasWidth,
    required this.canvasHeight,
  });

  final List<_ChartNode> nodes;
  final double canvasWidth;
  final double canvasHeight;
}

class _ChartNode {
  const _ChartNode({
    required this.bundle,
    required this.column,
    required this.rect,
  });

  final MatchWithDetails<dynamic> bundle;
  final int column;
  final Rect rect;
}

class _BracketConnectorsPainter extends CustomPainter {
  const _BracketConnectorsPainter({
    required this.nodes,
    required this.matchesById,
    required this.highlightedParticipantId,
    required this.scheme,
  });

  final List<_ChartNode> nodes;
  final Map<String, MatchWithDetails<dynamic>> matchesById;
  final String? highlightedParticipantId;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final nodeById = {for (final n in nodes) n.bundle.match.id: n};

    for (final target in nodes) {
      final feeders = [
        target.bundle.match.feederMatch1Id,
        target.bundle.match.feederMatch2Id,
      ].whereType<String>();

      for (final feederId in feeders) {
        final source = nodeById[feederId];
        if (source == null) continue;

        final pathActive =
            highlightedParticipantId != null &&
            _matchHasPlayer(source.bundle, highlightedParticipantId!) &&
            _matchHasPlayer(target.bundle, highlightedParticipantId!);

        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = pathActive ? 3.2 : 1.5
          ..color = pathActive
              ? scheme.secondary
              : (highlightedParticipantId == null
                    ? scheme.outlineVariant
                    : scheme.outlineVariant.withValues(alpha: 0.3));

        final start = Offset(source.rect.right, source.rect.center.dy);
        final end = Offset(target.rect.left, target.rect.center.dy);
        final midX = (start.dx + end.dx) / 2;

        final path = Path()
          ..moveTo(start.dx, start.dy)
          ..lineTo(midX, start.dy)
          ..lineTo(midX, end.dy)
          ..lineTo(end.dx, end.dy);

        canvas.drawPath(path, paint);
      }
    }
  }

  bool _matchHasPlayer(MatchWithDetails<dynamic> bundle, String cpId) {
    return bundle.participants.any((p) => p.competitionParticipantId == cpId);
  }

  @override
  bool shouldRepaint(covariant _BracketConnectorsPainter oldDelegate) =>
      oldDelegate.highlightedParticipantId != highlightedParticipantId ||
      oldDelegate.nodes != nodes ||
      oldDelegate.scheme != scheme;
}

class _ChartMatchNode extends StatelessWidget {
  const _ChartMatchNode({
    required this.bundle,
    required this.profileById,
    required this.highlightedParticipantId,
    required this.onSelectPlayer,
    required this.onOpenMatch,
  });

  final MatchWithDetails<dynamic> bundle;
  final Map<String, ParticipantProfile> profileById;
  final String? highlightedParticipantId;
  final ValueChanged<String> onSelectPlayer;
  final VoidCallback onOpenMatch;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final footballDetails = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    final cricketDetails = bundle.details is CricketMatchDetails
        ? bundle.details as CricketMatchDetails
        : null;
    final isCompleted = bundle.match.status == MatchStatus.completed;
    final isBye = bundle.match.status == MatchStatus.cancelled;

    final mp1 = bundle.participants.where((p) => p.slot == 1).firstOrNull;
    final mp2 = bundle.participants.where((p) => p.slot == 2).firstOrNull;
    final p1 = mp1 == null ? null : profileById[mp1.competitionParticipantId];
    final p2 = mp2 == null ? null : profileById[mp2.competitionParticipantId];

    final hasHighlighted =
        highlightedParticipantId != null &&
        (mp1?.competitionParticipantId == highlightedParticipantId ||
            mp2?.competitionParticipantId == highlightedParticipantId);
    final dimmed = highlightedParticipantId != null && !hasHighlighted;

    final borderColor = hasHighlighted
        ? scheme.secondary
        : (isCompleted
              ? scheme.primary.withValues(alpha: 0.6)
              : scheme.outlineVariant);

    return AnimatedOpacity(
      duration: VarsityCobaltMotion.stateChange,
      opacity: dimmed ? 0.32 : 1.0,
      child: AnimatedContainer(
        duration: VarsityCobaltMotion.stateChange,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
          border: Border.all(
            color: borderColor,
            width: hasHighlighted ? 2.5 : 1.0,
          ),
          boxShadow: hasHighlighted
              ? [
                  BoxShadow(
                    color: scheme.secondary.withValues(alpha: 0.32),
                    blurRadius: 14,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            InkWell(
              onTap: onOpenMatch,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: hasHighlighted
                    ? scheme.secondaryContainer
                    : (isCompleted
                          ? scheme.primaryContainer.withValues(alpha: 0.18)
                          : scheme.surfaceContainerLow),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        (bundle.match.matchLabel ?? bundle.match.stage.label)
                            .toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VarsityCobaltTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: hasHighlighted
                              ? scheme.onSecondaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      isCompleted ? 'FT' : (isBye ? 'BYE' : 'SCORE'),
                      style: VarsityCobaltTypography.labelSm.copyWith(
                        fontSize: 10,
                        color: hasHighlighted
                            ? scheme.onSecondaryContainer
                            : scheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _ChartPlayerSlot(
                profile: p1,
                placeholder: 'TBD',
                score: isCompleted
                    ? (cricketDetails != null
                          ? '${cricketDetails.runsForSlot(1)}/${cricketDetails.wicketsForSlot(1)}'
                          : '${footballDetails?.side1Goals ?? 0}')
                    : '-',
                isHighlighted:
                    mp1?.competitionParticipantId != null &&
                    mp1?.competitionParticipantId == highlightedParticipantId,
                onTap: mp1 == null
                    ? onOpenMatch
                    : () => onSelectPlayer(mp1.competitionParticipantId),
              ),
            ),
            Divider(height: 1, color: scheme.surfaceContainer),
            Expanded(
              child: _ChartPlayerSlot(
                profile: p2,
                placeholder: isBye ? 'Auto-advances' : 'TBD',
                score: isCompleted
                    ? (cricketDetails != null
                          ? '${cricketDetails.runsForSlot(2)}/${cricketDetails.wicketsForSlot(2)}'
                          : '${footballDetails?.side2Goals ?? 0}')
                    : '-',
                isHighlighted:
                    mp2?.competitionParticipantId != null &&
                    mp2?.competitionParticipantId == highlightedParticipantId,
                onTap: mp2 == null
                    ? onOpenMatch
                    : () => onSelectPlayer(mp2.competitionParticipantId),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartPlayerSlot extends StatelessWidget {
  const _ChartPlayerSlot({
    required this.profile,
    required this.placeholder,
    required this.score,
    required this.isHighlighted,
    required this.onTap,
  });

  final ParticipantProfile? profile;
  final String placeholder;
  final String score;
  final bool isHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        color: isHighlighted
            ? scheme.secondaryContainer.withValues(alpha: 0.45)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            if (profile != null) ...[
              ParticipantAvatar(
                shortCode: profile!.player.shortCode,
                colorKey: profile!.player.badgeColorKey,
                avatarKey: profile!.player.avatarKey,
                size: 20,
              ),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: ParticipantNameLabel(
                name: profile?.primaryLabel ?? placeholder,
                teamLabel: profile?.secondaryLabel,
                nameStyle: VarsityCobaltTypography.bodySm.copyWith(
                  fontSize: 12,
                  fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.w600,
                  color: profile == null
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                ),
                teamStyle: VarsityCobaltTypography.labelSm.copyWith(
                  fontSize: 10,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              score,
              style: VarsityCobaltTypography.monoSm.copyWith(
                fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.w500,
                color: isHighlighted ? scheme.primary : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BracketTieCard extends StatelessWidget {
  const _BracketTieCard({
    required this.bundle,
    required this.profileById,
    this.onTap,
  });

  final MatchWithDetails<dynamic> bundle;
  final Map<String, ParticipantProfile> profileById;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final footballDetails = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    final cricketDetails = bundle.details is CricketMatchDetails
        ? bundle.details as CricketMatchDetails
        : null;
    final isCompleted = bundle.match.status == MatchStatus.completed;
    final isBye = bundle.match.status == MatchStatus.cancelled;

    final mp1 = bundle.participants.where((p) => p.slot == 1).firstOrNull;
    final mp2 = bundle.participants.where((p) => p.slot == 2).firstOrNull;
    final p1 = mp1 == null ? null : profileById[mp1.competitionParticipantId];
    final p2 = mp2 == null ? null : profileById[mp2.competitionParticipantId];

    final winnerSlot = _resolveWinnerSlot(
      footballDetails,
      cricketDetails,
      isCompleted,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
          border: Border.all(
            color: isCompleted ? scheme.secondary : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: VarsityCobaltSpacing.gutterMd,
                vertical: 6,
              ),
              color: isCompleted
                  ? scheme.secondaryContainer
                  : scheme.surfaceContainerLow,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    (bundle.match.matchLabel ?? bundle.match.stage.label)
                        .toUpperCase(),
                    style: VarsityCobaltTypography.labelSm.copyWith(
                      color: isCompleted
                          ? scheme.onSecondaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    isCompleted
                        ? (cricketDetails?.superOverSide1Runs != null
                              ? 'FT · SUPER OVER (${cricketDetails!.superOverSide1Runs}-${cricketDetails.superOverSide2Runs})'
                              : (footballDetails?.penaltiesSide1 != null
                                    ? 'FT · PENS (${footballDetails!.penaltiesSide1}-${footballDetails.penaltiesSide2})'
                                    : 'FT · ADVANCES'))
                        : (isBye
                              ? 'AUTO-ADVANCES'
                              : (bundle.participants.length == 2
                                    ? 'TAP TO SCORE'
                                    : 'AWAITING')),
                    style: VarsityCobaltTypography.labelSm.copyWith(
                      color: isCompleted
                          ? scheme.onSecondaryContainer
                          : scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            _TieParticipantRow(
              profile: p1,
              placeholder: 'TBD',
              score: isCompleted
                  ? (cricketDetails != null
                        ? cricketDetails.inningsForSlot(1).shortScoreText
                        : '${footballDetails?.side1Goals ?? 0}')
                  : (isBye ? 'BYE' : '-'),
              isWinner: winnerSlot == 1 || isBye,
            ),
            if (!isBye) ...[
              Divider(height: 1, color: scheme.surfaceContainer),
              _TieParticipantRow(
                profile: p2,
                placeholder: 'TBD',
                score: isCompleted
                    ? (cricketDetails != null
                          ? cricketDetails.inningsForSlot(2).shortScoreText
                          : '${footballDetails?.side2Goals ?? 0}')
                    : '-',
                isWinner: winnerSlot == 2,
              ),
            ],
          ],
        ),
      ),
    );
  }

  int? _resolveWinnerSlot(
    FootballMatchDetails? details,
    CricketMatchDetails? cricketDetails,
    bool isCompleted,
  ) {
    if (!isCompleted) return null;
    if (cricketDetails != null) {
      final r1 = cricketDetails.runsForSlot(1);
      final r2 = cricketDetails.runsForSlot(2);
      if (r1 > r2) return 1;
      if (r2 > r1) return 2;
      final so1 = cricketDetails.superOverSide1Runs;
      final so2 = cricketDetails.superOverSide2Runs;
      if (so1 != null && so2 != null && so1 != so2) {
        return so1 > so2 ? 1 : 2;
      }
      return null;
    }
    if (details == null) return null;
    if (details.side1Goals > details.side2Goals) return 1;
    if (details.side2Goals > details.side1Goals) return 2;
    if (details.penaltiesSide1 != null && details.penaltiesSide2 != null) {
      return details.penaltiesSide1! > details.penaltiesSide2! ? 1 : 2;
    }
    return null;
  }
}

class _TieParticipantRow extends StatelessWidget {
  const _TieParticipantRow({
    required this.profile,
    required this.placeholder,
    required this.score,
    required this.isWinner,
  });

  final ParticipantProfile? profile;
  final String placeholder;
  final String score;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: VarsityCobaltSpacing.gutterMd,
        vertical: VarsityCobaltSpacing.gutterMd,
      ),
      child: Row(
        children: [
          if (profile != null) ...[
            ParticipantAvatar(
              shortCode: profile!.player.shortCode,
              colorKey: profile!.player.badgeColorKey,
              avatarKey: profile!.player.avatarKey,
              size: 24,
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
          ],
          Expanded(
            child: ParticipantNameLabel(
              name: profile?.primaryLabel ?? placeholder,
              teamLabel: profile?.secondaryLabel,
              nameStyle: VarsityCobaltTypography.bodyMd.copyWith(
                fontWeight: isWinner ? FontWeight.w700 : FontWeight.w500,
                color: profile == null
                    ? scheme.onSurfaceVariant
                    : scheme.onSurface,
              ),
            ),
          ),
          if (isWinner)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: VarsityCobaltSpacing.gutterSm,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
              ),
              child: Text(
                score,
                style: VarsityCobaltTypography.monoSm.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(
                right: VarsityCobaltSpacing.gutterSm,
              ),
              child: Text(
                score,
                style: VarsityCobaltTypography.monoMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FinalSpotlightCard extends StatelessWidget {
  const _FinalSpotlightCard({
    required this.bundle,
    required this.competitionName,
    required this.profileById,
    required this.onOpenScorekeeper,
  });

  final MatchWithDetails<dynamic> bundle;
  final String competitionName;
  final Map<String, ParticipantProfile> profileById;
  final VoidCallback onOpenScorekeeper;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final footballDetails = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    final cricketDetails = bundle.details is CricketMatchDetails
        ? bundle.details as CricketMatchDetails
        : null;
    final isCompleted = bundle.match.status == MatchStatus.completed;
    final mp1 = bundle.participants.where((p) => p.slot == 1).firstOrNull;
    final mp2 = bundle.participants.where((p) => p.slot == 2).firstOrNull;
    final p1 = mp1 == null ? null : profileById[mp1.competitionParticipantId];
    final p2 = mp2 == null ? null : profileById[mp2.competitionParticipantId];

    String? championName;
    if (isCompleted && p1 != null && p2 != null) {
      if (cricketDetails != null) {
        final r1 = cricketDetails.runsForSlot(1);
        final r2 = cricketDetails.runsForSlot(2);
        if (r1 > r2) {
          championName = p1.primaryLabel;
        } else if (r2 > r1) {
          championName = p2.primaryLabel;
        } else {
          championName =
              (cricketDetails.superOverSide1Runs ?? 0) >
                  (cricketDetails.superOverSide2Runs ?? 0)
              ? p1.primaryLabel
              : p2.primaryLabel;
        }
      } else if (footballDetails != null) {
        if (footballDetails.side1Goals > footballDetails.side2Goals) {
          championName = p1.primaryLabel;
        } else if (footballDetails.side2Goals > footballDetails.side1Goals) {
          championName = p2.primaryLabel;
        } else if ((footballDetails.penaltiesSide1 ?? 0) >
            (footballDetails.penaltiesSide2 ?? 0)) {
          championName = p1.primaryLabel;
        } else {
          championName = p2.primaryLabel;
        }
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? scheme.primaryContainer : scheme.primary;
    final subInk = Colors.white.withValues(alpha: 0.85);

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterXl),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Symbols.emoji_events,
              color: scheme.onSecondaryContainer,
              size: 24,
            ),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          Text(
            '$competitionName Final',
            textAlign: TextAlign.center,
            style: VarsityCobaltTypography.titleMd.copyWith(
              color: Colors.white,
            ),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          Text(
            '${p1?.primaryLabel ?? 'Winner SF 1'} vs ${p2?.primaryLabel ?? 'Winner SF 2'}',
            textAlign: TextAlign.center,
            style: VarsityCobaltTypography.bodySm.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (p1?.secondaryLabel != null || p2?.secondaryLabel != null) ...[
            const SizedBox(height: 2),
            Text(
              '${p1?.secondaryLabel ?? p1?.primaryLabel ?? 'SF 1'} vs ${p2?.secondaryLabel ?? p2?.primaryLabel ?? 'SF 2'}',
              textAlign: TextAlign.center,
              style: VarsityCobaltTypography.labelSm.copyWith(
                color: subInk,
                fontSize: 11,
              ),
            ),
          ],
          if (isCompleted &&
              (cricketDetails != null || footballDetails != null)) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            Text(
              cricketDetails != null
                  ? '${cricketDetails.inningsForSlot(1).shortScoreText} vs ${cricketDetails.inningsForSlot(2).shortScoreText}'
                  : '${footballDetails!.side1Goals} - ${footballDetails.side2Goals}',
              style: VarsityCobaltTypography.scoreLgMobile.copyWith(
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            if (championName != null) ...[
              const SizedBox(height: VarsityCobaltSpacing.gutterSm),
              StatusPill(
                label: 'Champion: $championName',
                tone: StatusPillTone.success,
              ),
            ],
          ],
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          FilledButton(
            onPressed: bundle.participants.length == 2
                ? onOpenScorekeeper
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: scheme.secondaryContainer,
              foregroundColor: scheme.onSecondaryContainer,
            ),
            child: Text(isCompleted ? 'Edit Final Score' : 'Open Scorekeeper'),
          ),
        ],
      ),
    );
  }
}
