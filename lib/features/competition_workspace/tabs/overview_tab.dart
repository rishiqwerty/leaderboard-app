import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../app/providers.dart';
import '../../../domain/games/game_module.dart';
import '../../../domain/models/app_settings.dart';
import '../../../domain/models/competition.dart';
import '../../../domain/models/match_record.dart';
import '../../../domain/models/standings.dart';
import '../../../domain/services/tournament_winner_service.dart';
import '../../../games/cricket/cricket_models.dart';
import '../../../games/cricket/cricket_module.dart';
import '../../../games/football/football_models.dart';
import '../../../ui/theme/varsity_cobalt_theme.dart';
import '../../../ui/theme/varsity_cobalt_tokens.dart';
import '../../../ui/widgets/animated_entrance.dart';
import '../../../ui/widgets/glass_app_bar.dart';
import '../../../ui/widgets/participant_avatar.dart';
import '../../../ui/widgets/score_lock_countdown.dart';
import '../../../ui/widgets/status_pill.dart';
import '../../../ui/widgets/tournament_logo.dart';
import '../widgets/winner_prompt_sheet.dart';

enum _OverviewSection { summary, stats, lineups, fixtures }

class OverviewTab extends StatefulWidget {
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
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> {
  _OverviewSection _section = _OverviewSection.summary;
  int _statsFilterIndex = 0; // 0 = Match / Overall, 1 = Top Seeds H2H

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final profileById = {
      for (final p in widget.profiles) p.participant.id: p,
    };
    final standingById = {
      for (final s in widget.standings) s.competitionParticipantId: s,
    };

    final playable = widget.matches
        .where(
          (m) =>
              m.match.status != MatchStatus.cancelled &&
              m.match.status != MatchStatus.voided,
        )
        .toList();
    final completedMatches = playable
        .where((m) => m.match.status == MatchStatus.completed)
        .toList();
    final completedCount = completedMatches.length;

    final liveMatch = playable
        .where(
          (m) =>
              m.match.status == MatchStatus.inProgress &&
              m.participants.length == 2,
        )
        .firstOrNull;

    final upcoming = playable
        .where(
          (m) =>
              m.match.status == MatchStatus.scheduled &&
              m.participants.length == 2,
        )
        .toList();

    final latestCompletedMatch = (completedMatches
            .where((m) => m.participants.length == 2)
            .toList()
          ..sort((a, b) {
            final ta = a.match.playedAt ?? a.match.updatedAt;
            final tb = b.match.playedAt ?? b.match.updatedAt;
            return tb.compareTo(ta);
          }))
        .firstOrNull;

    final heroMatch = liveMatch ?? latestCompletedMatch ?? upcoming.firstOrNull;
    final isCricket = widget.competition.gameId == CricketModule.gameSlug;
    final isTeam =
        isCricket ||
        widget.competition.gameId == 'football_team' ||
        widget.profiles.any((p) => p.hasSquad);

    final currentStageLabel = _currentStageLabel(playable);
    final isLocked = widget.competition.isScoreLockedAt(DateTime.now().toUtc());

    // Resolve pair for Dual-Side H2H Stat Comparison Bars
    final comparisonPair = _resolveComparisonPair(
      heroMatch: heroMatch,
      standings: widget.standings,
      profiles: widget.profiles,
      profileById: profileById,
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(
        0,
        GlassAppBar.nestedTabTopPadding(context),
        0,
        VarsityCobaltSpacing.gutterXl + 88,
      ),
      children: [
        // 1. Royal Cobalt Hero Banner + Overlapping Dark Match / Champion Card
        StaggeredEntrance(
          index: 0,
          child: _CobaltOverlappingHero(
            competition: widget.competition,
            gameTitle: widget.gameTitle,
            winner: widget.winner,
            heroMatch: heroMatch,
            profileById: profileById,
            standingById: standingById,
            isTeam: isTeam,
            isLocked: isLocked,
            completedCount: completedCount,
            totalPlayable: playable.length,
            onEditName: widget.onEditName,
            onOpenMatch: widget.onOpenMatch,
            onOpenImagePrompt: widget.winner == null
                ? null
                : () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      showDragHandle: true,
                      builder: (_) => WinnerPromptSheet(
                        competition: widget.competition,
                        gameTitle: widget.gameTitle,
                        winner: widget.winner!,
                        profiles: widget.profiles,
                        standings: widget.standings,
                        matches: widget.matches,
                      ),
                    ),
            onLogRoundScores: widget.onLogRoundScores,
            onToggleFinishTable: widget.onToggleFinishTable,
          ),
        ),

        const SizedBox(height: VarsityCobaltSpacing.gutterMd),

        // 2. Telemetry Summary Strip (preserves PLAYERS/TEAMS + PLAYED + STAGE)
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: VarsityCobaltSpacing.pageMargin,
          ),
          child: StaggeredEntrance(
            index: 1,
            child: Row(
              children: [
                Expanded(
                  child: _SummaryStripCard(
                    label: isTeam ? 'TEAMS' : 'PLAYERS',
                    value: '${widget.profiles.length}',
                    isHighlighted: false,
                  ),
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                Expanded(
                  child: _SummaryStripCard(
                    label: widget.competition.isPointsTableOnly
                        ? 'ROUNDS'
                        : 'PLAYED',
                    value: widget.competition.isPointsTableOnly
                        ? '${widget.standings.fold<int>(0, (mx, r) => r.played > mx ? r.played : mx)}'
                        : '$completedCount/${playable.length}',
                    isHighlighted: false,
                  ),
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                Expanded(
                  child: _SummaryStripCard(
                    label: widget.competition.isPointsTableOnly
                        ? 'RULE'
                        : (widget.competition.isQuickMatch ? 'FORMAT' : 'STAGE'),
                    value: widget.competition.isPointsTableOnly
                        ? (widget.competition.isLowestScoreWins
                              ? 'Low Wins'
                              : 'High Wins')
                        : (widget.competition.isQuickMatch
                              ? (isCricket ? 'Quick Match' : 'Single')
                              : currentStageLabel),
                    isHighlighted: true,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: VarsityCobaltSpacing.gutterLg),

        // 3. SportsEye-style Underline Section Tabs (Summary | Stats | Line-Ups | Fixtures)
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: VarsityCobaltSpacing.pageMargin,
          ),
          child: _SectionUnderlineStrip(
            selected: _section,
            isPointsTableOnly: widget.competition.isPointsTableOnly,
            isTeam: isTeam,
            onChanged: (next) => setState(() => _section = next),
          ),
        ),

        const SizedBox(height: VarsityCobaltSpacing.gutterMd),

        // Section Content
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: VarsityCobaltSpacing.pageMargin,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // SUMMARY SPOTLIGHT: Upcoming Next Match OR Tournament/Match Completed Summary
              if (_section == _OverviewSection.summary &&
                  !widget.competition.isPointsTableOnly) ...[
                _SummaryNextOrCompletedCard(
                  competition: widget.competition,
                  winner: widget.winner,
                  nextMatch: liveMatch ?? upcoming.firstOrNull,
                  completedCount: completedCount,
                  totalPlayable: playable.length,
                  profileById: profileById,
                  isTeam: isTeam,
                  isCricket: isCricket,
                  onOpenMatch: widget.onOpenMatch,
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterMd),
              ],

              // STATS / H2H COMPARISON BARS (exclusive to Stats tab)
              if (_section == _OverviewSection.stats &&
                  comparisonPair != null) ...[
                _ComparisonStatsSection(
                  competition: widget.competition,
                  side1: comparisonPair.$1,
                  side2: comparisonPair.$2,
                  heroMatch: heroMatch,
                  standingById: standingById,
                  standings: widget.standings,
                  profileById: profileById,
                  isTeam: isTeam,
                  isCricket: isCricket,
                  filterIndex: _statsFilterIndex,
                  onFilterChanged: (idx) =>
                      setState(() => _statsFilterIndex = idx),
                  showEmptyNote: true,
                ),
                const SizedBox(height: VarsityCobaltSpacing.section),
              ] else if (_section == _OverviewSection.stats) ...[
                _EmptyOverviewCard(
                  icon: Symbols.bar_chart,
                  title: 'No match stats recorded yet',
                  subtitle:
                      'Play or score at least one match to compare head-to-head statistics.',
                ),
                const SizedBox(height: VarsityCobaltSpacing.section),
              ],

              // LINE-UPS / ROSTERS SECTION (focused view)
              if (_section == _OverviewSection.lineups) ...[
                _ParticipantsLineupsSection(
                  profiles: widget.profiles,
                  standingById: standingById,
                  isTeam: isTeam,
                  isCricket: isCricket,
                ),
              ],

              // CARD TABLE ACTIONS (in Summary or Fixtures)
              if (widget.competition.isPointsTableOnly &&
                  (_section == _OverviewSection.summary ||
                      _section == _OverviewSection.fixtures)) ...[
                _CardTableActionsCard(
                  competition: widget.competition,
                  isLocked: isLocked,
                  onLogRoundScores: widget.onLogRoundScores,
                  onToggleFinishTable: widget.onToggleFinishTable,
                ),
                const SizedBox(height: VarsityCobaltSpacing.section),
              ],

              // POINTS TABLE PREVIEW (in Summary when applicable)
              if (_section == _OverviewSection.summary &&
                  widget.competition.format.hasStandingsTable &&
                  !widget.competition.isQuickMatch &&
                  widget.standings.isNotEmpty) ...[
                _SectionTitleRow(
                  title: 'Points table',
                  actionLabel: 'Full table',
                  onActionTap: widget.onViewFullTable,
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                _TopFourTableCard(
                  rows: widget.standings.take(4).toList(),
                  profileById: profileById,
                  isCricket: isCricket,
                  isTableOnly: widget.competition.isPointsTableOnly,
                ),
                const SizedBox(height: VarsityCobaltSpacing.section),
              ],

              // MATCHES / FIXTURES WITH LEFT ACCENT BARS (in Summary and Fixtures tabs)
              if (!widget.competition.isPointsTableOnly &&
                  (_section == _OverviewSection.summary ||
                      _section == _OverviewSection.fixtures)) ...[
                _SectionTitleRow(
                  title: _section == _OverviewSection.fixtures
                      ? 'All matches'
                      : (upcoming.isNotEmpty ? 'Up next' : 'Recent matches'),
                  actionLabel: widget.competition.format.hasKnockoutBracket
                      ? 'View bracket'
                      : null,
                  onActionTap: widget.competition.format.hasKnockoutBracket
                      ? widget.onViewBracket
                      : null,
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                ..._buildMatchesList(
                  context,
                  scheme: scheme,
                  textTheme: textTheme,
                  playable: playable,
                  liveMatch: liveMatch,
                  upcoming: upcoming,
                  completed: completedMatches,
                  profileById: profileById,
                  isTeam: isTeam,
                  showAll: _section == _OverviewSection.fixtures,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildMatchesList(
    BuildContext context, {
    required ColorScheme scheme,
    required TextTheme textTheme,
    required List<MatchWithDetails<dynamic>> playable,
    required MatchWithDetails<dynamic>? liveMatch,
    required List<MatchWithDetails<dynamic>> upcoming,
    required List<MatchWithDetails<dynamic>> completed,
    required Map<String, ParticipantProfile> profileById,
    required bool isTeam,
    required bool showAll,
  }) {
    final ready = playable.where((m) => m.participants.length == 2).toList();
    if (!showAll) {
      final items = [
        ?liveMatch,
        ...upcoming.take(3),
        if (upcoming.isEmpty) ...completed.take(3),
      ];
      if (items.isEmpty) {
        return [
          _EmptyOverviewCard(
            icon: Symbols.schedule,
            title: completed.length == playable.length && playable.isNotEmpty
                ? 'All scheduled matches are completed.'
                : 'No ready fixtures yet.',
            subtitle: 'Check Fixtures or Bracket as earlier rounds finish.',
          ),
        ];
      }
      return [
        for (final bundle in items)
          Padding(
            padding: const EdgeInsets.only(bottom: VarsityCobaltSpacing.gutterSm),
            child: _LeftAccentMatchRowCard(
              bundle: bundle,
              profileById: profileById,
              isTeam: isTeam,
              onTap: () => widget.onOpenMatch(bundle.match.id),
            ),
          ),
      ];
    }

    if (ready.isEmpty) {
      return [
        _EmptyOverviewCard(
          icon: Symbols.schedule,
          title: completed.length == playable.length && playable.isNotEmpty
              ? 'All scheduled matches are completed.'
              : 'No ready fixtures yet.',
          subtitle: 'Check Bracket as earlier rounds finish.',
        ),
      ];
    }

    // Group fixtures cleanly by Stage / Matchday into expandable accordion sections.
    final grouped = <String, List<MatchWithDetails<dynamic>>>{};
    for (final bundle in ready) {
      final label = (bundle.match.stage == MatchStage.league ||
              bundle.match.stage == MatchStage.group)
          ? '${bundle.match.stage.label} · Matchday ${bundle.match.roundNumber}'
          : bundle.match.stage.label;
      grouped.putIfAbsent(label, () => []).add(bundle);
    }

    return [
      for (final entry in grouped.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: VarsityCobaltSpacing.gutterMd),
          child: _ExpandableFixtureGroup(
            title: entry.key,
            matches: entry.value,
            profileById: profileById,
            isTeam: isTeam,
            initiallyExpanded: true,
            onOpenMatch: widget.onOpenMatch,
          ),
        ),
    ];
  }

  (ParticipantProfile, ParticipantProfile)? _resolveComparisonPair({
    required MatchWithDetails<dynamic>? heroMatch,
    required List<StandingRow> standings,
    required List<ParticipantProfile> profiles,
    required Map<String, ParticipantProfile> profileById,
  }) {
    if (_statsFilterIndex == 1 && standings.length >= 2) {
      final p1 = profileById[standings[0].competitionParticipantId];
      final p2 = profileById[standings[1].competitionParticipantId];
      if (p1 != null && p2 != null) return (p1, p2);
    }
    if (heroMatch != null && heroMatch.participants.length == 2) {
      final mp1 = heroMatch.participants.where((p) => p.slot == 1).firstOrNull;
      final mp2 = heroMatch.participants.where((p) => p.slot == 2).firstOrNull;
      final p1 = mp1 == null ? null : profileById[mp1.competitionParticipantId];
      final p2 = mp2 == null ? null : profileById[mp2.competitionParticipantId];
      if (p1 != null && p2 != null) return (p1, p2);
    }
    if (standings.length >= 2) {
      final p1 = profileById[standings[0].competitionParticipantId];
      final p2 = profileById[standings[1].competitionParticipantId];
      if (p1 != null && p2 != null) return (p1, p2);
    }
    if (profiles.length >= 2) {
      return (profiles[0], profiles[1]);
    }
    return null;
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
}

/// Top Royal Cobalt header backdrop straddled by an overlapping dark elevated card,
/// inspired cleanly by modern live sports overview pages while honoring active themes.
class _CobaltOverlappingHero extends StatelessWidget {
  const _CobaltOverlappingHero({
    required this.competition,
    required this.gameTitle,
    required this.winner,
    required this.heroMatch,
    required this.profileById,
    required this.standingById,
    required this.isTeam,
    required this.isLocked,
    required this.completedCount,
    required this.totalPlayable,
    this.onEditName,
    required this.onOpenMatch,
    this.onOpenImagePrompt,
    this.onLogRoundScores,
    this.onToggleFinishTable,
  });

  final Competition competition;
  final String gameTitle;
  final TournamentWinner? winner;
  final MatchWithDetails<dynamic>? heroMatch;
  final Map<String, ParticipantProfile> profileById;
  final Map<String, StandingRow> standingById;
  final bool isTeam;
  final bool isLocked;
  final int completedCount;
  final int totalPlayable;
  final VoidCallback? onEditName;
  final ValueChanged<String?> onOpenMatch;
  final VoidCallback? onOpenImagePrompt;
  final VoidCallback? onLogRoundScores;
  final VoidCallback? onToggleFinishTable;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cobaltTop = isDark ? scheme.primaryContainer : scheme.primary;
    final cobaltBottom =
        Color.lerp(cobaltTop, Colors.black, isDark ? 0.28 : 0.14) ?? cobaltTop;
    final floatingCardBg = isDark
        ? Color.lerp(scheme.surfaceContainerHigh, const Color(0xFF14161D), 0.6)!
        : scheme.surfaceContainerLowest;
    final cardBorder = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : scheme.outlineVariant;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Royal Cobalt banner backdrop across the top edge
        Container(
          height: 118,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [cobaltTop, cobaltBottom],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            VarsityCobaltSpacing.gutterLg,
            12,
            VarsityCobaltSpacing.gutterLg,
            0,
          ),
          alignment: Alignment.topCenter,
          child: Row(
            children: [
              if (competition.hasLogo) ...[
                TournamentLogo(
                  logoKey: competition.logoKey,
                  customLogoPath: competition.customLogoPath,
                  size: 24,
                  borderColor: Colors.white.withValues(alpha: 0.35),
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
              ],
              Expanded(
                child: Text(
                  '${gameTitle.toUpperCase()} · ${(competition.isQuickMatch ? 'Single Match' : (competition.isPointsTableOnly ? 'Points Table' : competition.format.label)).toUpperCase()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VarsityCobaltTypography.labelSm.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
                ),
                child: Text(
                  competition.isPointsTableOnly
                      ? (competition.status == CompetitionStatus.completed
                            ? 'DECIDED'
                            : 'ACTIVE')
                      : '${totalPlayable == 0 ? 0 : ((completedCount / totalPlayable) * 100).round()}%',
                  style: VarsityCobaltTypography.monoSm.copyWith(
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Overlapping Elevated Match / Winner Card
        Padding(
          padding: const EdgeInsets.fromLTRB(
            VarsityCobaltSpacing.pageMargin,
            44,
            VarsityCobaltSpacing.pageMargin,
            0,
          ),
          child: Material(
            color: floatingCardBg,
            elevation: isDark ? 6 : 3,
            shadowColor: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
              side: BorderSide(color: cardBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
              child: _buildHeroInner(context, scheme, textTheme, isDark),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroInner(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme,
    bool isDark,
  ) {
    if (winner != null) {
      return _WinnerTrophyCard(
        winner: winner!,
        competition: competition,
        heroMatch: heroMatch,
        profileById: profileById,
        isTeam: isTeam,
        isLocked: isLocked,
        onEditName: onEditName,
        onOpenImagePrompt: onOpenImagePrompt,
      );
    }

    if (heroMatch != null && !competition.isPointsTableOnly) {
      return _FloatingMatchScoreContent(
        bundle: heroMatch!,
        competition: competition,
        profileById: profileById,
        standingById: standingById,
        isTeam: isTeam,
        isLocked: isLocked,
        onOpenMatch: () => onOpenMatch(heroMatch!.match.id),
      );
    }

    // Points table only / empty starter state inside overlapping hero card
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          competition.name,
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          competition.isPointsTableOnly
              ? (competition.isLowestScoreWins
                    ? 'Lowest cumulative score wins'
                    : 'Highest cumulative score wins')
              : 'Schedule matches and start scoring',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterMd),
        if (competition.isPointsTableOnly && onLogRoundScores != null && !isLocked)
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onLogRoundScores,
              icon: const Icon(Symbols.add_task, size: 18),
              label: const Text('Log Round Scores'),
            ),
          )
        else
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => onOpenMatch(null),
              icon: const Icon(Symbols.scoreboard, size: 18),
              label: const Text('Open Scorekeeper'),
            ),
          ),
      ],
    );
  }
}

/// Center floating matchup card modeled directly on the reference right-hand Hero Card.
class _FloatingMatchScoreContent extends StatelessWidget {
  const _FloatingMatchScoreContent({
    required this.bundle,
    required this.competition,
    required this.profileById,
    required this.standingById,
    required this.isTeam,
    required this.isLocked,
    required this.onOpenMatch,
  });

  final MatchWithDetails<dynamic> bundle;
  final Competition competition;
  final Map<String, ParticipantProfile> profileById;
  final Map<String, StandingRow> standingById;
  final bool isTeam;
  final bool isLocked;
  final VoidCallback onOpenMatch;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final football = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    final cricket = bundle.details is CricketMatchDetails
        ? bundle.details as CricketMatchDetails
        : null;

    final mp1 = bundle.participants.where((p) => p.slot == 1).firstOrNull;
    final mp2 = bundle.participants.where((p) => p.slot == 2).firstOrNull;
    final p1 = mp1 == null ? null : profileById[mp1.competitionParticipantId];
    final p2 = mp2 == null ? null : profileById[mp2.competitionParticipantId];
    final st1 = mp1 == null ? null : standingById[mp1.competitionParticipantId];
    final st2 = mp2 == null ? null : standingById[mp2.competitionParticipantId];

    final name1 = p1?.primaryDisplayName(isTeamGame: isTeam) ?? 'Team 1';
    final name2 = p2?.primaryDisplayName(isTeamGame: isTeam) ?? 'Team 2';
    final sub1 = p1?.secondaryDisplayLabel(isTeamGame: isTeam) ??
        (st1 != null ? 'Rank #${st1.rank}' : 'Home');
    final sub2 = p2?.secondaryDisplayLabel(isTeamGame: isTeam) ??
        (st2 != null ? 'Rank #${st2.rank}' : 'Away');

    final isLive = bundle.match.status == MatchStatus.inProgress;
    final isCompleted = bundle.match.status == MatchStatus.completed;
    final statusBadge = isLive
        ? (football?.minuteMark != null ? "${football!.minuteMark}'" : 'LIVE')
        : (isCompleted ? 'FT' : 'UPCOMING');
    final stageLine = bundle.match.matchLabel ?? bundle.match.stage.label;
    final metaLine = cricket != null
        ? (cricket.oversLimit != null
              ? '${cricket.oversLimit} Overs · ${cricket.scoringMode.label}'
              : 'Cricket · ${cricket.scoringMode.label}')
        : competition.name;

    return Column(
      children: [
        // Centered competition + matchup title + round context
        Text(
          metaLine,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '$name1 vs $name2',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: textTheme.labelMedium?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          stageLine,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: VarsityCobaltTypography.labelSm.copyWith(
            color: scheme.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterMd),

        // 3-Column Scoreboard: Crest 1 | Score + Live Dot | Crest 2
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
                      size: 48,
                    ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                  Text(
                    name1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    sub1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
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
                  if (cricket != null) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          children: [
                            Text(
                              '${cricket.runsForSlot(1)}/${cricket.wicketsForSlot(1)}',
                              style: VarsityCobaltTypography.headlineMd
                                  .copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '(${cricket.inningsForSlot(1).oversText})',
                              style: VarsityCobaltTypography.monoSm.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            ':',
                            style: VarsityCobaltTypography.titleMd.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              '${cricket.runsForSlot(2)}/${cricket.wicketsForSlot(2)}',
                              style: VarsityCobaltTypography.headlineMd
                                  .copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '(${cricket.inningsForSlot(2).oversText})',
                              style: VarsityCobaltTypography.monoSm.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ] else ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedScoreDigit(
                          score: football?.side1Goals ?? 0,
                          style: VarsityCobaltTypography.scoreLgMobile.copyWith(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            ':',
                            style: VarsityCobaltTypography.headlineMd.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        AnimatedScoreDigit(
                          score: football?.side2Goals ?? 0,
                          style: VarsityCobaltTypography.scoreLgMobile.copyWith(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: isLive
                              ? scheme.secondary
                              : (isCompleted
                                    ? scheme.primary
                                    : scheme.outlineVariant),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        statusBadge,
                        style: VarsityCobaltTypography.monoSm.copyWith(
                          color: isLive
                              ? scheme.secondary
                              : scheme.onSurfaceVariant,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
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
                  if (p2 != null)
                    ParticipantAvatar(
                      shortCode: p2.player.shortCode,
                      colorKey: p2.player.badgeColorKey,
                      avatarKey: p2.player.avatarKey,
                      size: 48,
                    ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                  Text(
                    name2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    sub2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (cricket != null) ...[
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Text(
            CricketModule.describeMatchResult(
              details: cricket,
              team1Name: name1,
              team2Name: name2,
              isCompleted: isCompleted,
            ),
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (!isLocked) ...[
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: onOpenMatch,
              icon: Icon(
                isLive ? Symbols.scoreboard : Symbols.edit,
                size: 16,
              ),
              label: Text(
                isLive
                    ? 'Update Score'
                    : (isCompleted ? 'Edit Scorecard' : 'Enter Score'),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Clean underline section navigation modeled after `Info | Stats | Line-Ups | Summary`.
class _SectionUnderlineStrip extends StatelessWidget {
  const _SectionUnderlineStrip({
    required this.selected,
    required this.isPointsTableOnly,
    required this.isTeam,
    required this.onChanged,
  });

  final _OverviewSection selected;
  final bool isPointsTableOnly;
  final bool isTeam;
  final ValueChanged<_OverviewSection> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tabs = [
      (_OverviewSection.summary, 'Summary'),
      (_OverviewSection.stats, 'Stats'),
      (_OverviewSection.lineups, isTeam ? 'Line-Ups' : 'Players'),
      if (!isPointsTableOnly) (_OverviewSection.fixtures, 'Fixtures'),
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = selected == tab.$1;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(tab.$1),
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.sm),
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tab.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? scheme.secondary
                                : scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedContainer(
                      duration: VarsityCobaltMotion.stateChange,
                      height: 2.5,
                      width: isSelected ? 40 : 0,
                      decoration: BoxDecoration(
                        color: scheme.secondary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Dual-side comparison bar rows directly matching the reference mockup's stat bars,
/// computed strictly from real match / standings data stored locally.
class _ComparisonStatsSection extends StatelessWidget {
  const _ComparisonStatsSection({
    required this.competition,
    required this.side1,
    required this.side2,
    required this.heroMatch,
    required this.standingById,
    required this.standings,
    required this.profileById,
    required this.isTeam,
    required this.isCricket,
    required this.filterIndex,
    required this.onFilterChanged,
    this.showEmptyNote = false,
  });

  final Competition competition;
  final ParticipantProfile side1;
  final ParticipantProfile side2;
  final MatchWithDetails<dynamic>? heroMatch;
  final Map<String, StandingRow> standingById;
  final List<StandingRow> standings;
  final Map<String, ParticipantProfile> profileById;
  final bool isTeam;
  final bool isCricket;
  final int filterIndex;
  final ValueChanged<int> onFilterChanged;
  final bool showEmptyNote;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final st1 = standingById[side1.participant.id];
    final st2 = standingById[side2.participant.id];
    final name1 = side1.primaryDisplayName(isTeamGame: isTeam);
    final name2 = side2.primaryDisplayName(isTeamGame: isTeam);

    final bars = _buildBars(st1, st2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Filter pill strip ("Overall / Match" vs "Top Seeds")
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _PillToggle(
                label: heroMatch != null ? 'Matchup' : 'Top 2 H2H',
                selected: filterIndex == 0,
                onTap: () => onFilterChanged(0),
              ),
              if (standings.length >= 2) ...[
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                _PillToggle(
                  label: '#1 vs #2 Leaders',
                  selected: filterIndex == 1,
                  onTap: () => onFilterChanged(1),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterMd),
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.secondary,
                      ),
                    ),
                  ),
                  Text(
                    'VS',
                    style: VarsityCobaltTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      name2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
              ...bars.map(
                (bar) => Padding(
                  padding: const EdgeInsets.only(
                    bottom: VarsityCobaltSpacing.gutterMd,
                  ),
                  child: _DualStatBarRow(
                    label: bar.label,
                    leftText: bar.leftText,
                    rightText: bar.rightText,
                    leftValue: bar.leftVal,
                    rightValue: bar.rightVal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<({String label, String leftText, String rightText, double leftVal, double rightVal})>
      _buildBars(StandingRow? st1, StandingRow? st2) {
    final cricket = heroMatch?.details is CricketMatchDetails && filterIndex == 0
        ? heroMatch!.details as CricketMatchDetails
        : null;
    final football = heroMatch?.details is FootballMatchDetails && filterIndex == 0
        ? heroMatch!.details as FootballMatchDetails
        : null;

    if (cricket != null &&
        (cricket.innings1.runs > 0 ||
            cricket.innings2.runs > 0 ||
            cricket.innings1.legalBalls > 0)) {
      final inn1 = cricket.inningsForSlot(1);
      final inn2 = cricket.inningsForSlot(2);
      return [
        (
          label: 'Runs Scored',
          leftText: '${inn1.runs}',
          rightText: '${inn2.runs}',
          leftVal: inn1.runs.toDouble(),
          rightVal: inn2.runs.toDouble(),
        ),
        (
          label: 'Run Rate',
          leftText: inn1.runRate.toStringAsFixed(1),
          rightText: inn2.runRate.toStringAsFixed(1),
          leftVal: inn1.runRate,
          rightVal: inn2.runRate,
        ),
        (
          label: 'Wickets Lost',
          leftText: '${inn1.wickets}',
          rightText: '${inn2.wickets}',
          leftVal: inn1.wickets.toDouble(),
          rightVal: inn2.wickets.toDouble(),
        ),
        (
          label: 'Extras Conceded',
          leftText: '${inn2.extras.effectiveTotal}',
          rightText: '${inn1.extras.effectiveTotal}',
          leftVal: inn2.extras.effectiveTotal.toDouble(),
          rightVal: inn1.extras.effectiveTotal.toDouble(),
        ),
      ];
    }

    if (competition.isPointsTableOnly) {
      final pts1 = st1?.points ?? 0;
      final pts2 = st2?.points ?? 0;
      final best1 = st1?.wins ?? 0;
      final best2 = st2?.wins ?? 0;
      return [
        (
          label: 'Total Points',
          leftText: pts1 == pts1.roundToDouble() ? '${pts1.toInt()}' : pts1.toStringAsFixed(1),
          rightText: pts2 == pts2.roundToDouble() ? '${pts2.toInt()}' : pts2.toStringAsFixed(1),
          leftVal: pts1.abs(),
          rightVal: pts2.abs(),
        ),
        (
          label: 'Rounds Won',
          leftText: '$best1',
          rightText: '$best2',
          leftVal: best1.toDouble(),
          rightVal: best2.toDouble(),
        ),
      ];
    }

    final pts1 = st1?.points ?? 0;
    final pts2 = st2?.points ?? 0;
    final w1 = (st1?.wins ?? 0).toDouble();
    final w2 = (st2?.wins ?? 0).toDouble();
    final winPct1 = (st1?.gameStats['winPct'] ?? 0).toDouble();
    final winPct2 = (st2?.gameStats['winPct'] ?? 0).toDouble();
    final gf1 = (st1?.gameStats['gf'] ?? football?.side1Goals ?? 0).toDouble();
    final gf2 = (st2?.gameStats['gf'] ?? football?.side2Goals ?? 0).toDouble();
    final ga1 = (st1?.gameStats['ga'] ?? football?.side2Goals ?? 0).toDouble();
    final ga2 = (st2?.gameStats['ga'] ?? football?.side1Goals ?? 0).toDouble();

    return [
      if (football != null && (football.side1Goals > 0 || football.side2Goals > 0))
        (
          label: 'Match Score',
          leftText: '${football.side1Goals}',
          rightText: '${football.side2Goals}',
          leftVal: football.side1Goals.toDouble(),
          rightVal: football.side2Goals.toDouble(),
        ),
      (
        label: 'Table Points',
        leftText: pts1 == pts1.roundToDouble() ? '${pts1.toInt()}' : pts1.toStringAsFixed(1),
        rightText: pts2 == pts2.roundToDouble() ? '${pts2.toInt()}' : pts2.toStringAsFixed(1),
        leftVal: pts1,
        rightVal: pts2,
      ),
      (
        label: 'Win Rate',
        leftText: '${winPct1.round()}%',
        rightText: '${winPct2.round()}%',
        leftVal: winPct1,
        rightVal: winPct2,
      ),
      (
        label: isCricket ? 'Runs Scored' : 'Goals Scored',
        leftText: '${gf1.toInt()}',
        rightText: '${gf2.toInt()}',
        leftVal: gf1,
        rightVal: gf2,
      ),
      (
        label: isCricket ? 'Runs Conceded' : 'Conceded',
        leftText: '${ga1.toInt()}',
        rightText: '${ga2.toInt()}',
        leftVal: ga1,
        rightVal: ga2,
      ),
      (
        label: 'Matches Won',
        leftText: '${w1.toInt()}',
        rightText: '${w2.toInt()}',
        leftVal: w1,
        rightVal: w2,
      ),
    ];
  }
}

class _DualStatBarRow extends StatelessWidget {
  const _DualStatBarRow({
    required this.label,
    required this.leftText,
    required this.rightText,
    required this.leftValue,
    required this.rightValue,
  });

  final String label;
  final String leftText;
  final String rightText;
  final double leftValue;
  final double rightValue;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final total = leftValue + rightValue;
    final leftRatio = total <= 0 ? 0.5 : (leftValue / total).clamp(0.08, 0.92);
    final rightRatio = total <= 0 ? 0.5 : (rightValue / total).clamp(0.08, 0.92);
    final leftLeads = leftValue > rightValue;
    final rightLeads = rightValue > leftValue;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        Row(
          children: [
            Text(
              leftText,
              style: VarsityCobaltTypography.monoMd.copyWith(
                fontWeight: FontWeight.w700,
                color: leftLeads ? scheme.secondary : scheme.onSurface,
              ),
            ),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              rightText,
              style: VarsityCobaltTypography.monoMd.copyWith(
                fontWeight: FontWeight.w700,
                color: rightLeads ? scheme.secondary : scheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: reduceMotion ? 1.0 : 0.0, end: 1.0),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) {
            return Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      height: 6,
                      color: scheme.surfaceContainerHighest,
                      alignment: Alignment.centerRight,
                      child: FractionallySizedBox(
                        widthFactor: (leftRatio * t).clamp(0.0, 1.0),
                        child: Container(
                          color: leftLeads
                              ? scheme.secondary
                              : scheme.primary.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      height: 6,
                      color: scheme.surfaceContainerHighest,
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: (rightRatio * t).clamp(0.0, 1.0),
                        child: Container(
                          color: rightLeads
                              ? scheme.secondary
                              : scheme.primary.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PillToggle extends StatelessWidget {
  const _PillToggle({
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
    return Material(
      color: selected ? scheme.onSurface : Colors.transparent,
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color:
                      selected ? scheme.surface : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ),
    );
  }
}

/// Dedicated Summary spotlight card showing either the Next Upcoming / Live match
/// or a crisp Tournament / Match Completed Winner banner.
class _SummaryNextOrCompletedCard extends StatelessWidget {
  const _SummaryNextOrCompletedCard({
    required this.competition,
    required this.winner,
    required this.nextMatch,
    required this.completedCount,
    required this.totalPlayable,
    required this.profileById,
    required this.isTeam,
    required this.isCricket,
    required this.onOpenMatch,
  });

  final Competition competition;
  final TournamentWinner? winner;
  final MatchWithDetails<dynamic>? nextMatch;
  final int completedCount;
  final int totalPlayable;
  final Map<String, ParticipantProfile> profileById;
  final bool isTeam;
  final bool isCricket;
  final ValueChanged<String?> onOpenMatch;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (nextMatch != null) {
      final m = nextMatch!;
      final isLive = m.match.status == MatchStatus.inProgress;
      final mp1 = m.participants.where((p) => p.slot == 1).firstOrNull;
      final mp2 = m.participants.where((p) => p.slot == 2).firstOrNull;
      final p1 = mp1 == null ? null : profileById[mp1.competitionParticipantId];
      final p2 = mp2 == null ? null : profileById[mp2.competitionParticipantId];
      final n1 = p1?.primaryDisplayName(isTeamGame: isTeam) ?? 'Side 1';
      final n2 = p2?.primaryDisplayName(isTeamGame: isTeam) ?? 'Side 2';
      final stageCtx =
          m.match.matchLabel ?? '${m.match.stage.label} · MD ${m.match.roundNumber}';
      final remaining = totalPlayable - completedCount;

      return Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
          border: Border.all(
            color: (isLive ? scheme.secondary : scheme.primary)
                .withValues(alpha: 0.4),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isLive ? scheme.secondary : scheme.primary,
                width: 4,
              ),
            ),
          ),
          padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  StatusPill(
                    label: isLive ? 'Live Now' : 'Next Match',
                    tone: isLive ? StatusPillTone.success : StatusPillTone.primary,
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  Expanded(
                    child: Text(
                      stageCtx,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VarsityCobaltTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (remaining > 0)
                    Text(
                      '$remaining left',
                      style: VarsityCobaltTypography.monoSm.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        if (p1 != null) ...[
                          ParticipantAvatar(
                            shortCode: p1.player.shortCode,
                            colorKey: p1.player.badgeColorKey,
                            avatarKey: p1.player.avatarKey,
                            size: 28,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(
                            n1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'VS',
                      style: VarsityCobaltTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            n2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (p2 != null) ...[
                          const SizedBox(width: 8),
                          ParticipantAvatar(
                            shortCode: p2.player.shortCode,
                            colorKey: p2.player.badgeColorKey,
                            avatarKey: p2.player.avatarKey,
                            size: 28,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
              FilledButton.icon(
                onPressed: () => onOpenMatch(m.match.id),
                icon: Icon(
                  isLive ? Symbols.play_arrow : Symbols.sports_score,
                  size: 18,
                ),
                label: Text(isLive ? 'Resume Match' : 'Open Scorekeeper'),
              ),
            ],
          ),
        ),
      );
    }

    final isDone =
        winner != null || (totalPlayable > 0 && completedCount >= totalPlayable);
    if (isDone) {
      final champion = winner?.profile;
      final champName =
          champion?.primaryDisplayName(isTeamGame: isTeam) ?? 'Decided';
      return Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.lg),
          border: Border.all(
            color: scheme.secondary.withValues(alpha: isDark ? 0.5 : 0.45),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: scheme.secondary, width: 4)),
          ),
          padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
          child: Row(
            children: [
              if (champion != null)
                ParticipantAvatar(
                  shortCode: champion.player.shortCode,
                  colorKey: champion.player.badgeColorKey,
                  avatarKey: champion.player.avatarKey,
                  size: 42,
                )
              else
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Symbols.emoji_events,
                    color: scheme.onSecondaryContainer,
                    size: 22,
                  ),
                ),
              const SizedBox(width: VarsityCobaltSpacing.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      competition.isQuickMatch
                          ? 'MATCH COMPLETED · WINNER'
                          : 'TOURNAMENT COMPLETED · WINNER',
                      style: VarsityCobaltTypography.labelSm.copyWith(
                        color: scheme.secondary,
                        fontSize: 10,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      champName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '$completedCount/$totalPlayable matches decided',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Symbols.emoji_events,
                color: scheme.secondary,
                size: 22,
              ),
            ],
          ),
        ),
      );
    }

    return const _EmptyOverviewCard(
      icon: Symbols.schedule,
      title: 'Awaiting next fixture',
      subtitle: 'Matches will unlock automatically as earlier rounds finish.',
    );
  }
}

class _ExpandableFixtureGroup extends StatefulWidget {
  const _ExpandableFixtureGroup({
    required this.title,
    required this.matches,
    required this.profileById,
    required this.isTeam,
    this.initiallyExpanded = true,
    required this.onOpenMatch,
  });

  final String title;
  final List<MatchWithDetails<dynamic>> matches;
  final Map<String, ParticipantProfile> profileById;
  final bool isTeam;
  final bool initiallyExpanded;
  final ValueChanged<String?> onOpenMatch;

  @override
  State<_ExpandableFixtureGroup> createState() =>
      _ExpandableFixtureGroupState();
}

class _ExpandableFixtureGroupState extends State<_ExpandableFixtureGroup> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final doneCount = widget.matches
        .where((m) => m.match.status == MatchStatus.completed)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VarsityCobaltTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 10.5,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: doneCount == widget.matches.length
                        ? scheme.secondaryContainer
                        : scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(
                      VarsityCobaltRadii.full,
                    ),
                  ),
                  child: Text(
                    '$doneCount/${widget.matches.length}',
                    style: VarsityCobaltTypography.monoSm.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: doneCount == widget.matches.length
                          ? scheme.onSecondaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0.0,
                  duration: VarsityCobaltMotion.stateChange,
                  child: Icon(
                    Symbols.expand_more,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          duration: VarsityCobaltMotion.stateChange,
          crossFadeState: _expanded
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: Padding(
            padding: const EdgeInsets.only(top: VarsityCobaltSpacing.gutterSm),
            child: Column(
              children: [
                for (final bundle in widget.matches)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: VarsityCobaltSpacing.gutterSm,
                    ),
                    child: _LeftAccentMatchRowCard(
                      bundle: bundle,
                      profileById: widget.profileById,
                      isTeam: widget.isTeam,
                      onTap: () => widget.onOpenMatch(bundle.match.id),
                    ),
                  ),
              ],
            ),
          ),
          secondChild: const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Compact match row card with left emerald/cobalt status bar and expandable detail drawer.
class _LeftAccentMatchRowCard extends StatefulWidget {
  const _LeftAccentMatchRowCard({
    required this.bundle,
    required this.profileById,
    required this.isTeam,
    required this.onTap,
  });

  final MatchWithDetails<dynamic> bundle;
  final Map<String, ParticipantProfile> profileById;
  final bool isTeam;
  final VoidCallback onTap;

  @override
  State<_LeftAccentMatchRowCard> createState() =>
      _LeftAccentMatchRowCardState();
}

class _LeftAccentMatchRowCardState extends State<_LeftAccentMatchRowCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bundle = widget.bundle;
    final profileById = widget.profileById;
    final isTeam = widget.isTeam;
    final mp1 = bundle.participants.where((p) => p.slot == 1).firstOrNull;
    final mp2 = bundle.participants.where((p) => p.slot == 2).firstOrNull;
    final p1 = mp1 == null ? null : profileById[mp1.competitionParticipantId];
    final p2 = mp2 == null ? null : profileById[mp2.competitionParticipantId];
    final n1 = p1?.primaryDisplayName(isTeamGame: isTeam) ?? 'Team 1';
    final n2 = p2?.primaryDisplayName(isTeamGame: isTeam) ?? 'Team 2';
    final sub1 = p1?.secondaryDisplayLabel(isTeamGame: isTeam);
    final sub2 = p2?.secondaryDisplayLabel(isTeamGame: isTeam);

    final football = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    final cricket = bundle.details is CricketMatchDetails
        ? bundle.details as CricketMatchDetails
        : null;

    final isLive = bundle.match.status == MatchStatus.inProgress;
    final isCompleted = bundle.match.status == MatchStatus.completed;
    final leftLabel = isLive
        ? (football?.minuteMark != null ? "${football!.minuteMark}'" : 'LIVE')
        : (isCompleted ? 'FT' : 'MD ${bundle.match.roundNumber}');

    final score1Text = cricket != null
        ? '${cricket.runsForSlot(1)}/${cricket.wicketsForSlot(1)}'
        : (isLive || isCompleted ? '${football?.side1Goals ?? 0}' : '-');
    final score2Text = cricket != null
        ? '${cricket.runsForSlot(2)}/${cricket.wicketsForSlot(2)}'
        : (isLive || isCompleted ? '${football?.side2Goals ?? 0}' : '-');

    return Material(
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: widget.onTap,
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
                        color: isLive
                            ? scheme.secondary
                            : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            if (p1 != null) ...[
                              ParticipantAvatar(
                                shortCode: p1.player.shortCode,
                                colorKey: p1.player.badgeColorKey,
                                avatarKey: p1.player.avatarKey,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: ParticipantNameLabel(
                                name: n1,
                                teamLabel: sub1,
                                nameStyle: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                teamStyle: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            Text(
                              score1Text,
                              style: VarsityCobaltTypography.monoMd.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isLive
                                    ? scheme.secondary
                                    : scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            if (p2 != null) ...[
                              ParticipantAvatar(
                                shortCode: p2.player.shortCode,
                                colorKey: p2.player.badgeColorKey,
                                avatarKey: p2.player.avatarKey,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: ParticipantNameLabel(
                                name: n2,
                                teamLabel: sub2,
                                nameStyle: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                teamStyle: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            Text(
                              score2Text,
                              style: VarsityCobaltTypography.monoMd.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isLive
                                    ? scheme.secondary
                                    : scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  StatusPill(
                    label: isCompleted ? 'Edit' : 'Score',
                    tone: isLive
                        ? StatusPillTone.success
                        : StatusPillTone.primary,
                  ),
                  const SizedBox(width: 4),
                  Tooltip(
                    message: _expanded ? 'Hide details' : 'Show details',
                    child: InkWell(
                      onTap: () => setState(() => _expanded = !_expanded),
                      borderRadius: BorderRadius.circular(
                        VarsityCobaltRadii.full,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: AnimatedRotation(
                          turns: _expanded ? 0.5 : 0.0,
                          duration: VarsityCobaltMotion.stateChange,
                          child: Icon(
                            Symbols.expand_more,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: VarsityCobaltMotion.stateChange,
            curve: Curves.easeOutCubic,
            child: _expanded
                ? _ExpandedMatchDetailDrawer(
                    bundle: bundle,
                    profileById: profileById,
                    team1Name: n1,
                    team2Name: n2,
                    football: football,
                    cricket: cricket,
                    onOpenMatch: widget.onTap,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _ExpandedMatchDetailDrawer extends ConsumerWidget {
  const _ExpandedMatchDetailDrawer({
    required this.bundle,
    required this.profileById,
    required this.team1Name,
    required this.team2Name,
    required this.football,
    required this.cricket,
    required this.onOpenMatch,
  });

  final MatchWithDetails<dynamic> bundle;
  final Map<String, ParticipantProfile> profileById;
  final String team1Name;
  final String team2Name;
  final FootballMatchDetails? football;
  final CricketMatchDetails? cricket;
  final VoidCallback onOpenMatch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final goalEventsAsync = football != null
        ? ref.watch(matchGoalEventsProvider(bundle.match.id))
        : null;
    final isCompleted = bundle.match.status == MatchStatus.completed;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow.withValues(alpha: 0.55),
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.35)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  bundle.match.matchLabel ??
                      '${bundle.match.stage.label} · Round ${bundle.match.roundNumber}',
                  style: VarsityCobaltTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                bundle.match.status.value.replaceAll('_', ' ').toUpperCase(),
                style: VarsityCobaltTypography.labelSm.copyWith(
                  fontSize: 10,
                  color: isCompleted ? scheme.secondary : scheme.primary,
                ),
              ),
            ],
          ),
          if (football?.penaltiesSide1 != null &&
              football?.penaltiesSide2 != null) ...[
            const SizedBox(height: 6),
            Text(
              'Penalties: $team1Name ${football!.penaltiesSide1} - ${football!.penaltiesSide2} $team2Name',
              style: textTheme.bodySmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (cricket != null) ...[
            const SizedBox(height: 6),
            Text(
              CricketModule.describeMatchResult(
                details: cricket!,
                team1Name: team1Name,
                team2Name: team2Name,
                isCompleted: isCompleted,
              ),
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$team1Name: ${cricket!.inningsForSlot(1).shortScoreText} (RR ${cricket!.inningsForSlot(1).runRate.toStringAsFixed(2)})  ·  '
              '$team2Name: ${cricket!.inningsForSlot(2).shortScoreText} (RR ${cricket!.inningsForSlot(2).runRate.toStringAsFixed(2)})',
              style: VarsityCobaltTypography.monoSm.copyWith(
                color: scheme.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
          ],
          if (goalEventsAsync != null)
            goalEventsAsync.maybeWhen(
              data: (events) {
                final scorers =
                    events.where((e) => e.goals > 0 || e.assists > 0).toList();
                if (scorers.isEmpty) return const SizedBox.shrink();
                final playerNameById = <String, String>{
                  for (final p in profileById.values) ...{
                    p.player.id: p.player.displayName,
                    for (final sm in p.squadMembers) sm.id: sm.displayName,
                  },
                };
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: scorers.map((e) {
                      final scorerName =
                          playerNameById[e.scorerPlayerId] ?? 'Player';
                      final parts = <String>[
                        if (e.goals > 0) '${e.goals}G',
                        if (e.assists > 0) '${e.assists}A',
                      ].join(' ');
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(
                            VarsityCobaltRadii.full,
                          ),
                          border: Border.all(
                            color: scheme.outlineVariant.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          '$scorerName ($parts)',
                          style: textTheme.labelSmall?.copyWith(fontSize: 10.5),
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
              orElse: () => const SizedBox.shrink(),
            ),
          if (bundle.match.notes != null &&
              bundle.match.notes!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Note: ${bundle.match.notes!.trim()}',
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onOpenMatch,
              icon: Icon(
                isCompleted ? Symbols.edit : Symbols.sports_score,
                size: 16,
              ),
              label: Text(isCompleted ? 'Edit Match Score' : 'Score Match'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticipantsLineupsSection extends StatelessWidget {
  const _ParticipantsLineupsSection({
    required this.profiles,
    required this.standingById,
    required this.isTeam,
    required this.isCricket,
  });

  final List<ParticipantProfile> profiles;
  final Map<String, StandingRow> standingById;
  final bool isTeam;
  final bool isCricket;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: profiles
          .map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: VarsityCobaltSpacing.gutterSm),
              child: _ExpandableLineupTile(
                profile: p,
                standing: standingById[p.participant.id],
                isTeam: isTeam,
              ),
            ),
          )
          .toList(),
    );
  }
}

class _ExpandableLineupTile extends StatefulWidget {
  const _ExpandableLineupTile({
    required this.profile,
    required this.standing,
    required this.isTeam,
  });

  final ParticipantProfile profile;
  final StandingRow? standing;
  final bool isTeam;

  @override
  State<_ExpandableLineupTile> createState() => _ExpandableLineupTileState();
}

class _ExpandableLineupTileState extends State<_ExpandableLineupTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final p = widget.profile;
    final st = widget.standing;
    final ptsText = st == null
        ? '0 pts'
        : '${st.points == st.points.roundToDouble() ? st.points.toInt() : st.points.toStringAsFixed(1)} pts';

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: p.squadMembers.isNotEmpty
                ? () => setState(() => _expanded = !_expanded)
                : null,
            child: Padding(
              padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
              child: Row(
                children: [
                  ParticipantAvatar(
                    shortCode: p.player.shortCode,
                    colorKey: p.player.badgeColorKey,
                    avatarKey: p.player.avatarKey,
                    size: 36,
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ParticipantNameLabel(
                          name: p.primaryDisplayName(isTeamGame: widget.isTeam),
                          teamLabel:
                              p.secondaryDisplayLabel(isTeamGame: widget.isTeam),
                          nameStyle: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (st != null)
                          Text(
                            '#${st.rank} · ${st.wins}W ${st.losses}L · $ptsText',
                            style: VarsityCobaltTypography.monoSm.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (p.squadMembers.isNotEmpty) ...[
                    StatusPill(
                      label: '${p.squadMembers.length}',
                      tone: StatusPillTone.neutral,
                    ),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0.0,
                      duration: VarsityCobaltMotion.stateChange,
                      child: Icon(
                        Symbols.expand_more,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (p.squadMembers.isNotEmpty)
            AnimatedCrossFade(
              duration: VarsityCobaltMotion.stateChange,
              crossFadeState: _expanded
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              firstChild: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow.withValues(alpha: 0.55),
                  border: Border(
                    top: BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: p.squadMembers.asMap().entries.map((entry) {
                    final m = entry.value;
                    final label = entry.key == 0
                        ? '${m.displayName} (C)'
                        : m.displayName;
                    return Chip(
                      visualDensity: VisualDensity.compact,
                      avatar: ParticipantAvatar(
                        shortCode: m.shortCode,
                        colorKey: m.badgeColorKey,
                        avatarKey: m.avatarKey,
                        size: 20,
                      ),
                      label: Text(label),
                    );
                  }).toList(),
                ),
              ),
              secondChild: const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}

class _CardTableActionsCard extends StatelessWidget {
  const _CardTableActionsCard({
    required this.competition,
    required this.isLocked,
    this.onLogRoundScores,
    this.onToggleFinishTable,
  });

  final Competition competition;
  final bool isLocked;
  final VoidCallback? onLogRoundScores;
  final VoidCallback? onToggleFinishTable;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Card table actions', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Track points hand by hand or round by round on one shared table.',
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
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
    );
  }
}

class _SectionTitleRow extends StatelessWidget {
  const _SectionTitleRow({
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (actionLabel != null && onActionTap != null)
          InkWell(
            onTap: onActionTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!,
                  style: VarsityCobaltTypography.labelSm.copyWith(
                    color: scheme.primary,
                  ),
                ),
                Icon(Symbols.chevron_right, size: 16, color: scheme.primary),
              ],
            ),
          ),
      ],
    );
  }
}

class _EmptyOverviewCard extends StatelessWidget {
  const _EmptyOverviewCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: scheme.primary),
          const SizedBox(width: VarsityCobaltSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
      padding: const EdgeInsets.symmetric(
        horizontal: VarsityCobaltSpacing.gutterMd,
        vertical: VarsityCobaltSpacing.gutterMd,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: VarsityCobaltTypography.labelSm.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VarsityCobaltTypography.headlineMd.copyWith(
              color: isHighlighted ? scheme.primary : scheme.onSurface,
              fontWeight: FontWeight.w700,
              fontSize: 16,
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
    this.isCricket = false,
    this.isTableOnly = false,
  });

  final List<StandingRow> rows;
  final Map<String, ParticipantProfile> profileById;
  final bool isCricket;
  final bool isTableOnly;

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
                _HeaderCell(isTableOnly ? 'RNDS' : 'MP', scheme.onSurfaceVariant),
                _HeaderCell(
                  isTableOnly ? 'W' : (isCricket ? 'NRR' : 'GD'),
                  scheme.onSurfaceVariant,
                  width: isCricket ? 48 : 36,
                ),
                _HeaderCell('PTS', scheme.onSurface),
              ],
            ),
          ),
          ...rows.map((row) {
            final profile = profileById[row.competitionParticipantId];
            final gd = (row.gameStats['gd'] ?? 0).toInt();
            final nrr = (row.gameStats['nrr'] ?? 0).toDouble();
            final midText = isTableOnly
                ? '${row.wins}'
                : (isCricket
                      ? formatNetRunRate(nrr)
                      : (gd > 0 ? '+$gd' : '$gd'));
            final midColor = isTableOnly
                ? scheme.onSurfaceVariant
                : (isCricket
                      ? (nrr > 0.0005
                            ? scheme.secondary
                            : (nrr < -0.0005
                                  ? scheme.error
                                  : scheme.onSurfaceVariant))
                      : (gd > 0
                            ? scheme.secondary
                            : (gd < 0 ? scheme.error : scheme.onSurfaceVariant)));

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
                  _StatCell(
                    midText,
                    midColor,
                    width: isCricket ? 48 : 36,
                  ),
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
  const _HeaderCell(this.text, this.color, {this.width = 36});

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

class _StatCell extends StatelessWidget {
  const _StatCell(this.text, this.color, {this.bold = false, this.width = 36});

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

class _WinnerTrophyCard extends StatelessWidget {
  const _WinnerTrophyCard({
    required this.winner,
    required this.competition,
    required this.heroMatch,
    required this.profileById,
    required this.isTeam,
    required this.isLocked,
    this.onEditName,
    this.onOpenImagePrompt,
  });

  final TournamentWinner winner;
  final Competition competition;
  final MatchWithDetails<dynamic>? heroMatch;
  final Map<String, ParticipantProfile> profileById;
  final bool isTeam;
  final bool isLocked;
  final VoidCallback? onEditName;
  final VoidCallback? onOpenImagePrompt;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final design = AppAppearanceExtension.of(context).winnerDesign;
    final isMinimal = design == AppWinnerDesign.minimalTicket;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                design == AppWinnerDesign.championPodium
                    ? Symbols.workspace_premium
                    : Symbols.emoji_events,
                size: 26,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    design == AppWinnerDesign.championPodium
                        ? 'CHAMPION PODIUM'
                        : 'TOURNAMENT WINNER',
                    style: VarsityCobaltTypography.labelSm.copyWith(
                      color: isMinimal ? scheme.primary : scheme.secondary,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    winner.profile.primaryLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VarsityCobaltTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (winner.profile.secondaryLabel != null)
                    Text(
                      winner.profile.secondaryLabel!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VarsityCobaltTypography.labelSm.copyWith(
                        color: scheme.secondary,
                      ),
                    ),
                  Text(
                    winner.summaryLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            ParticipantAvatar(
              shortCode: winner.profile.player.shortCode,
              colorKey: winner.profile.player.badgeColorKey,
              avatarKey: winner.profile.player.avatarKey,
              size: 44,
            ),
          ],
        ),
        if (onOpenImagePrompt != null) ...[
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          FilledButton.icon(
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
          dividerColor: scheme.outlineVariant.withValues(alpha: 0.5),
          onEditName: onEditName,
        ),
      ],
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
