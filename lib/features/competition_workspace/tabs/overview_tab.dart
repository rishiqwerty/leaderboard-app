import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../domain/games/game_module.dart';
import '../../../domain/models/app_settings.dart';
import '../../../domain/models/competition.dart';
import '../../../domain/models/match_record.dart';
import '../../../domain/models/standings.dart';
import '../../../domain/services/tournament_winner_service.dart';
import '../../../games/cricket/cricket_models.dart';
import '../../../games/football/football_models.dart';
import '../../../ui/theme/varsity_cobalt_theme.dart';
import '../../../ui/theme/varsity_cobalt_tokens.dart';
import '../../../ui/widgets/animated_entrance.dart';
import '../../../ui/widgets/glass_app_bar.dart';
import '../../../ui/widgets/participant_avatar.dart';
import '../../../ui/widgets/score_lock_countdown.dart';
import '../../../ui/widgets/status_pill.dart';
import '../widgets/winner_prompt_sheet.dart';

class OverviewTab extends StatelessWidget {
  const OverviewTab({
    super.key,
    required this.competition,
    this.gameTitle = 'Football (Digital)',
    required this.profiles,
    required this.standings,
    required this.matches,
    this.winner,
    this.onEditName,
    required this.onViewFullTable,
    required this.onViewBracket,
    required this.onOpenMatch,
    this.onLogRoundScores,
    this.onToggleFinishTable,
  });

  final Competition competition;
  final String gameTitle;
  final List<ParticipantProfile> profiles;
  final List<StandingRow> standings;
  final List<MatchWithDetails<dynamic>> matches;
  final TournamentWinner? winner;
  final VoidCallback? onEditName;
  final VoidCallback onViewFullTable;
  final VoidCallback onViewBracket;
  final ValueChanged<String?> onOpenMatch;
  final VoidCallback? onLogRoundScores;
  final VoidCallback? onToggleFinishTable;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final profileById = {for (final p in profiles) p.participant.id: p};
    final standingById = {
      for (final s in standings) s.competitionParticipantId: s,
    };

    final playable = matches
        .where(
          (m) =>
              m.match.status != MatchStatus.cancelled &&
              m.match.status != MatchStatus.voided,
        )
        .toList();
    final completedCount = playable
        .where((m) => m.match.status == MatchStatus.completed)
        .length;

    final liveMatch = playable
        .where((m) =>
            m.match.status == MatchStatus.inProgress &&
            m.participants.length == 2)
        .firstOrNull;

    final upcoming = playable
        .where((m) =>
            m.match.status == MatchStatus.scheduled &&
            m.participants.length == 2)
        .take(3)
        .toList();

    final currentStageLabel = _currentStageLabel(playable);
    final isLocked = competition.isScoreLockedAt(DateTime.now().toUtc());

    return ListView(
      padding: EdgeInsets.fromLTRB(
        VarsityCobaltSpacing.pageMargin,
        GlassAppBar.nestedTabTopPadding(context),
        VarsityCobaltSpacing.pageMargin,
        VarsityCobaltSpacing.gutterXl + 88,
      ),
      children: [
        if (winner != null) ...[
          StaggeredEntrance(
            index: 0,
            child: _WinnerTrophyCard(
              winner: winner!,
              competition: competition,
              isLocked: isLocked,
              onEditName: onEditName,
              onOpenImagePrompt: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => WinnerPromptSheet(
                  competition: competition,
                  gameTitle: gameTitle,
                  winner: winner!,
                  profiles: profiles,
                  standings: standings,
                  matches: matches,
                ),
              ),
            ),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterLg),
        ],

        // Summary Strip (Teams/Players, Played/Rounds, Stage/Mode)
        StaggeredEntrance(
          index: winner != null ? 1 : 0,
          child: Row(
          children: [
            Expanded(
              child: _SummaryStripCard(
                label: profiles.any((p) => p.hasSquad) ? 'TEAMS' : 'PLAYERS',
                value: '${profiles.length}',
                isHighlighted: false,
              ),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
            Expanded(
              child: _SummaryStripCard(
                label: competition.isPointsTableOnly ? 'ROUNDS' : 'PLAYED',
                value: competition.isPointsTableOnly
                    ? '${standings.fold<int>(0, (mx, r) => r.played > mx ? r.played : mx)}'
                    : '$completedCount/${playable.length}',
                isHighlighted: false,
              ),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
            Expanded(
              child: _SummaryStripCard(
                label: competition.isPointsTableOnly ? 'RULE' : 'STAGE',
                value: competition.isPointsTableOnly
                    ? (competition.isLowestScoreWins ? 'Low Wins' : 'High Wins')
                    : currentStageLabel,
                isHighlighted: true,
              ),
            ),
          ],
        ),
        ),

        // Live Match Spotlight
        if (liveMatch != null) ...[
          const SizedBox(height: VarsityCobaltSpacing.section),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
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
                  Text('Live on pitch', style: textTheme.titleMedium),
                ],
              ),
              StatusPill(
                label: _liveBadgeText(liveMatch.details),
                tone: StatusPillTone.success,
                uppercase: true,
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          _LiveSpotlightCard(
            bundle: liveMatch,
            profileById: profileById,
            standingById: standingById,
            onUpdateScore: () => onOpenMatch(liveMatch.match.id),
          ),
        ],

        // Top 4 Standings Preview (when competition has standings table)
        if (competition.format.hasStandingsTable && standings.isNotEmpty) ...[
          const SizedBox(height: VarsityCobaltSpacing.section),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Points table',
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              InkWell(
                onTap: onViewFullTable,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Full table',
                      style: VarsityCobaltTypography.labelSm.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    Icon(Symbols.chevron_right, size: 16, color: scheme.primary),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          _TopFourTableCard(
            rows: standings.take(4).toList(),
            profileById: profileById,
          ),
        ],

        if (competition.isPointsTableOnly) ...[
          const SizedBox(height: VarsityCobaltSpacing.section),
          Text('Card table actions', style: textTheme.titleMedium),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Container(
            padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Track points hand by hand or round by round on one shared table.',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                if (onLogRoundScores != null && !isLocked)
                  FilledButton.icon(
                    onPressed: onLogRoundScores,
                    icon: const Icon(Symbols.add_task, size: 18),
                    label: const Text('Log Round Scores'),
                  ),
                if (onToggleFinishTable != null &&
                    (!isLocked ||
                        competition.status != CompetitionStatus.completed)) ...[
                  const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                  OutlinedButton.icon(
                    onPressed: onToggleFinishTable,
                    icon: Icon(
                      competition.status == CompetitionStatus.completed
                          ? Symbols.lock_open
                          : Symbols.emoji_events,
                      size: 18,
                    ),
                    label: Text(
                      competition.status == CompetitionStatus.completed
                          ? 'Reopen Points Table'
                          : 'End Game & Crown Winner',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ] else ...[
          // Up Next Today
          const SizedBox(height: VarsityCobaltSpacing.section),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Up next',
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (competition.format.hasKnockoutBracket)
                InkWell(
                  onTap: onViewBracket,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View bracket',
                        style: VarsityCobaltTypography.labelSm.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                      Icon(Symbols.chevron_right, size: 16, color: scheme.primary),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          if (upcoming.isEmpty)
            Container(
              padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Text(
                completedCount == playable.length && playable.isNotEmpty
                    ? 'All scheduled matches are completed.'
                    : 'No ready fixtures yet.',
                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            )
          else
            ...upcoming.map((bundle) {
              final mp1 = bundle.participants.where((p) => p.slot == 1).firstOrNull;
              final mp2 = bundle.participants.where((p) => p.slot == 2).firstOrNull;
              final prof1 =
                  mp1 == null ? null : profileById[mp1.competitionParticipantId];
              final prof2 =
                  mp2 == null ? null : profileById[mp2.competitionParticipantId];
              final p1 = prof1?.primaryLabel ?? _nameForSlot(bundle, 1, profileById);
              final p2 = prof2?.primaryLabel ?? _nameForSlot(bundle, 2, profileById);
              final t1 = prof1?.secondaryLabel;
              final t2 = prof2?.secondaryLabel;
              return Padding(
                padding: const EdgeInsets.only(bottom: VarsityCobaltSpacing.gutterSm),
                child: InkWell(
                  onTap: () => onOpenMatch(bundle.match.id),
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
                            borderRadius: BorderRadius.circular(
                              VarsityCobaltRadii.standard,
                            ),
                          ),
                          child: Icon(
                            Symbols.schedule,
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
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (t1 != null || t2 != null)
                                Text(
                                  '${t1 ?? p1} vs ${t2 ?? p2}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontSize: 11,
                                  ),
                                ),
                              Text(
                                bundle.match.matchLabel ?? bundle.match.stage.label,
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusPill(
                          label: 'Score',
                          tone: StatusPillTone.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ],
    );
  }

  String _currentStageLabel(List<MatchWithDetails<dynamic>> playable) {
    final pending =
        playable.where((m) => m.match.status != MatchStatus.completed).toList();
    if (pending.isEmpty) return 'Done';
    final next = pending.first.match;
    return switch (next.stage) {
      MatchStage.league || MatchStage.group => 'MD ${next.roundNumber}',
      MatchStage.playIn => 'Play-In',
      MatchStage.roundOf16 => 'R16',
      MatchStage.quarterFinal => 'QF',
      MatchStage.semiFinal => 'SF',
      MatchStage.finalRound => 'Final',
    };
  }

  String _liveBadgeText(dynamic details) {
    if (details is FootballMatchDetails && details.minuteMark != null) {
      return "LIVE · ${details.minuteMark}'";
    }
    return 'LIVE';
  }

  String _nameForSlot(
    MatchWithDetails<dynamic> bundle,
    int slot,
    Map<String, ParticipantProfile> profileById,
  ) {
    final mp = bundle.participants.where((p) => p.slot == slot).firstOrNull;
    if (mp == null) return 'TBD';
    return profileById[mp.competitionParticipantId]?.primaryLabel ?? 'Player';
  }
}

class _SummaryStripCard extends StatelessWidget {
  const _SummaryStripCard({
    required this.label,
    required this.value,
    required this.isHighlighted,
  });

  final String label;
  final String value;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: isHighlighted
            ? scheme.primaryContainer
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        border: isHighlighted ? null : Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: VarsityCobaltTypography.labelSm.copyWith(
              color: isHighlighted
                  ? Colors.white.withValues(alpha: 0.85)
                  : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VarsityCobaltTypography.headlineMd.copyWith(
              fontFamily: isHighlighted
                  ? VarsityCobaltTypography.displayFont
                  : VarsityCobaltTypography.monoFont,
              color: isHighlighted ? Colors.white : scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveSpotlightCard extends StatelessWidget {
  const _LiveSpotlightCard({
    required this.bundle,
    required this.profileById,
    required this.standingById,
    required this.onUpdateScore,
  });

  final MatchWithDetails<dynamic> bundle;
  final Map<String, ParticipantProfile> profileById;
  final Map<String, StandingRow> standingById;
  final VoidCallback onUpdateScore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final footballDetails = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    final cricketDetails = bundle.details is CricketMatchDetails
        ? bundle.details as CricketMatchDetails
        : null;
    final mp1 = bundle.participants.firstWhere((p) => p.slot == 1);
    final mp2 = bundle.participants.firstWhere((p) => p.slot == 2);
    final p1 = profileById[mp1.competitionParticipantId];
    final p2 = profileById[mp2.competitionParticipantId];
    final s1 = standingById[mp1.competitionParticipantId];
    final s2 = standingById[mp2.competitionParticipantId];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? scheme.primaryContainer : scheme.primary;
    final subInk = Colors.white.withValues(alpha: 0.85);

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                (bundle.match.matchLabel ?? bundle.match.stage.label)
                    .toUpperCase(),
                style: VarsityCobaltTypography.labelSm.copyWith(color: subInk),
              ),
              Text(
                cricketDetails != null
                    ? (cricketDetails.oversLimit != null
                          ? '${cricketDetails.oversLimit} ov'
                          : 'Cricket')
                    : (footballDetails?.periodLabel ?? 'In Progress'),
                style: VarsityCobaltTypography.monoSm.copyWith(
                  color: scheme.secondaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    if (p1 != null)
                      ParticipantAvatar(
                        shortCode: p1.player.shortCode,
                        colorKey: p1.player.badgeColorKey,
                        avatarKey: p1.player.avatarKey,
                        size: 40,
                      ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                    ParticipantNameLabel(
                      name: p1?.primaryLabel ?? 'Player 1',
                      teamLabel: p1?.secondaryLabel,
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
                    if (s1 != null)
                      Text(
                        '#${s1.rank} · ${s1.points.toInt()} pts',
                        style: VarsityCobaltTypography.bodySm.copyWith(
                          color: subInk,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: VarsityCobaltSpacing.gutterSm,
                ),
                child: cricketDetails != null
                    ? Row(
                        children: [
                          Column(
                            children: [
                              Text(
                                '${cricketDetails.runsForSlot(1)}/${cricketDetails.wicketsForSlot(1)}',
                                style: VarsityCobaltTypography.titleMd.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                ),
                              ),
                              Text(
                                '(${cricketDetails.inningsForSlot(1).oversText})',
                                style: VarsityCobaltTypography.monoSm.copyWith(
                                  color: subInk,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              'vs',
                              style: VarsityCobaltTypography.labelSm.copyWith(
                                color: subInk,
                              ),
                            ),
                          ),
                          Column(
                            children: [
                              Text(
                                '${cricketDetails.runsForSlot(2)}/${cricketDetails.wicketsForSlot(2)}',
                                style: VarsityCobaltTypography.titleMd.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                ),
                              ),
                              Text(
                                '(${cricketDetails.inningsForSlot(2).oversText})',
                                style: VarsityCobaltTypography.monoSm.copyWith(
                                  color: subInk,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Text(
                            '${footballDetails?.side1Goals ?? 0}',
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
                            '${footballDetails?.side2Goals ?? 0}',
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
                    if (p2 != null)
                      ParticipantAvatar(
                        shortCode: p2.player.shortCode,
                        colorKey: p2.player.badgeColorKey,
                        avatarKey: p2.player.avatarKey,
                        size: 40,
                      ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                    ParticipantNameLabel(
                      name: p2?.primaryLabel ?? 'Player 2',
                      teamLabel: p2?.secondaryLabel,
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
                    if (s2 != null)
                      Text(
                        '#${s2.rank} · ${s2.points.toInt()} pts',
                        style: VarsityCobaltTypography.bodySm.copyWith(
                          color: subInk,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FilledButton(
                  onPressed: onUpdateScore,
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.secondaryContainer,
                    foregroundColor: scheme.onSecondaryContainer,
                    padding: const EdgeInsets.symmetric(
                      horizontal: VarsityCobaltSpacing.gutterMd,
                      vertical: VarsityCobaltSpacing.gutterSm,
                    ),
                  ),
                  child: const Text('Update Score'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopFourTableCard extends StatelessWidget {
  const _TopFourTableCard({
    required this.rows,
    required this.profileById,
  });

  final List<StandingRow> rows;
  final Map<String, ParticipantProfile> profileById;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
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
                  width: 28,
                  child: Text(
                    '#',
                    style: VarsityCobaltTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'PLAYER',
                    style: VarsityCobaltTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                _HeaderCell('MP', scheme.onSurfaceVariant),
                _HeaderCell('GD', scheme.onSurfaceVariant),
                _HeaderCell('PTS', scheme.onSurface),
              ],
            ),
          ),
          ...rows.map((row) {
            final profile = profileById[row.competitionParticipantId];
            final gd = (row.gameStats['gd'] ?? 0).toInt();
            final gdText = gd > 0 ? '+$gd' : '$gd';
            final gdColor = gd > 0
                ? scheme.secondary
                : (gd < 0 ? scheme.error : scheme.onSurfaceVariant);

            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: VarsityCobaltSpacing.gutterMd,
                vertical: VarsityCobaltSpacing.gutterMd,
              ),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: scheme.surfaceContainer)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${row.rank}',
                          style: VarsityCobaltTypography.monoSm.copyWith(
                            color: scheme.onSecondaryContainer,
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
                          const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                        ],
                        Expanded(
                          child: ParticipantNameLabel(
                            name: profile?.primaryLabel ?? 'Player',
                            teamLabel: profile?.secondaryLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatCell('${row.played}', scheme.onSurfaceVariant),
                  _StatCell(gdText, gdColor),
                  _StatCell(
                    row.points == row.points.roundToDouble()
                        ? '${row.points.toInt()}'
                        : row.points.toStringAsFixed(1),
                    scheme.onSurface,
                    bold: true,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      child: Text(
        text,
        textAlign: TextAlign.right,
        style: VarsityCobaltTypography.labelSm.copyWith(color: color),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell(this.text, this.color, {this.bold = false});

  final String text;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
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

class _WinnerTrophyCard extends StatelessWidget {
  const _WinnerTrophyCard({
    required this.winner,
    required this.competition,
    required this.isLocked,
    this.onEditName,
    this.onOpenImagePrompt,
  });

  final TournamentWinner winner;
  final Competition competition;
  final bool isLocked;
  final VoidCallback? onEditName;
  final VoidCallback? onOpenImagePrompt;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final design = AppAppearanceExtension.of(context).winnerDesign;
    final cardBg = isDark ? scheme.primaryContainer : scheme.primary;
    final subInk = Colors.white.withValues(alpha: 0.85);

    if (design == AppWinnerDesign.championPodium) {
      return Container(
        padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              cardBg,
              Color.lerp(cardBg, scheme.secondaryContainer, 0.18) ?? cardBg,
            ],
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: scheme.secondaryContainer.withValues(alpha: 0.35),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                Symbols.workspace_premium,
                size: 30,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            Text(
              'CHAMPION PODIUM',
              style: VarsityCobaltTypography.labelSm.copyWith(
                color: scheme.secondaryContainer,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterXs),
            Text(
              winner.profile.primaryLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: VarsityCobaltTypography.headlineLg.copyWith(
                color: Colors.white,
              ),
            ),
            if (winner.profile.secondaryLabel != null) ...[
              const SizedBox(height: 2),
              Text(
                winner.profile.secondaryLabel!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VarsityCobaltTypography.labelSm.copyWith(
                  color: scheme.secondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 2),
            Text(
              winner.summaryLabel,
              textAlign: TextAlign.center,
              style: VarsityCobaltTypography.bodySm.copyWith(color: subInk),
            ),
            if (onOpenImagePrompt != null) ...[
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onOpenImagePrompt,
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.secondaryContainer,
                    foregroundColor: scheme.onSecondaryContainer,
                  ),
                  icon: const Icon(Symbols.auto_awesome, size: 18),
                  label: const Text('Generate Winner Chart Prompt'),
                ),
              ),
            ],
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            _WinnerFooterBar(
              competition: competition,
              isLocked: isLocked,
              inkColor: subInk,
              editColor: scheme.secondaryContainer,
              dividerColor: Colors.white.withValues(alpha: 0.18),
              onEditName: onEditName,
            ),
          ],
        ),
      );
    }

    if (design == AppWinnerDesign.minimalTicket) {
      return Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
          border: Border.all(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Container(
          padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: scheme.primary, width: 5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ParticipantAvatar(
                    shortCode: winner.profile.player.shortCode,
                    colorKey: winner.profile.player.badgeColorKey,
                    avatarKey: winner.profile.player.avatarKey,
                    size: 44,
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOURNAMENT WINNER',
                          style: VarsityCobaltTypography.labelSm.copyWith(
                            color: scheme.primary,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          winner.profile.primaryLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VarsityCobaltTypography.headlineMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        if (winner.profile.secondaryLabel != null)
                          Text(
                            winner.profile.secondaryLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VarsityCobaltTypography.labelSm.copyWith(
                              color: scheme.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        Text(
                          winner.summaryLabel,
                          style: VarsityCobaltTypography.bodySm.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Symbols.emoji_events, size: 28, color: scheme.primary),
                ],
              ),
              if (onOpenImagePrompt != null) ...[
                const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                FilledButton.tonalIcon(
                  onPressed: onOpenImagePrompt,
                  icon: const Icon(Symbols.auto_awesome, size: 18),
                  label: const Text('Generate Winner Chart Prompt'),
                ),
              ],
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
              _WinnerFooterBar(
                competition: competition,
                isLocked: isLocked,
                inkColor: scheme.onSurfaceVariant,
                editColor: scheme.primary,
                dividerColor: scheme.surfaceContainer,
                onEditName: onEditName,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Symbols.emoji_events,
                  size: 24,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: VarsityCobaltSpacing.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOURNAMENT WINNER',
                      style: VarsityCobaltTypography.labelSm.copyWith(
                        color: scheme.secondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      winner.profile.primaryLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VarsityCobaltTypography.headlineMd.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    if (winner.profile.secondaryLabel != null) ...[
                      const SizedBox(height: 1),
                      Text(
                        winner.profile.secondaryLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VarsityCobaltTypography.labelSm.copyWith(
                          color: scheme.secondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    Text(
                      winner.summaryLabel,
                      style: VarsityCobaltTypography.bodySm.copyWith(
                        color: subInk,
                      ),
                    ),
                  ],
                ),
              ),
              ParticipantAvatar(
                shortCode: winner.profile.player.shortCode,
                colorKey: winner.profile.player.badgeColorKey,
                avatarKey: winner.profile.player.avatarKey,
                size: 42,
              ),
            ],
          ),
          if (onOpenImagePrompt != null) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onOpenImagePrompt,
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.secondaryContainer,
                  foregroundColor: scheme.onSecondaryContainer,
                ),
                icon: const Icon(Symbols.auto_awesome, size: 18),
                label: const Text('Generate Winner Chart Prompt'),
              ),
            ),
          ],
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          _WinnerFooterBar(
            competition: competition,
            isLocked: isLocked,
            inkColor: subInk,
            editColor: scheme.secondaryContainer,
            dividerColor: Colors.white.withValues(alpha: 0.18),
            onEditName: onEditName,
          ),
        ],
      ),
    );
  }
}

class _WinnerFooterBar extends StatelessWidget {
  const _WinnerFooterBar({
    required this.competition,
    required this.isLocked,
    required this.inkColor,
    required this.editColor,
    required this.dividerColor,
    this.onEditName,
  });

  final Competition competition;
  final bool isLocked;
  final Color inkColor;
  final Color editColor;
  final Color dividerColor;
  final VoidCallback? onEditName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: VarsityCobaltSpacing.gutterSm),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: dividerColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  isLocked
                      ? Symbols.lock
                      : (competition.scoreLockHours != null
                          ? Symbols.timer
                          : Symbols.verified),
                  size: 14,
                  color: inkColor,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: ScoreLockCountdownText(
                    competition: competition,
                    style: VarsityCobaltTypography.bodySm.copyWith(
                      color: inkColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (onEditName != null) ...[
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: onEditName,
              style: TextButton.styleFrom(
                foregroundColor: editColor,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Symbols.edit, size: 14),
              label: const Text('Edit name'),
            ),
          ],
        ],
      ),
    );
  }
}
