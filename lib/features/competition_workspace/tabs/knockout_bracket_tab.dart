import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../domain/games/game_module.dart';
import '../../../domain/models/competition.dart';
import '../../../domain/models/match_record.dart';
import '../../../games/football/football_models.dart';
import '../../../ui/theme/varsity_cobalt_tokens.dart';
import '../../../ui/widgets/participant_avatar.dart';
import '../../../ui/widgets/status_pill.dart';

class KnockoutBracketTab extends StatefulWidget {
  const KnockoutBracketTab({
    super.key,
    required this.competition,
    required this.profiles,
    required this.matches,
    required this.onOpenMatch,
  });

  final Competition competition;
  final List<ParticipantProfile> profiles;
  final List<MatchWithDetails<dynamic>> matches;
  final ValueChanged<String?> onOpenMatch;

  @override
  State<KnockoutBracketTab> createState() => _KnockoutBracketTabState();
}

class _KnockoutBracketTabState extends State<KnockoutBracketTab> {
  MatchStage? _selectedStage;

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
                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    final koMatches = widget.matches
        .where((m) => m.match.stage.isKnockout)
        .toList()
      ..sort((a, b) {
        final rCmp = a.match.roundNumber.compareTo(b.match.roundNumber);
        if (rCmp != 0) return rCmp;
        return (a.match.bracketSlot ?? 0).compareTo(b.match.bracketSlot ?? 0);
      });

    if (koMatches.isEmpty) {
      return const Center(child: Text('No knockout rounds configured.'));
    }

    final stages = <MatchStage>[];
    for (final m in koMatches) {
      if (!stages.contains(m.match.stage)) stages.add(m.match.stage);
    }

    final activeStage =
        _selectedStage != null && stages.contains(_selectedStage)
            ? _selectedStage!
            : stages.first;
    final stageMatches =
        koMatches.where((m) => m.match.stage == activeStage).toList();
    final profileById = {
      for (final p in widget.profiles) p.participant.id: p,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        VarsityCobaltSpacing.pageMargin,
        VarsityCobaltSpacing.gutterLg,
        VarsityCobaltSpacing.pageMargin,
        VarsityCobaltSpacing.gutterXl,
      ),
      children: [
        // Segmented Round Tabs (matching tabs-horizontal)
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
                      borderRadius: BorderRadius.circular(VarsityCobaltRadii.sm),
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

        // Round Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(activeStage.label, style: textTheme.titleMedium),
            Text(
              '${stageMatches.where((m) => m.match.status == MatchStatus.completed).length}/${stageMatches.length} decided',
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterMd),

        // Championship Final spotlight card when Final tab is active and unplayed/decided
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
              padding: const EdgeInsets.only(bottom: VarsityCobaltSpacing.gutterMd),
              child: _BracketTieCard(
                bundle: bundle,
                profileById: profileById,
                onTap: bundle.participants.length == 2 &&
                        bundle.match.status != MatchStatus.cancelled
                    ? () => widget.onOpenMatch(bundle.match.id)
                    : null,
              ),
            ),
          ),
      ],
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
    final details = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    final isCompleted = bundle.match.status == MatchStatus.completed;
    final isBye = bundle.match.status == MatchStatus.cancelled;

    final mp1 = bundle.participants.where((p) => p.slot == 1).firstOrNull;
    final mp2 = bundle.participants.where((p) => p.slot == 2).firstOrNull;
    final p1 = mp1 == null ? null : profileById[mp1.competitionParticipantId];
    final p2 = mp2 == null ? null : profileById[mp2.competitionParticipantId];

    final winnerSlot = _resolveWinnerSlot(mp1, mp2, details, isCompleted);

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
                        ? (details?.penaltiesSide1 != null
                            ? 'FT · PENS (${details!.penaltiesSide1}-${details.penaltiesSide2})'
                            : 'FT · ADVANCES')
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
              score: isCompleted ? '${details?.side1Goals ?? 0}' : (isBye ? 'BYE' : '-'),
              isWinner: winnerSlot == 1 || isBye,
            ),
            if (!isBye) ...[
              Divider(height: 1, color: scheme.surfaceContainer),
              _TieParticipantRow(
                profile: p2,
                placeholder: 'TBD',
                score: isCompleted ? '${details?.side2Goals ?? 0}' : '-',
                isWinner: winnerSlot == 2,
              ),
            ],
          ],
        ),
      ),
    );
  }

  int? _resolveWinnerSlot(
    MatchParticipant? mp1,
    MatchParticipant? mp2,
    FootballMatchDetails? details,
    bool isCompleted,
  ) {
    if (!isCompleted || details == null) return null;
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
              size: 24,
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
          ],
          Expanded(
            child: Text(
              profile?.displayName ?? placeholder,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VarsityCobaltTypography.bodyMd.copyWith(
                fontWeight: isWinner ? FontWeight.w600 : FontWeight.w400,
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
              padding: const EdgeInsets.only(right: VarsityCobaltSpacing.gutterSm),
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
    final details = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    final isCompleted = bundle.match.status == MatchStatus.completed;
    final mp1 = bundle.participants.where((p) => p.slot == 1).firstOrNull;
    final mp2 = bundle.participants.where((p) => p.slot == 2).firstOrNull;
    final p1 = mp1 == null ? null : profileById[mp1.competitionParticipantId];
    final p2 = mp2 == null ? null : profileById[mp2.competitionParticipantId];

    String? championName;
    if (isCompleted && details != null && p1 != null && p2 != null) {
      if (details.side1Goals > details.side2Goals) {
        championName = p1.displayName;
      } else if (details.side2Goals > details.side1Goals) {
        championName = p2.displayName;
      } else if ((details.penaltiesSide1 ?? 0) > (details.penaltiesSide2 ?? 0)) {
        championName = p1.displayName;
      } else {
        championName = p2.displayName;
      }
    }

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterXl),
      decoration: BoxDecoration(
        color: scheme.primary,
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
              color: scheme.onPrimary,
            ),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          Text(
            '${p1?.displayName ?? 'Winner SF 1'} vs ${p2?.displayName ?? 'Winner SF 2'}',
            textAlign: TextAlign.center,
            style: VarsityCobaltTypography.bodySm.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          if (isCompleted && details != null) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            Text(
              '${details.side1Goals} - ${details.side2Goals}',
              style: VarsityCobaltTypography.scoreLgMobile.copyWith(
                color: scheme.onPrimary,
              ),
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
            onPressed: bundle.participants.length == 2 ? onOpenScorekeeper : null,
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
