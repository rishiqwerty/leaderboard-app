import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../app/providers.dart';
import '../../../domain/games/game_module.dart';
import '../../../domain/models/competition.dart';
import '../../../domain/models/football_events.dart';
import '../../../domain/models/match_record.dart';
import '../../../domain/models/validation_result.dart';
import '../../../games/cricket/cricket_models.dart';
import '../../../games/cricket/cricket_module.dart';
import '../../../games/football/football_models.dart';
import '../../../ui/theme/varsity_cobalt_tokens.dart';
import '../../../ui/widgets/animated_entrance.dart';
import '../../../ui/widgets/glass_app_bar.dart';
import '../../../ui/widgets/participant_avatar.dart';
import '../../../ui/widgets/score_lock_countdown.dart';
import '../../../ui/widgets/sport_action_burst.dart';
import '../../../ui/widgets/status_pill.dart';
import '../widgets/cricket_scorekeeper_view.dart';

class ScorekeeperTab extends ConsumerStatefulWidget {
  const ScorekeeperTab({
    super.key,
    required this.competition,
    required this.profiles,
    required this.matches,
    required this.selectedMatchId,
    required this.onSelectMatch,
  });

  final Competition competition;
  final List<ParticipantProfile> profiles;
  final List<MatchWithDetails<dynamic>> matches;
  final String? selectedMatchId;
  final ValueChanged<String> onSelectMatch;

  @override
  ConsumerState<ScorekeeperTab> createState() => _ScorekeeperTabState();
}

class _ScorekeeperTabState extends ConsumerState<ScorekeeperTab> {
  String? _loadedMatchId;
  String? _syncedEventsMatchId;
  int _homeGoals = 0;
  int _awayGoals = 0;
  int _homePens = 0;
  int _awayPens = 0;
  bool _usePenalties = false;
  bool _isLive = false;
  bool _isEditingCompleted = false;
  final Map<String, ({int goals, int assists, String cpId})> _goalDrafts = {};
  final _notesCtrl = TextEditingController();
  bool _isSaving = false;
  String? _toastMessage;
  String? _errorMessage;
  int _burstCounter = 0;
  SportActionEvent? _sportBurstEvent;

  void _triggerSportAction(
    SportActionKind kind,
    String label, [
    String? subtitle,
  ]) {
    setState(() {
      _burstCounter++;
      _sportBurstEvent = SportActionEvent(
        id: _burstCounter,
        kind: kind,
        label: label,
        subtitle: subtitle,
      );
    });
  }

  void _triggerPointIncrement(String? actorName) {
    final gameId = widget.competition.gameId;
    final (kind, label) = switch (gameId) {
      'football_team' || 'football_fc27' => (
        SportActionKind.footballGoal,
        'GOAL!',
      ),
      'tekken' || 'wwe' => (SportActionKind.combatStrike, 'STRIKE!'),
      _ => (SportActionKind.customPoint, 'POINT!'),
    };
    _triggerSportAction(kind, label, actorName);
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  MatchWithDetails<dynamic>? _resolveActiveMatch() {
    final ready = widget.matches
        .where((m) =>
            m.participants.length == 2 &&
            m.match.status != MatchStatus.cancelled)
        .toList();
    if (ready.isEmpty) return null;

    if (widget.selectedMatchId != null) {
      final exact =
          ready.where((m) => m.match.id == widget.selectedMatchId).firstOrNull;
      if (exact != null) return exact;
    }

    return ready.where((m) => m.match.status == MatchStatus.inProgress).firstOrNull ??
        ready.where((m) => m.match.status == MatchStatus.scheduled).firstOrNull ??
        ready.first;
  }

  void _syncFromBundle(MatchWithDetails<dynamic>? bundle) {
    if (bundle == null) return;
    if (_loadedMatchId == bundle.match.id) return;
    _loadedMatchId = bundle.match.id;

    final details = bundle.details is FootballMatchDetails
        ? bundle.details as FootballMatchDetails
        : null;
    _homeGoals = details?.side1Goals ?? 0;
    _awayGoals = details?.side2Goals ?? 0;
    _homePens = details?.penaltiesSide1 ?? 0;
    _awayPens = details?.penaltiesSide2 ?? 0;
    _usePenalties = details?.penaltiesSide1 != null &&
        details?.penaltiesSide2 != null;
    _isLive = bundle.match.status == MatchStatus.inProgress;
    _isEditingCompleted = false;
    _notesCtrl.text = bundle.match.notes ?? '';
    _syncedEventsMatchId = null;
    _goalDrafts.clear();
    _errorMessage = null;
  }

  void _syncGoalEvents(String matchId, List<MatchGoalEvent> events) {
    if (_syncedEventsMatchId == matchId) return;
    _syncedEventsMatchId = matchId;
    _goalDrafts.clear();
    for (final ev in events) {
      _goalDrafts[ev.scorerPlayerId] = (
        goals: ev.goals,
        assists: ev.assists,
        cpId: ev.competitionParticipantId,
      );
    }
  }

  MatchWithDetails<dynamic>? _findNextMatch(MatchWithDetails<dynamic> current) {
    final candidates = widget.matches
        .where((m) =>
            m.match.id != current.match.id &&
            m.participants.length == 2 &&
            (m.match.status == MatchStatus.inProgress ||
                m.match.status == MatchStatus.scheduled))
        .toList();
    if (candidates.isEmpty) return null;

    final currentIdx =
        widget.matches.indexWhere((m) => m.match.id == current.match.id);
    if (currentIdx >= 0) {
      for (var i = currentIdx + 1; i < widget.matches.length; i++) {
        final m = widget.matches[i];
        if (m.participants.length == 2 &&
            (m.match.status == MatchStatus.inProgress ||
                m.match.status == MatchStatus.scheduled)) {
          return m;
        }
      }
    }
    return candidates.first;
  }

  void _jumpToMatch(MatchWithDetails<dynamic> next) {
    setState(() {
      _loadedMatchId = null;
      _isEditingCompleted = false;
      _toastMessage = null;
      _errorMessage = null;
    });
    widget.onSelectMatch(next.match.id);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final profileById = {
      for (final p in widget.profiles) p.participant.id: p,
    };

    final active = _resolveActiveMatch();
    _syncFromBundle(active);
    final module = ref
        .read(gameRegistryProvider)
        .requireById(widget.competition.gameId);
    final isTeamGame = module.isTeamGame;
    final isCricket = module.definition.id == CricketModule.gameSlug;
    final tiebreakerLabel = module.defaultTiebreakerLabel;
    if (isTeamGame && !isCricket && active != null) {
      final eventsAsync = ref.watch(matchGoalEventsProvider(active.match.id));
      final events = eventsAsync.asData?.value;
      if (events != null) {
        _syncGoalEvents(active.match.id, events);
      }
    }
    final isScoreLocked =
        widget.competition.isScoreLockedAt(DateTime.now().toUtc());

    return Stack(
      children: [
        ListView(
      padding: EdgeInsets.fromLTRB(
        VarsityCobaltSpacing.pageMargin,
        GlassAppBar.nestedTabTopPadding(context),
        VarsityCobaltSpacing.pageMargin,
        VarsityCobaltSpacing.gutterXl + 88,
      ),
      children: [
        if (isScoreLocked) ...[
          Container(
            margin: const EdgeInsets.only(bottom: VarsityCobaltSpacing.gutterMd),
            padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
              border: Border.all(color: scheme.tertiary),
            ),
            child: Row(
              children: [
                Icon(Symbols.lock, size: 18, color: scheme.tertiary),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                Expanded(
                  child: Text(
                    'Scores locked (${widget.competition.scoreLockHours}h after completion). You can still edit the tournament name.',
                    style: textTheme.bodySmall?.copyWith(color: scheme.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ] else if (widget.competition.status == CompetitionStatus.completed &&
            widget.competition.scoreLockHours != null) ...[
          Container(
            margin: const EdgeInsets.only(bottom: VarsityCobaltSpacing.gutterMd),
            padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(Symbols.timer, size: 18, color: scheme.primary),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                Expanded(
                  child: ScoreLockCountdownText(
                    competition: widget.competition,
                    countdownPrefix: 'Scores editable · locks in',
                    style: textTheme.bodySmall?.copyWith(color: scheme.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (active != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Scorekeeper', style: textTheme.titleMedium),
              Row(
                children: [
                  StatusPill(
                    label: _statusBadgeLabel(active.match.status),
                    tone: active.match.status == MatchStatus.inProgress ||
                            active.match.status == MatchStatus.completed
                        ? StatusPillTone.success
                        : (active.match.status == MatchStatus.voided
                            ? StatusPillTone.error
                            : StatusPillTone.neutral),
                    uppercase: true,
                  ),
                  if (!isScoreLocked)
                    PopupMenuButton<String>(
                      onSelected: (action) => _handleMatchAction(active, action),
                      itemBuilder: (_) => [
                        if (active.match.status != MatchStatus.voided)
                          const PopupMenuItem(
                            value: 'void',
                            child: Text('Void match'),
                          ),
                        if (active.match.status != MatchStatus.cancelled)
                          const PopupMenuItem(
                            value: 'cancel',
                            child: Text('Cancel match'),
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          if (isCricket)
            CricketScorekeeperCard(
              competition: widget.competition,
              bundle: active,
              profileById: profileById,
              isScoreLocked: isScoreLocked,
              nextMatch: _findNextMatch(active),
              onJumpToMatch: _jumpToMatch,
              onSaved: (id) => widget.onSelectMatch(id),
              onSportEvent: _triggerSportAction,
            )
          else
            _buildScorekeeperCard(
              context,
              active,
              profileById,
              scheme,
              textTheme,
              isScoreLocked: isScoreLocked,
              isTeamGame: isTeamGame,
              tiebreakerLabel: tiebreakerLabel,
            ),
          if (!widget.competition.isQuickMatch) ...[
            const SizedBox(height: VarsityCobaltSpacing.section),
          ],
        ],

        if (!widget.competition.isQuickMatch) ...[
          // Fixtures List (exclude automatic Round-1 Bye placeholders)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Fixtures', style: textTheme.titleMedium),
            Text(
              'Tap to score',
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterSm),
        Builder(
          builder: (context) {
            final byeCount = widget.matches
                .where((m) =>
                    m.match.status == MatchStatus.cancelled &&
                    m.match.notes == 'Bye')
                .length;
            final visibleMatches = widget.matches
                .where((m) =>
                    !(m.match.status == MatchStatus.cancelled &&
                        m.match.notes == 'Bye'))
                .toList();

            if (visibleMatches.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: const Text('No fixtures scheduled yet.'),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (byeCount > 0) ...[
                  Container(
                    margin: const EdgeInsets.only(
                      bottom: VarsityCobaltSpacing.gutterSm,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: VarsityCobaltSpacing.gutterMd,
                      vertical: VarsityCobaltSpacing.gutterSm,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(
                        VarsityCobaltRadii.standard,
                      ),
                    ),
                    child: Text(
                      '$byeCount top seed${byeCount == 1 ? '' : 's'} received a Round-1 bye (auto-advanced — no match to score).',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
                ...visibleMatches.map((bundle) {
                  final isSelected = active?.match.id == bundle.match.id;
                  final footballDetails = bundle.details is FootballMatchDetails
                      ? bundle.details as FootballMatchDetails
                      : null;
                  final cricketDetails = bundle.details is CricketMatchDetails
                      ? bundle.details as CricketMatchDetails
                      : null;
                  final mp1 =
                      bundle.participants.where((p) => p.slot == 1).firstOrNull;
                  final mp2 =
                      bundle.participants.where((p) => p.slot == 2).firstOrNull;
                  final p1 = mp1 == null
                      ? null
                      : profileById[mp1.competitionParticipantId];
                  final p2 = mp2 == null
                      ? null
                      : profileById[mp2.competitionParticipantId];
                  final name1 = p1?.primaryLabel ?? (mp1 == null ? 'TBD' : 'Player 1');
                  final name2 = p2?.primaryLabel ?? (mp2 == null ? 'TBD' : 'Player 2');
                  final team1 = p1?.secondaryLabel;
                  final team2 = p2?.secondaryLabel;
                  final ready = bundle.participants.length == 2 &&
                      bundle.match.status != MatchStatus.cancelled;

                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: VarsityCobaltSpacing.gutterSm,
                    ),
                    child: InkWell(
                      onTap: ready
                          ? () {
                              setState(() {
                                _loadedMatchId = null;
                                _toastMessage = null;
                              });
                              widget.onSelectMatch(bundle.match.id);
                            }
                          : null,
                      borderRadius:
                          BorderRadius.circular(VarsityCobaltRadii.md),
                      child: Container(
                        padding:
                            const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLowest,
                          borderRadius:
                              BorderRadius.circular(VarsityCobaltRadii.md),
                          border: Border.all(
                            color: isSelected
                                ? scheme.primary
                                : scheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$name1 vs $name2',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (team1 != null || team2 != null)
                                    Text(
                                      '${team1 ?? name1} vs ${team2 ?? name2}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                        fontSize: 11,
                                      ),
                                    ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${bundle.match.matchLabel ?? bundle.match.stage.label} · ${_statusBadgeLabel(bundle.match.status)}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: bundle.match.status ==
                                              MatchStatus.inProgress
                                          ? scheme.secondary
                                          : (bundle.match.status ==
                                                  MatchStatus.voided
                                              ? scheme.error
                                              : scheme.onSurfaceVariant),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                            Text(
                              bundle.participants.length == 2
                                  ? (cricketDetails != null
                                        ? CricketModule().formatScoreSummary(
                                            cricketDetails,
                                          )
                                        : '${footballDetails?.side1Goals ?? 0} - ${footballDetails?.side2Goals ?? 0}')
                                  : '-',
                              style: VarsityCobaltTypography.monoMd.copyWith(
                                color: bundle.match.status ==
                                            MatchStatus.completed ||
                                        bundle.match.status ==
                                            MatchStatus.inProgress
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
        ],
      ],
        ),
        Positioned.fill(
          child: SportActionBurstOverlay(event: _sportBurstEvent),
        ),
      ],
    );
  }

  Widget _buildScorekeeperCard(
    BuildContext context,
    MatchWithDetails<dynamic> bundle,
    Map<String, ParticipantProfile> profileById,
    ColorScheme scheme,
    TextTheme textTheme, {
    required bool isScoreLocked,
    required bool isTeamGame,
    required String tiebreakerLabel,
  }) {
    final mp1 = bundle.participants.firstWhere((p) => p.slot == 1);
    final mp2 = bundle.participants.firstWhere((p) => p.slot == 2);
    final p1 = profileById[mp1.competitionParticipantId];
    final p2 = profileById[mp2.competitionParticipantId];

    final isSavedCompleted = bundle.match.status == MatchStatus.completed;
    final showEditControls =
        !isScoreLocked && (!isSavedCompleted || _isEditingCompleted);
    final nextMatch = _findNextMatch(bundle);
    final showPenaltySection =
        showEditControls && bundle.match.stage.isKnockout && _homeGoals == _awayGoals;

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
          Row(
            children: [
              Expanded(
                child: Text(
                  (bundle.match.matchLabel ?? bundle.match.stage.label)
                      .toUpperCase(),
                  style: VarsityCobaltTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (showEditControls)
                Row(
                  children: [
                    _StatusToggleBtn(
                      label: 'Live',
                      selected: _isLive,
                      onTap: () => setState(() => _isLive = true),
                    ),
                    const SizedBox(width: 4),
                    _StatusToggleBtn(
                      label: 'FT',
                      selected: !_isLive,
                      onTap: () => setState(() => _isLive = false),
                    ),
                  ],
                )
              else
                StatusPill(
                  label: isScoreLocked ? 'LOCKED' : 'SAVED',
                  tone: isScoreLocked
                      ? StatusPillTone.neutral
                      : StatusPillTone.success,
                  uppercase: true,
                ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterLg),

          // Two-team Stepper Grid
          Row(
            children: [
              Expanded(
                child: _StepperBox(
                  profile: p1,
                  fallbackName: 'Player 1',
                  score: _homeGoals,
                  highlighted: true,
                  editable: showEditControls,
                  onMinus: () {
                    if (showEditControls && _homeGoals > 0) {
                      setState(() => _homeGoals--);
                    }
                  },
                  onPlus: () {
                    if (showEditControls) {
                      setState(() => _homeGoals++);
                      _triggerPointIncrement(p1?.primaryLabel);
                    }
                  },
                ),
              ),
              const SizedBox(width: VarsityCobaltSpacing.gutterMd),
              Expanded(
                child: _StepperBox(
                  profile: p2,
                  fallbackName: 'Player 2',
                  score: _awayGoals,
                  highlighted: false,
                  editable: showEditControls,
                  onMinus: () {
                    if (showEditControls && _awayGoals > 0) {
                      setState(() => _awayGoals--);
                    }
                  },
                  onPlus: () {
                    if (showEditControls) {
                      setState(() => _awayGoals++);
                      _triggerPointIncrement(p2?.primaryLabel);
                    }
                  },
                ),
              ),
            ],
          ),

          if (!showEditControls &&
              bundle.match.stage.isKnockout &&
              _usePenalties) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            Center(
              child: StatusPill(
                label: '$tiebreakerLabel: $_homePens - $_awayPens',
                tone: StatusPillTone.primary,
              ),
            ),
          ],

          if (showPenaltySection) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            Container(
              padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Knockout tie — $tiebreakerLabel',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VarsityCobaltTypography.labelSm.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                      Switch.adaptive(
                        value: _usePenalties,
                        onChanged: (v) => setState(() => _usePenalties = v),
                      ),
                    ],
                  ),
                  if (_usePenalties) ...[
                    const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _CompactCounter(
                          label: p1?.player.shortCode ?? 'P1',
                          value: _homePens,
                          onMinus: () {
                            if (_homePens > 0) setState(() => _homePens--);
                          },
                          onPlus: () => setState(() => _homePens++),
                        ),
                        _CompactCounter(
                          label: p2?.player.shortCode ?? 'P2',
                          value: _awayPens,
                          onMinus: () {
                            if (_awayPens > 0) setState(() => _awayPens--);
                          },
                          onPlus: () => setState(() => _awayPens++),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],

          if (isTeamGame &&
              (p1?.squadMembers.isNotEmpty == true ||
                  p2?.squadMembers.isNotEmpty == true) &&
              (showEditControls ||
                  _goalDrafts.values.any((v) => v.goals > 0 || v.assists > 0))) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            _buildPlayerGoalsSection(
              context,
              scheme,
              textTheme,
              p1: p1,
              p2: p2,
              editable: showEditControls,
            ),
          ],

          if (showEditControls || _notesCtrl.text.trim().isNotEmpty) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            TextField(
              controller: _notesCtrl,
              enabled: showEditControls,
              decoration: const InputDecoration(
                labelText: 'Match notes (optional)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],

          if (_errorMessage != null) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            Container(
              padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterSm),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
              ),
              child: Text(
                _errorMessage!,
                style: textTheme.bodySmall?.copyWith(color: scheme.onErrorContainer),
              ),
            ),
          ],

          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          if (isScoreLocked)
            Row(
              children: [
                const Expanded(
                  child: FilledButton(
                    onPressed: null,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Scores Locked'),
                    ),
                  ),
                ),
                if (nextMatch != null) ...[
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _jumpToMatch(nextMatch),
                      icon: const Icon(Symbols.arrow_forward, size: 16),
                      label: const Text('Next Match'),
                    ),
                  ),
                ],
              ],
            )
          else if (showEditControls)
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _isSaving ? null : () => _saveResult(bundle),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _isSaving
                            ? 'Saving...'
                            : (_isLive ? 'Save Live Score' : 'Save Result'),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                OutlinedButton(
                  onPressed: _isSaving ? null : () => _confirmReset(bundle),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Reset'),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() {
                      _isEditingCompleted = true;
                      _toastMessage = null;
                    }),
                    icon: const Icon(Symbols.edit, size: 16),
                    label: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Text('Edit'),
                    ),
                  ),
                ),
                if (nextMatch != null) ...[
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _jumpToMatch(nextMatch),
                      icon: const Icon(Symbols.arrow_forward, size: 16),
                      label: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text('Next Match'),
                      ),
                    ),
                  ),
                ],
              ],
            ),

          if (_toastMessage != null) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: VarsityCobaltSpacing.gutterMd,
                vertical: VarsityCobaltSpacing.gutterSm,
              ),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
              ),
              child: Row(
                children: [
                  Icon(
                    Symbols.check_circle,
                    size: 16,
                    color: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterXs),
                  Expanded(
                    child: Text(
                      _toastMessage!,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _saveResult(MatchWithDetails<dynamic> bundle) async {
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _toastMessage = null;
    });

    try {
      final now = DateTime.now().toUtc();
      final nextStatus = _isLive ? MatchStatus.inProgress : MatchStatus.completed;
      final module =
          ref.read(gameRegistryProvider).requireById(widget.competition.gameId);

      final updatedMatch = MatchRecord(
        id: bundle.match.id,
        competitionId: bundle.match.competitionId,
        stage: bundle.match.stage,
        roundNumber: bundle.match.roundNumber,
        matchLabel: bundle.match.matchLabel,
        venueLabel: bundle.match.venueLabel,
        bracketSlot: bundle.match.bracketSlot,
        feederMatch1Id: bundle.match.feederMatch1Id,
        feederMatch2Id: bundle.match.feederMatch2Id,
        status: nextStatus,
        scheduledAt: bundle.match.scheduledAt,
        playedAt: nextStatus == MatchStatus.completed
            ? (bundle.match.playedAt ?? now)
            : null,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        version: bundle.match.version,
        createdAt: bundle.match.createdAt,
        updatedAt: now,
      );

      final details = FootballMatchDetails(
        matchId: bundle.match.id,
        side1Goals: _homeGoals,
        side2Goals: _awayGoals,
        periodLabel: _isLive ? 'Live' : 'FT',
        penaltiesSide1:
            bundle.match.stage.isKnockout && _usePenalties ? _homePens : null,
        penaltiesSide2:
            bundle.match.stage.isKnockout && _usePenalties ? _awayPens : null,
        updatedAt: now,
      );

      final goalEvents = module.isTeamGame
          ? [
              for (final entry in _goalDrafts.entries)
                if (entry.value.goals > 0 || entry.value.assists > 0)
                  MatchGoalEvent(
                    id: ref.read(uuidProvider).v4(),
                    matchId: bundle.match.id,
                    competitionId: bundle.match.competitionId,
                    competitionParticipantId: entry.value.cpId,
                    scorerPlayerId: entry.key,
                    goals: entry.value.goals,
                    assists: entry.value.assists,
                    updatedAt: now,
                  ),
            ]
          : null;

      await ref.read(matchRepositoryProvider).saveMatchWithDetails(
            match: updatedMatch,
            participants: bundle.participants,
            details: details,
            gameModule: module,
            goalEvents: goalEvents,
            expectedVersion: bundle.match.version,
          );

      widget.onSelectMatch(bundle.match.id);
      setState(() {
        _isEditingCompleted = false;
        _toastMessage = _isLive
            ? 'Live score saved.'
            : 'Score saved and points table updated.';
      });
    } on DomainValidationException catch (e) {
      setState(() => _errorMessage = e.message);
    } on ConcurrencyException catch (e) {
      setState(() => _errorMessage = e.message);
    } catch (e) {
      setState(() => _errorMessage = 'Could not save score: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _confirmReset(MatchWithDetails<dynamic> bundle) async {
    if (bundle.match.status == MatchStatus.completed) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          title: const Text('Reset scorekeeper?'),
          content: const Text(
            'This clears the displayed goals to 0 - 0. Tap Save Result afterward to apply.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: const Text('Reset'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    setState(() {
      _homeGoals = 0;
      _awayGoals = 0;
      _homePens = 0;
      _awayPens = 0;
      _usePenalties = false;
      _goalDrafts.clear();
      _errorMessage = null;
      _toastMessage = null;
    });
  }

  Widget _buildPlayerGoalsSection(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme, {
    required ParticipantProfile? p1,
    required ParticipantProfile? p2,
    required bool editable,
  }) {
    Widget sideSection(ParticipantProfile? profile, int slot) {
      if (profile == null || profile.squadMembers.isEmpty) {
        return const SizedBox.shrink();
      }
      final teamGoals = slot == 1 ? _homeGoals : _awayGoals;
      final loggedGoals = profile.squadMembers.fold<int>(
        0,
        (sum, m) => sum + (_goalDrafts[m.id]?.goals ?? 0),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  profile.primaryLabel,
                  style: textTheme.labelLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                'Logged: $loggedGoals / $teamGoals goals',
                style: VarsityCobaltTypography.labelSm.copyWith(
                  color: loggedGoals > teamGoals
                      ? scheme.error
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          ...profile.squadMembers.map((player) {
            final current = _goalDrafts[player.id] ??
                (goals: 0, assists: 0, cpId: profile.participant.id);
            if (!editable && current.goals == 0 && current.assists == 0) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      player.displayName,
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _StatMiniStepper(
                    label: 'G',
                    value: current.goals,
                    editable: editable,
                    onMinus: () {
                      if (current.goals <= 0) return;
                      setState(() {
                        _goalDrafts[player.id] = (
                          goals: current.goals - 1,
                          assists: current.assists,
                          cpId: profile.participant.id,
                        );
                        if (slot == 1 && _homeGoals > 0) {
                          _homeGoals--;
                        } else if (slot == 2 && _awayGoals > 0) {
                          _awayGoals--;
                        }
                      });
                    },
                    onPlus: () {
                      setState(() {
                        final nextGoals = current.goals + 1;
                        _goalDrafts[player.id] = (
                          goals: nextGoals,
                          assists: current.assists,
                          cpId: profile.participant.id,
                        );
                        final newTotal = loggedGoals + 1;
                        if (slot == 1 && newTotal > _homeGoals) {
                          _homeGoals = newTotal;
                        } else if (slot == 2 && newTotal > _awayGoals) {
                          _awayGoals = newTotal;
                        }
                      });
                      _triggerPointIncrement(player.displayName);
                    },
                  ),
                  const SizedBox(width: 6),
                  _StatMiniStepper(
                    label: 'A',
                    value: current.assists,
                    editable: editable,
                    onMinus: () {
                      if (current.assists <= 0) return;
                      setState(() {
                        _goalDrafts[player.id] = (
                          goals: current.goals,
                          assists: current.assists - 1,
                          cpId: profile.participant.id,
                        );
                      });
                    },
                    onPlus: () {
                      setState(() {
                        final loggedAssists = profile.squadMembers.fold<int>(
                          0,
                          (sum, m) => sum + (_goalDrafts[m.id]?.assists ?? 0),
                        );
                        if (loggedAssists + 1 > teamGoals) {
                          if (slot == 1) {
                            _homeGoals = loggedAssists + 1;
                          } else {
                            _awayGoals = loggedAssists + 1;
                          }
                        }
                        _goalDrafts[player.id] = (
                          goals: current.goals,
                          assists: current.assists + 1,
                          cpId: profile.participant.id,
                        );
                      });
                    },
                  ),
                ],
              ),
            );
          }),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'PLAYER GOALS & ASSISTS (OPTIONAL)',
            style: VarsityCobaltTypography.labelSm.copyWith(
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          sideSection(p1, 1),
          if (p1?.squadMembers.isNotEmpty == true &&
              p2?.squadMembers.isNotEmpty == true)
            const Divider(height: VarsityCobaltSpacing.gutterMd),
          sideSection(p2, 2),
        ],
      ),
    );
  }

  Future<void> _handleMatchAction(
    MatchWithDetails<dynamic> bundle,
    String action,
  ) async {
    final nextStatus =
        action == 'void' ? MatchStatus.voided : MatchStatus.cancelled;
    final label = action == 'void' ? 'Void' : 'Cancel';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('$label match?'),
        content: Text(
          'Marking this match as ${nextStatus.value} will exclude it from standings and recalculate the table.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Back'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text('$label Match'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final module =
          ref.read(gameRegistryProvider).requireById(widget.competition.gameId);
      await ref.read(matchRepositoryProvider).transitionMatchStatus(
            matchId: bundle.match.id,
            nextStatus: nextStatus,
            gameModule: module,
          );
      setState(() {
        _loadedMatchId = null;
        _toastMessage = 'Match marked as ${nextStatus.value}.';
      });
    } on DomainValidationException catch (e) {
      setState(() => _errorMessage = e.message);
    }
  }

  String _statusBadgeLabel(MatchStatus status) {
    return switch (status) {
      MatchStatus.scheduled => 'Scheduled',
      MatchStatus.inProgress => 'LIVE',
      MatchStatus.completed => 'FT',
      MatchStatus.cancelled => 'Cancelled',
      MatchStatus.voided => 'Voided',
    };
  }
}

class _StatusToggleBtn extends StatelessWidget {
  const _StatusToggleBtn({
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
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: VarsityCobaltSpacing.gutterSm,
          vertical: VarsityCobaltSpacing.gutterXs,
        ),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.sm),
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

class _StepperBox extends StatelessWidget {
  const _StepperBox({
    required this.profile,
    required this.fallbackName,
    required this.score,
    required this.highlighted,
    required this.editable,
    required this.onMinus,
    required this.onPlus,
  });

  final ParticipantProfile? profile;
  final String fallbackName;
  final int score;
  final bool highlighted;
  final bool editable;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: highlighted
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.7)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      ),
      child: Column(
        children: [
          if (profile != null)
            ParticipantAvatar(
              shortCode: profile!.player.shortCode,
              colorKey: profile!.player.badgeColorKey,
              avatarKey: profile!.player.avatarKey,
              size: 36,
            ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          ParticipantNameLabel(
            name: profile?.primaryLabel ?? fallbackName,
            teamLabel: profile?.secondaryLabel,
            textAlign: TextAlign.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            nameStyle: VarsityCobaltTypography.titleMd.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          AnimatedScoreDigit(
            score: score,
            style: VarsityCobaltTypography.scoreLgMobile.copyWith(
              color: highlighted ? scheme.primary : scheme.onSurface,
            ),
          ),
          if (editable) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _StepperButton(
                  icon: Symbols.remove,
                  tooltip: 'Decrease goals',
                  filled: false,
                  onTap: onMinus,
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                _StepperButton(
                  icon: Symbols.add,
                  tooltip: 'Increase goals',
                  filled: true,
                  onTap: onPlus,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filled ? scheme.primary : scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
          side: filled
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: filled ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactCounter extends StatelessWidget {
  const _CompactCounter({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final int value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: VarsityCobaltTypography.labelSm.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        IconButton(
          onPressed: onMinus,
          icon: const Icon(Symbols.remove, size: 16),
          visualDensity: VisualDensity.compact,
        ),
        Text(
          '$value',
          style: VarsityCobaltTypography.monoMd.copyWith(
            color: scheme.onSurface,
          ),
        ),
        IconButton(
          onPressed: onPlus,
          icon: const Icon(Symbols.add, size: 16),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

class _StatMiniStepper extends StatelessWidget {
  const _StatMiniStepper({
    required this.label,
    required this.value,
    required this.editable,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final int value;
  final bool editable;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.sm),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label ',
            style: VarsityCobaltTypography.labelSm.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (editable)
            InkWell(
              onTap: onMinus,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 3),
                child: Icon(Symbols.remove, size: 14),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Text(
              '$value',
              style: VarsityCobaltTypography.monoSm.copyWith(
                color: value > 0 ? scheme.primary : scheme.onSurface,
              ),
            ),
          ),
          if (editable)
            InkWell(
              onTap: onPlus,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 3),
                child: Icon(Symbols.add, size: 14),
              ),
            ),
        ],
      ),
    );
  }
}
