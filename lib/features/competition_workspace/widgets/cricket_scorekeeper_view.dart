import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../app/providers.dart';
import '../../../domain/games/game_module.dart';
import '../../../domain/models/competition.dart';
import '../../../domain/models/match_record.dart';
import '../../../domain/models/validation_result.dart';
import '../../../games/cricket/cricket_models.dart';
import '../../../games/cricket/cricket_module.dart';
import '../../../ui/theme/varsity_cobalt_tokens.dart';
import '../../../ui/widgets/participant_avatar.dart';
import '../../../ui/widgets/sport_action_burst.dart';
import 'cricket_coin_toss_dialog.dart';

/// Flexible Cricket scorekeeper supporting Simple/Advanced, All-Overs/Per-Over/Ball-by-Ball,
/// optional Toss, optional Extras (total or breakdown), and optional individual batters & bowlers.
class CricketScorekeeperCard extends ConsumerStatefulWidget {
  const CricketScorekeeperCard({
    super.key,
    required this.competition,
    required this.bundle,
    required this.profileById,
    required this.isScoreLocked,
    this.nextMatch,
    this.onJumpToMatch,
    this.onSaved,
    this.onSportEvent,
  });

  final Competition competition;
  final MatchWithDetails<dynamic> bundle;
  final Map<String, ParticipantProfile> profileById;
  final bool isScoreLocked;
  final MatchWithDetails<dynamic>? nextMatch;
  final ValueChanged<MatchWithDetails<dynamic>>? onJumpToMatch;
  final ValueChanged<String>? onSaved;
  final void Function(SportActionKind kind, String label, String? subtitle)?
      onSportEvent;

  @override
  ConsumerState<CricketScorekeeperCard> createState() =>
      _CricketScorekeeperCardState();
}

class _CricketScorekeeperCardState
    extends ConsumerState<CricketScorekeeperCard> {
  String? _loadedMatchId;
  late CricketMatchDetails _draft;
  int _activeInningsIndex = 0; // 0 = 1st Innings, 1 = 2nd Innings
  int _selectedOverNumber = 1;
  bool _isLive = false;
  bool _isEditingCompleted = false;
  bool _isSaving = false;
  bool _autoTossTriggered = false;
  String? _errorMessage;
  String? _toastMessage;

  String? _activeBatterName;
  String? _activeBowlerName;

  final _notesCtrl = TextEditingController();
  final _customOversCtrl = TextEditingController();
  final _quickAddBatterCtrl = TextEditingController();
  final _quickAddBowlerCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _syncFromBundle(force: true);
  }

  @override
  void didUpdateWidget(covariant CricketScorekeeperCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bundle.match.id != widget.bundle.match.id) {
      _syncFromBundle(force: true);
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _customOversCtrl.dispose();
    _quickAddBatterCtrl.dispose();
    _quickAddBowlerCtrl.dispose();
    super.dispose();
  }

  void _syncFromBundle({bool force = false}) {
    if (!force && _loadedMatchId == widget.bundle.match.id) return;
    _loadedMatchId = widget.bundle.match.id;
    final module = CricketModule();
    final existing = widget.bundle.details is CricketMatchDetails
        ? widget.bundle.details as CricketMatchDetails
        : module.createDefaultDetailsForCompetition(
            widget.competition,
            widget.bundle.match.id,
            DateTime.now().toUtc(),
          );
    _draft = _hydrateSquadDefaults(existing);
    _isLive = widget.bundle.match.status == MatchStatus.inProgress;
    _isEditingCompleted = false;
    _autoTossTriggered = false;
    _errorMessage = null;
    _toastMessage = null;
    _notesCtrl.text = widget.bundle.match.notes ?? '';
    _customOversCtrl.text = _draft.oversLimit?.toString() ?? '';
    _selectedOverNumber = (_currentInnings.overs.isEmpty
            ? 1
            : _currentInnings.overs.last.overNumber)
        .clamp(1, 999);
    _activeBatterName = _currentInnings.batters.firstOrNull?.name;
    _activeBowlerName = _currentInnings.bowlers.firstOrNull?.name;

    if (!_autoTossTriggered &&
        _draft.pendingToss &&
        widget.bundle.match.status == MatchStatus.scheduled) {
      _autoTossTriggered = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _launchCoinToss(
            team1Name: _teamNameForSlot(1),
            team2Name: _teamNameForSlot(2),
            persistImmediately: true,
          );
        }
      });
    }
  }

  CricketMatchDetails _hydrateSquadDefaults(CricketMatchDetails src) {
    return src.copyWith(
      innings1: _seedSquadIfNeeded(src.innings1),
      innings2: _seedSquadIfNeeded(src.innings2),
    );
  }

  CricketInnings _seedSquadIfNeeded(CricketInnings inn) {
    final batProfile = _profileForSlot(inn.battingSlot);
    final bowlProfile = _profileForSlot(inn.battingSlot == 1 ? 2 : 1);
    var nextBatters = inn.batters;
    var nextBowlers = inn.bowlers;
    if (nextBatters.isEmpty &&
        batProfile != null &&
        batProfile.squadMembers.isNotEmpty) {
      nextBatters = [
        for (final m in batProfile.squadMembers)
          CricketBatterEntry(playerId: m.id, name: m.displayName),
      ];
    }
    if (nextBowlers.isEmpty &&
        bowlProfile != null &&
        bowlProfile.squadMembers.isNotEmpty) {
      nextBowlers = [
        for (final m in bowlProfile.squadMembers)
          CricketBowlerEntry(playerId: m.id, name: m.displayName),
      ];
    }
    return inn.copyWith(batters: nextBatters, bowlers: nextBowlers);
  }

  ParticipantProfile? _profileForSlot(int slot) {
    final mp =
        widget.bundle.participants.where((p) => p.slot == slot).firstOrNull;
    if (mp == null) return null;
    return widget.profileById[mp.competitionParticipantId];
  }

  String _teamNameForSlot(int slot) {
    return _profileForSlot(slot)?.primaryDisplayName(isTeamGame: true) ??
        'Team $slot';
  }

  CricketInnings get _currentInnings =>
      _activeInningsIndex == 0 ? _draft.innings1 : _draft.innings2;

  void _updateCurrentInnings(CricketInnings updated) {
    setState(() {
      if (_activeInningsIndex == 0) {
        _draft = _draft.copyWith(innings1: updated);
      } else {
        _draft = _draft.copyWith(innings2: updated);
      }
      _errorMessage = null;
      _toastMessage = null;
    });
  }

  void _setBattingFirstSlot(int batFirstSlot) {
    final secondSlot = batFirstSlot == 1 ? 2 : 1;
    final currentSlot1 = _draft.inningsForSlot(1).copyWith(
          battingSlot: 1,
        );
    final currentSlot2 = _draft.inningsForSlot(2).copyWith(
          battingSlot: 2,
        );
    setState(() {
      _draft = _draft.copyWith(
        battingFirstSlot: batFirstSlot,
        innings1: batFirstSlot == 1 ? currentSlot1 : currentSlot2,
        innings2: secondSlot == 2 ? currentSlot2 : currentSlot1,
      );
      _activeBatterName = _currentInnings.batters.firstOrNull?.name;
      _activeBowlerName = _currentInnings.bowlers.firstOrNull?.name;
    });
  }

  bool get _editable {
    if (widget.isScoreLocked) return false;
    return widget.bundle.match.status != MatchStatus.completed ||
        _isEditingCompleted;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final editable = _editable;
    final isCompleted = widget.bundle.match.status == MatchStatus.completed;
    final team1Name = _teamNameForSlot(1);
    final team2Name = _teamNameForSlot(2);
    final inn1 = _draft.innings1;
    final inn2 = _draft.innings2;
    final inn1Team = _teamNameForSlot(inn1.battingSlot);
    final inn2Team = _teamNameForSlot(inn2.battingSlot);
    final isTied = inn1.runs == inn2.runs;
    final showSuperOver =
        widget.bundle.match.stage.isKnockout ||
        (isTied && (inn1.runs > 0 || inn2.runs > 0 || _draft.superOverSide1Runs != null));

    return Material(
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Live / Completed scoreboard banner
          Container(
            padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _ScoreTeamColumn(
                        profile: _profileForSlot(inn1.battingSlot),
                        teamName: inn1Team,
                        inningBadge: '1st Inn',
                        scoreText: '${inn1.runs}/${inn1.wickets}',
                        oversText: '${inn1.oversText} ov',
                        selected: _activeInningsIndex == 0,
                        onTap: () => setState(() {
                          _activeInningsIndex = 0;
                          _selectedOverNumber = (_draft.innings1.overs.isEmpty
                                  ? 1
                                  : _draft.innings1.overs.last.overNumber)
                              .clamp(1, 999);
                          _activeBatterName =
                              _draft.innings1.batters.firstOrNull?.name;
                          _activeBowlerName =
                              _draft.innings1.bowlers.firstOrNull?.name;
                        }),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VarsityCobaltSpacing.gutterSm,
                      ),
                      child: Text(
                        'VS',
                        style: VarsityCobaltTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _ScoreTeamColumn(
                        profile: _profileForSlot(inn2.battingSlot),
                        teamName: inn2Team,
                        inningBadge: '2nd Inn',
                        scoreText: '${inn2.runs}/${inn2.wickets}',
                        oversText: '${inn2.oversText} ov',
                        selected: _activeInningsIndex == 1,
                        onTap: () => setState(() {
                          _activeInningsIndex = 1;
                          _selectedOverNumber = (_draft.innings2.overs.isEmpty
                                  ? 1
                                  : _draft.innings2.overs.last.overNumber)
                              .clamp(1, 999);
                          _activeBatterName =
                              _draft.innings2.batters.firstOrNull?.name;
                          _activeBowlerName =
                              _draft.innings2.bowlers.firstOrNull?.name;
                        }),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                Text(
                  CricketModule.describeMatchResult(
                    details: _draft,
                    team1Name: team1Name,
                    team2Name: team2Name,
                    isCompleted: isCompleted && !editable,
                  ),
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (editable &&
                    inn1.runs == 0 &&
                    inn1.legalBalls == 0 &&
                    inn2.runs == 0 &&
                    inn2.legalBalls == 0) ...[
                  const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                  OutlinedButton.icon(
                    onPressed: () => _launchCoinToss(
                      team1Name: team1Name,
                      team2Name: team2Name,
                    ),
                    icon: const Icon(Symbols.toll, size: 16),
                    label: Text(
                      _draft.tossUsed ? 'Redo Coin Toss' : 'Perform Coin Toss',
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: VarsityCobaltSpacing.gutterMd),

          // Scoring Mode Switcher: Simple vs Advanced
          Row(
            children: [
              Expanded(
                child: Text(
                  'Scoring mode',
                  style: textTheme.labelLarge,
                ),
              ),
              Text(
                _draft.oversLimit == null
                    ? 'Unlimited overs'
                    : '${_draft.oversLimit} overs max',
                style: VarsityCobaltTypography.monoSm.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          SegmentedButton<CricketScoringMode>(
            segments: const [
              ButtonSegment(
                value: CricketScoringMode.simple,
                label: Text('Simple (Score & Over)'),
              ),
              ButtonSegment(
                value: CricketScoringMode.advanced,
                label: Text('Advanced (Players)'),
              ),
            ],
            selected: {_draft.scoringMode},
            onSelectionChanged: editable
                ? (sel) {
                    final nextMode = sel.first;
                    final enablePlayers = nextMode == CricketScoringMode.advanced;
                    setState(() {
                      _draft = _draft.copyWith(
                        scoringMode: nextMode,
                        innings1: _draft.innings1.copyWith(
                          useIndividualBatters: enablePlayers
                              ? true
                              : _draft.innings1.useIndividualBatters,
                          useIndividualBowlers: enablePlayers
                              ? true
                              : _draft.innings1.useIndividualBowlers,
                        ),
                        innings2: _draft.innings2.copyWith(
                          useIndividualBatters: enablePlayers
                              ? true
                              : _draft.innings2.useIndividualBatters,
                          useIndividualBowlers: enablePlayers
                              ? true
                              : _draft.innings2.useIndividualBowlers,
                        ),
                      );
                    });
                  }
                : null,
          ),

          if (editable) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            // Match settings & optional Toss (collapsible so scoring stays front & center)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(
                bottom: VarsityCobaltSpacing.gutterSm,
              ),
              title: Text(
                _draft.tossUsed
                    ? 'Toss & Match Setup · ${_draft.tossWinnerSlot == 1 ? team1Name : team2Name} (${_draft.tossDecision?.label ?? 'bat'})'
                    : 'Match Setup & Optional Toss ($inn1Team bats 1st)',
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              children: [
                _buildTossAndOversControls(
                  context,
                  scheme,
                  textTheme,
                  team1Name: team1Name,
                  team2Name: team2Name,
                ),
              ],
            ),
          ],

          const Divider(height: VarsityCobaltSpacing.gutterLg),

          // Innings Switcher
          SegmentedButton<int>(
            segments: [
              ButtonSegment(
                value: 0,
                label: Text('1st Inn · $inn1Team'),
              ),
              ButtonSegment(
                value: 1,
                label: Text('2nd Inn · $inn2Team'),
              ),
            ],
            selected: {_activeInningsIndex},
            onSelectionChanged: (sel) {
              setState(() {
                _activeInningsIndex = sel.first;
                _selectedOverNumber = (_currentInnings.overs.isEmpty
                        ? 1
                        : _currentInnings.overs.last.overNumber)
                    .clamp(1, 999);
                _activeBatterName = _currentInnings.batters.firstOrNull?.name;
                _activeBowlerName = _currentInnings.bowlers.firstOrNull?.name;
              });
            },
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),

          // Score / Over Entry + Optional Extras + Optional Batting & Fielding Teams
          _buildInningsSection(
            context,
            scheme,
            textTheme,
            inn: _currentInnings,
            battingTeam: _teamNameForSlot(_currentInnings.battingSlot),
            bowlingTeam:
                _teamNameForSlot(_currentInnings.battingSlot == 1 ? 2 : 1),
            editable: editable,
          ),

          if (showSuperOver) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            _buildSuperOverCard(
              context,
              scheme,
              textTheme,
              team1Name: team1Name,
              team2Name: team2Name,
              editable: editable,
            ),
          ],

          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          TextField(
            controller: _notesCtrl,
            enabled: editable,
            decoration: const InputDecoration(
              labelText: 'Match notes / player of the match (optional)',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),

          if (editable) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark match LIVE (in progress)'),
              value: _isLive,
              onChanged: (val) => setState(() => _isLive = val),
            ),
          ],

          if (_errorMessage != null) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            Text(
              _errorMessage!,
              style: textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ],

          const SizedBox(height: VarsityCobaltSpacing.gutterMd),

          if (widget.isScoreLocked)
            Row(
              children: [
                const Expanded(
                  child: FilledButton.tonal(
                    onPressed: null,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Scores Locked'),
                    ),
                  ),
                ),
                if (widget.nextMatch != null && widget.onJumpToMatch != null) ...[
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => widget.onJumpToMatch!(widget.nextMatch!),
                      icon: const Icon(Symbols.arrow_forward, size: 16),
                      label: const Text('Next Match'),
                    ),
                  ),
                ],
              ],
            )
          else if (editable)
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _isSaving ? null : _saveResult,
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
                  onPressed: _isSaving ? null : _confirmReset,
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
                if (widget.nextMatch != null && widget.onJumpToMatch != null) ...[
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => widget.onJumpToMatch!(widget.nextMatch!),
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
      ),
    );
  }

  Widget _buildTossAndOversControls(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme, {
    required String team1Name,
    required String team2Name,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Use Toss'),
          subtitle: Text(
            _draft.tossUsed
                ? 'Winner & Bat/Bowl choice set batting order'
                : 'Skipped · Pick who bats first directly',
          ),
          value: _draft.tossUsed,
          onChanged: (used) {
            if (used) {
              final winner = _draft.tossWinnerSlot ?? 1;
              final decision = _draft.tossDecision ?? CricketTossDecision.bat;
              final batFirst = decision == CricketTossDecision.bat
                  ? winner
                  : (winner == 1 ? 2 : 1);
              setState(() {
                _draft = _draft.copyWith(
                  tossUsed: true,
                  tossWinnerSlot: winner,
                  tossDecision: decision,
                );
              });
              _setBattingFirstSlot(batFirst);
            } else {
              setState(() {
                _draft = _draft.copyWith(tossUsed: false, clearToss: true);
              });
            }
          },
        ),
        if (_draft.tossUsed) ...[
          FilledButton.tonalIcon(
            onPressed: () => _launchCoinToss(
              team1Name: team1Name,
              team2Name: team2Name,
            ),
            icon: const Icon(Symbols.toll, size: 18),
            label: const Text('Perform Coin Toss'),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          Wrap(
            spacing: VarsityCobaltSpacing.gutterXs,
            children: [
              ChoiceChip(
                label: Text('$team1Name won toss'),
                selected: (_draft.tossWinnerSlot ?? 1) == 1,
                onSelected: (_) {
                  final dec = _draft.tossDecision ?? CricketTossDecision.bat;
                  setState(() {
                    _draft = _draft.copyWith(tossWinnerSlot: 1);
                  });
                  _setBattingFirstSlot(dec == CricketTossDecision.bat ? 1 : 2);
                },
              ),
              ChoiceChip(
                label: Text('$team2Name won toss'),
                selected: _draft.tossWinnerSlot == 2,
                onSelected: (_) {
                  final dec = _draft.tossDecision ?? CricketTossDecision.bat;
                  setState(() {
                    _draft = _draft.copyWith(tossWinnerSlot: 2);
                  });
                  _setBattingFirstSlot(dec == CricketTossDecision.bat ? 2 : 1);
                },
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          Wrap(
            spacing: VarsityCobaltSpacing.gutterXs,
            children: CricketTossDecision.values.map((d) {
              return ChoiceChip(
                label: Text(d.label),
                selected: (_draft.tossDecision ?? CricketTossDecision.bat) == d,
                onSelected: (_) {
                  final winner = _draft.tossWinnerSlot ?? 1;
                  setState(() {
                    _draft = _draft.copyWith(tossDecision: d);
                  });
                  _setBattingFirstSlot(
                    d == CricketTossDecision.bat
                        ? winner
                        : (winner == 1 ? 2 : 1),
                  );
                },
              );
            }).toList(),
          ),
        ] else ...[
          Text(
            'Who bats first?',
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          Wrap(
            spacing: VarsityCobaltSpacing.gutterXs,
            children: [
              ChoiceChip(
                label: Text('$team1Name bats 1st'),
                selected: _draft.battingFirstSlot == 1,
                onSelected: (_) => _setBattingFirstSlot(1),
              ),
              ChoiceChip(
                label: Text('$team2Name bats 1st'),
                selected: _draft.battingFirstSlot == 2,
                onSelected: (_) => _setBattingFirstSlot(2),
              ),
            ],
          ),
        ],
        const SizedBox(height: VarsityCobaltSpacing.gutterSm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _customOversCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Overs limit (blank = unlimited)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (val) {
                  final trimmed = val.trim();
                  if (trimmed.isEmpty) {
                    setState(() => _draft = _draft.copyWith(clearOversLimit: true));
                  } else {
                    final parsed = int.tryParse(trimmed);
                    if (parsed != null && parsed > 0) {
                      setState(() => _draft = _draft.copyWith(oversLimit: parsed));
                    }
                  }
                },
              ),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
            DropdownButton<int>(
              value: [6, 8, 10, 12].contains(_draft.wicketsLimit)
                  ? _draft.wicketsLimit
                  : 10,
              items: const [6, 8, 10, 12]
                  .map((w) => DropdownMenuItem(value: w, child: Text('$w wkts')))
                  .toList(),
              onChanged: (w) {
                if (w != null) {
                  setState(() => _draft = _draft.copyWith(wicketsLimit: w));
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInningsSection(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme, {
    required CricketInnings inn,
    required String battingTeam,
    required String bowlingTeam,
    required bool editable,
  }) {
    final isAdvanced = _draft.scoringMode == CricketScoringMode.advanced;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Score & Overs recording granularity
        Text(
          'How to record overs & score',
          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterXs),
        SegmentedButton<CricketEntryMode>(
          segments: const [
            ButtonSegment(
              value: CricketEntryMode.summary,
              label: Text('All Overs'),
            ),
            ButtonSegment(
              value: CricketEntryMode.perOver,
              label: Text('Per Over'),
            ),
            ButtonSegment(
              value: CricketEntryMode.ballByBall,
              label: Text('Ball by Ball'),
            ),
          ],
          selected: {inn.entryMode},
          onSelectionChanged: editable
              ? (sel) => _updateCurrentInnings(
                    inn.copyWith(entryMode: sel.first),
                  )
              : null,
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterMd),

        if (inn.entryMode == CricketEntryMode.summary)
          _buildSummaryEntryPanel(context, scheme, textTheme, inn, editable)
        else if (inn.entryMode == CricketEntryMode.perOver)
          _buildPerOverEntryPanel(context, scheme, textTheme, inn, editable)
        else
          _buildBallByBallPanel(context, scheme, textTheme, inn, editable),

        const SizedBox(height: VarsityCobaltSpacing.gutterMd),

        // Optional Extras (Off / Total Only / Breakdown)
        _buildExtrasSection(context, scheme, textTheme, inn, editable),

        const SizedBox(height: VarsityCobaltSpacing.gutterMd),

        // Batting Side: Team as a whole vs Individual players (both modes support either!)
        _buildBattingPlayersSection(
          context,
          scheme,
          textTheme,
          inn: inn,
          battingTeam: battingTeam,
          forceExpanded: isAdvanced,
          editable: editable,
        ),

        const SizedBox(height: VarsityCobaltSpacing.gutterMd),

        // Fielding / Bowling Side: Team as a whole vs Individual bowlers/fielders
        _buildFieldingPlayersSection(
          context,
          scheme,
          textTheme,
          inn: inn,
          bowlingTeam: bowlingTeam,
          forceExpanded: isAdvanced,
          editable: editable,
        ),
      ],
    );
  }

  Widget _buildSummaryEntryPanel(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme,
    CricketInnings inn,
    bool editable,
  ) {
    final maxBalls =
        _draft.oversLimit != null ? _draft.oversLimit! * 6 : 9999;

    void setRuns(int r) {
      final clamped = r.clamp(0, 9999);
      final delta = clamped - inn.runs;
      _updateCurrentInnings(inn.copyWith(runs: clamped));
      if (delta == 6) {
        widget.onSportEvent?.call(
          SportActionKind.cricketSix,
          'SIX!',
          '+6 runs',
        );
      } else if (delta == 4) {
        widget.onSportEvent?.call(
          SportActionKind.cricketFour,
          'FOUR!',
          '+4 runs',
        );
      } else if (delta > 0) {
        widget.onSportEvent?.call(
          SportActionKind.cricketRun,
          '+$delta',
          delta == 1 ? 'run' : 'runs',
        );
      }
    }

    void setWkts(int w) {
      final clamped = w.clamp(0, _draft.wicketsLimit);
      final gainedWicket = clamped > inn.wickets;
      _updateCurrentInnings(
        inn.copyWith(
          wickets: clamped,
          allOut: clamped >= _draft.wicketsLimit ? true : inn.allOut,
        ),
      );
      if (gainedWicket) {
        widget.onSportEvent?.call(
          SportActionKind.cricketWicket,
          'WICKET!',
          _teamNameForSlot(inn.battingSlot),
        );
      }
    }

    void setBalls(int b) =>
        _updateCurrentInnings(inn.copyWith(legalBalls: b.clamp(0, maxBalls)));

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          Row(
            children: [
              Expanded(
                child: _CricketStepperBox(
                  label: 'Runs',
                  value: '${inn.runs}',
                  onDecrement:
                      editable && inn.runs > 0 ? () => setRuns(inn.runs - 1) : null,
                  onIncrement: editable ? () => setRuns(inn.runs + 1) : null,
                  onEditTap: editable
                      ? () async {
                          final v = await _promptIntInput(
                            context,
                            title: 'Enter Total Runs',
                            initial: inn.runs,
                          );
                          if (v != null) setRuns(v);
                        }
                      : null,
                ),
              ),
              const SizedBox(width: VarsityCobaltSpacing.gutterSm),
              Expanded(
                child: _CricketStepperBox(
                  label: 'Wickets',
                  value: '${inn.wickets}',
                  onDecrement: editable && inn.wickets > 0
                      ? () => setWkts(inn.wickets - 1)
                      : null,
                  onIncrement: editable && inn.wickets < _draft.wicketsLimit
                      ? () => setWkts(inn.wickets + 1)
                      : null,
                ),
              ),
            ],
          ),
          if (editable) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterXs),
            Wrap(
              spacing: 6,
              children: [1, 4, 6, 10]
                  .map(
                    (delta) => ActionChip(
                      label: Text('+$delta'),
                      onPressed: () => setRuns(inn.runs + delta),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Row(
            children: [
              Expanded(
                child: _CricketStepperBox(
                  label: 'Overs (${inn.completedOvers})',
                  value: '${inn.completedOvers}',
                  onDecrement: editable && inn.completedOvers > 0
                      ? () => setBalls(
                            (inn.completedOvers - 1) * 6 + inn.ballsInOver,
                          )
                      : null,
                  onIncrement: editable && inn.legalBalls + 6 <= maxBalls
                      ? () => setBalls(
                            (inn.completedOvers + 1) * 6 + inn.ballsInOver,
                          )
                      : null,
                ),
              ),
              const SizedBox(width: VarsityCobaltSpacing.gutterSm),
              Expanded(
                child: _CricketStepperBox(
                  label: 'Balls (.${inn.ballsInOver})',
                  value: '${inn.ballsInOver}',
                  onDecrement: editable && inn.legalBalls > 0
                      ? () => setBalls(inn.legalBalls - 1)
                      : null,
                  onIncrement: editable && inn.legalBalls < maxBalls
                      ? () => setBalls(inn.legalBalls + 1)
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text('Team All Out'),
            subtitle: const Text(
              'Counts full overs quota in Net Run Rate',
            ),
            value: inn.allOut,
            onChanged: editable
                ? (v) => _updateCurrentInnings(inn.copyWith(allOut: v))
                : null,
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildPerOverEntryPanel(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme,
    CricketInnings inn,
    bool editable,
  ) {
    final oversByNum = {for (final o in inn.overs) o.overNumber: o};
    final limit = _draft.oversLimit;
    final highestEntered = inn.overs.fold<int>(
      0,
      (mx, o) => o.overNumber > mx ? o.overNumber : mx,
    );
    final slotCount = limit ?? (highestEntered == 0 ? 1 : highestEntered);

    void upsertOver(CricketOverRecord updatedOver) {
      final prev = oversByNum[updatedOver.overNumber];
      final deltaRuns = updatedOver.runs - (prev?.runs ?? 0);
      final deltaWkts = updatedOver.wickets - (prev?.wickets ?? 0);
      final map = {...oversByNum, updatedOver.overNumber: updatedOver};
      final list = map.values.toList()
        ..sort((a, b) => a.overNumber.compareTo(b.overNumber));
      final sumRuns = list.fold<int>(0, (s, o) => s + o.runs) +
          inn.extras.effectiveTotal;
      final sumWkts =
          list.fold<int>(0, (s, o) => s + o.wickets).clamp(0, _draft.wicketsLimit);
      final sumBalls = list.fold<int>(0, (s, o) => s + o.legalBalls);
      _updateCurrentInnings(
        inn.copyWith(
          overs: list,
          runs: sumRuns,
          wickets: sumWkts,
          legalBalls: sumBalls,
        ),
      );
      if (deltaWkts > 0) {
        widget.onSportEvent?.call(
          SportActionKind.cricketWicket,
          'WICKET!',
          'Over ${updatedOver.overNumber}',
        );
      } else if (deltaRuns == 6) {
        widget.onSportEvent?.call(SportActionKind.cricketSix, 'SIX!', '+6 runs');
      } else if (deltaRuns == 4) {
        widget.onSportEvent?.call(
          SportActionKind.cricketFour,
          'FOUR!',
          '+4 runs',
        );
      } else if (deltaRuns > 0) {
        widget.onSportEvent?.call(
          SportActionKind.cricketRun,
          '+$deltaRuns',
          'Over ${updatedOver.overNumber}',
        );
      }
    }

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tap any over to log (${inn.runs}/${inn.wickets} in ${inn.oversText} ov)',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (editable)
                TextButton.icon(
                  onPressed: () => upsertOver(
                    CricketOverRecord(overNumber: slotCount + 1),
                  ),
                  icon: const Icon(Symbols.add, size: 16),
                  label: const Text('Over'),
                ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var overNum = 1; overNum <= slotCount; overNum++)
                Builder(
                  builder: (context) {
                    final rec = oversByNum[overNum];
                    final label = rec == null
                        ? 'Ov $overNum'
                        : 'Ov $overNum · ${rec.runs}/${rec.wickets}';
                    return ActionChip(
                      avatar: Icon(
                        rec != null
                            ? Symbols.check_circle
                            : Symbols.add_circle_outline,
                        size: 16,
                      ),
                      label: Text(label),
                      onPressed: editable
                          ? () => _editSingleOverDialog(
                                context,
                                overNumber: overNum,
                                existing: rec,
                                onSave: upsertOver,
                              )
                          : null,
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBallByBallPanel(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme,
    CricketInnings inn,
    bool editable,
  ) {
    final oversMap = {for (final o in inn.overs) o.overNumber: o};
    final activeOver = oversMap[_selectedOverNumber] ??
        CricketOverRecord(overNumber: _selectedOverNumber, legalBalls: 0);
    final legalBallsInOver =
        activeOver.balls.where((b) => b.isLegalDelivery).length;

    void recordBall(CricketBallEvent ball) {
      final updatedBalls = [...activeOver.balls, ball];
      final overRuns = updatedBalls.fold<int>(0, (s, b) => s + b.totalRuns);
      final overWkts = updatedBalls.where((b) => b.isWicket).length;
      final overExtras = updatedBalls.fold<int>(0, (s, b) => s + b.extraRuns);
      final overLegal = updatedBalls.where((b) => b.isLegalDelivery).length;

      final nextOversMap = {
        ...oversMap,
        _selectedOverNumber: activeOver.copyWith(
          runs: overRuns,
          wickets: overWkts,
          extras: overExtras,
          legalBalls: overLegal,
          bowlerName: _activeBowlerName ?? activeOver.bowlerName,
          balls: updatedBalls,
        ),
      };
      final sortedOvers = nextOversMap.values.toList()
        ..sort((a, b) => a.overNumber.compareTo(b.overNumber));

      final nextBatters = [...inn.batters];
      if (_activeBatterName != null) {
        final bIdx =
            nextBatters.indexWhere((b) => b.name == _activeBatterName);
        if (bIdx >= 0) {
          final cur = nextBatters[bIdx];
          nextBatters[bIdx] = cur.copyWith(
            runs: cur.runs + ball.runsOffBat,
            balls: cur.balls + (ball.extraType == 'wd' ? 0 : 1),
            fours: cur.fours + (ball.runsOffBat == 4 ? 1 : 0),
            sixes: cur.sixes + (ball.runsOffBat == 6 ? 1 : 0),
            isOut: cur.isOut || ball.isWicket,
          );
        }
      }

      final nextBowlers = [...inn.bowlers];
      if (_activeBowlerName != null) {
        final bwIdx =
            nextBowlers.indexWhere((b) => b.name == _activeBowlerName);
        if (bwIdx >= 0) {
          final cur = nextBowlers[bwIdx];
          final chargedRuns = (ball.extraType == 'b' || ball.extraType == 'lb')
              ? 0
              : ball.totalRuns;
          nextBowlers[bwIdx] = cur.copyWith(
            legalBalls: cur.legalBalls + (ball.isLegalDelivery ? 1 : 0),
            runsConceded: cur.runsConceded + chargedRuns,
            wickets: cur.wickets + (ball.isWicket ? 1 : 0),
          );
        }
      }

      var nextExtras = inn.extras;
      if (ball.extraRuns > 0 && inn.extras.mode == CricketExtrasMode.none) {
        nextExtras = const CricketExtras(mode: CricketExtrasMode.breakdown);
      }
      if (ball.extraType != null) {
        nextExtras = switch (ball.extraType) {
          'wd' => nextExtras.copyWith(wides: nextExtras.wides + ball.extraRuns),
          'nb' =>
            nextExtras.copyWith(noBalls: nextExtras.noBalls + ball.extraRuns),
          'b' => nextExtras.copyWith(byes: nextExtras.byes + ball.extraRuns),
          'lb' =>
            nextExtras.copyWith(legByes: nextExtras.legByes + ball.extraRuns),
          _ => nextExtras,
        };
      }

      final totalRuns = sortedOvers.fold<int>(0, (s, o) => s + o.runs);
      final totalWkts = sortedOvers
          .fold<int>(0, (s, o) => s + o.wickets)
          .clamp(0, _draft.wicketsLimit);
      final totalBalls = sortedOvers.fold<int>(0, (s, o) => s + o.legalBalls);

      _updateCurrentInnings(
        inn.copyWith(
          overs: sortedOvers,
          runs: totalRuns,
          wickets: totalWkts,
          legalBalls: totalBalls,
          batters: nextBatters,
          bowlers: nextBowlers,
          extras: nextExtras,
        ),
      );

      if (ball.isWicket) {
        widget.onSportEvent?.call(
          SportActionKind.cricketWicket,
          'WICKET!',
          _activeBowlerName ?? _teamNameForSlot(inn.battingSlot),
        );
      } else if (ball.runsOffBat == 6) {
        widget.onSportEvent?.call(
          SportActionKind.cricketSix,
          'SIX!',
          _activeBatterName ?? '+6 runs',
        );
      } else if (ball.runsOffBat == 4) {
        widget.onSportEvent?.call(
          SportActionKind.cricketFour,
          'FOUR!',
          _activeBatterName ?? '+4 runs',
        );
      } else if (ball.totalRuns > 0) {
        widget.onSportEvent?.call(
          SportActionKind.cricketRun,
          '+${ball.totalRuns}',
          ball.extraType != null
              ? ball.badgeLabel
              : (ball.totalRuns == 1 ? 'run' : 'runs'),
        );
      }

      if (overLegal >= 6 &&
          (_draft.oversLimit == null ||
              _selectedOverNumber < _draft.oversLimit!)) {
        setState(() => _selectedOverNumber++);
      }
    }

    void undoLastBall() {
      if (activeOver.balls.isEmpty) return;
      final remaining = activeOver.balls.sublist(0, activeOver.balls.length - 1);
      final nextOversMap = {
        ...oversMap,
        _selectedOverNumber: activeOver.copyWith(
          runs: remaining.fold<int>(0, (s, b) => s + b.totalRuns),
          wickets: remaining.where((b) => b.isWicket).length,
          extras: remaining.fold<int>(0, (s, b) => s + b.extraRuns),
          legalBalls: remaining.where((b) => b.isLegalDelivery).length,
          balls: remaining,
        ),
      };
      final sorted = nextOversMap.values.toList()
        ..sort((a, b) => a.overNumber.compareTo(b.overNumber));
      _updateCurrentInnings(
        inn.copyWith(
          overs: sorted,
          runs: sorted.fold<int>(0, (s, o) => s + o.runs),
          wickets: sorted
              .fold<int>(0, (s, o) => s + o.wickets)
              .clamp(0, _draft.wicketsLimit),
          legalBalls: sorted.fold<int>(0, (s, o) => s + o.legalBalls),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Over $_selectedOverNumber ($legalBallsInOver/6 balls)',
                style: textTheme.titleSmall,
              ),
              const Spacer(),
              IconButton(
                onPressed: _selectedOverNumber > 1
                    ? () => setState(() => _selectedOverNumber--)
                    : null,
                icon: const Icon(Symbols.chevron_left, size: 18),
                tooltip: 'Previous over',
              ),
              IconButton(
                onPressed: (_draft.oversLimit == null ||
                        _selectedOverNumber < _draft.oversLimit!)
                    ? () => setState(() => _selectedOverNumber++)
                    : null,
                icon: const Icon(Symbols.chevron_right, size: 18),
                tooltip: 'Next over',
              ),
            ],
          ),
          if ((inn.batters.isNotEmpty || inn.bowlers.isNotEmpty) && editable) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (inn.batters.isNotEmpty)
                  DropdownButton<String>(
                    value: inn.batters.any((b) => b.name == _activeBatterName)
                        ? _activeBatterName
                        : inn.batters.first.name,
                    hint: const Text('Striker'),
                    items: inn.batters
                        .map(
                          (b) => DropdownMenuItem(
                            value: b.name,
                            child: Text('Bat: ${b.name}'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _activeBatterName = v),
                  ),
                if (inn.bowlers.isNotEmpty)
                  DropdownButton<String>(
                    value: inn.bowlers.any((b) => b.name == _activeBowlerName)
                        ? _activeBowlerName
                        : inn.bowlers.first.name,
                    hint: const Text('Bowler'),
                    items: inn.bowlers
                        .map(
                          (b) => DropdownMenuItem(
                            value: b.name,
                            child: Text('Bowl: ${b.name}'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _activeBowlerName = v),
                  ),
              ],
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          ],
          if (activeOver.balls.isNotEmpty) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: activeOver.balls
                  .map(
                    (b) => Chip(
                      visualDensity: VisualDensity.compact,
                      backgroundColor: b.isWicket
                          ? scheme.errorContainer
                          : (b.runsOffBat >= 4
                                ? scheme.secondaryContainer
                                : scheme.surfaceContainer),
                      label: Text(
                        b.badgeLabel,
                        style: VarsityCobaltTypography.monoSm,
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          ],
          if (editable)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in [0, 1, 2, 3, 4, 6])
                  FilledButton.tonal(
                    onPressed: () => recordBall(
                      CricketBallEvent(
                        runsOffBat: r,
                        batterName: _activeBatterName,
                        bowlerName: _activeBowlerName,
                      ),
                    ),
                    child: Text('$r'),
                  ),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.errorContainer,
                    foregroundColor: scheme.onErrorContainer,
                  ),
                  onPressed: inn.wickets < _draft.wicketsLimit
                      ? () => recordBall(
                            CricketBallEvent(
                              isWicket: true,
                              batterName: _activeBatterName,
                              bowlerName: _activeBowlerName,
                            ),
                          )
                      : null,
                  child: const Text('W'),
                ),
                OutlinedButton(
                  onPressed: () => recordBall(
                    CricketBallEvent(
                      extraType: 'wd',
                      extraRuns: 1,
                      bowlerName: _activeBowlerName,
                    ),
                  ),
                  child: const Text('Wd'),
                ),
                OutlinedButton(
                  onPressed: () => recordBall(
                    CricketBallEvent(
                      extraType: 'nb',
                      extraRuns: 1,
                      bowlerName: _activeBowlerName,
                    ),
                  ),
                  child: const Text('Nb'),
                ),
                OutlinedButton(
                  onPressed: () => recordBall(
                    CricketBallEvent(
                      extraType: 'b',
                      extraRuns: 1,
                      batterName: _activeBatterName,
                      bowlerName: _activeBowlerName,
                    ),
                  ),
                  child: const Text('B'),
                ),
                OutlinedButton(
                  onPressed: () => recordBall(
                    CricketBallEvent(
                      extraType: 'lb',
                      extraRuns: 1,
                      batterName: _activeBatterName,
                      bowlerName: _activeBowlerName,
                    ),
                  ),
                  child: const Text('Lb'),
                ),
                if (activeOver.balls.isNotEmpty)
                  TextButton.icon(
                    onPressed: undoLastBall,
                    icon: const Icon(Symbols.undo, size: 16),
                    label: const Text('Undo ball'),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildExtrasSection(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme,
    CricketInnings inn,
    bool editable,
  ) {
    final extras = inn.extras;

    void applyExtras(CricketExtras nextExtras) {
      final delta = nextExtras.effectiveTotal - extras.effectiveTotal;
      _updateCurrentInnings(
        inn.copyWith(
          extras: nextExtras,
          runs: (inn.runs + delta).clamp(0, 9999),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Extras (optional · ${extras.effectiveTotal})',
                  style: textTheme.labelLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          SegmentedButton<CricketExtrasMode>(
            segments: const [
              ButtonSegment(
                value: CricketExtrasMode.none,
                label: Text('Off'),
              ),
              ButtonSegment(
                value: CricketExtrasMode.totalOnly,
                label: Text('All Together'),
              ),
              ButtonSegment(
                value: CricketExtrasMode.breakdown,
                label: Text('Specify Type'),
              ),
            ],
            selected: {extras.mode},
            onSelectionChanged: editable
                ? (sel) => applyExtras(extras.copyWith(mode: sel.first))
                : null,
          ),
          if (extras.mode == CricketExtrasMode.totalOnly) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            _InlineStatStepperRow(
              label: 'Total Extras (Wd, Nb, B, Lb combined)',
              value: extras.totalOnly,
              onDecrement: editable && extras.totalOnly > 0
                  ? () => applyExtras(
                        extras.copyWith(totalOnly: extras.totalOnly - 1),
                      )
                  : null,
              onIncrement: editable
                  ? () => applyExtras(
                        extras.copyWith(totalOnly: extras.totalOnly + 1),
                      )
                  : null,
            ),
          ] else if (extras.mode == CricketExtrasMode.breakdown) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MiniExtraCounter(
                  code: 'Wd',
                  value: extras.wides,
                  onMinus: editable && extras.wides > 0
                      ? () => applyExtras(extras.copyWith(wides: extras.wides - 1))
                      : null,
                  onPlus: editable
                      ? () => applyExtras(extras.copyWith(wides: extras.wides + 1))
                      : null,
                ),
                _MiniExtraCounter(
                  code: 'Nb',
                  value: extras.noBalls,
                  onMinus: editable && extras.noBalls > 0
                      ? () => applyExtras(
                            extras.copyWith(noBalls: extras.noBalls - 1),
                          )
                      : null,
                  onPlus: editable
                      ? () => applyExtras(
                            extras.copyWith(noBalls: extras.noBalls + 1),
                          )
                      : null,
                ),
                _MiniExtraCounter(
                  code: 'B',
                  value: extras.byes,
                  onMinus: editable && extras.byes > 0
                      ? () => applyExtras(extras.copyWith(byes: extras.byes - 1))
                      : null,
                  onPlus: editable
                      ? () => applyExtras(extras.copyWith(byes: extras.byes + 1))
                      : null,
                ),
                _MiniExtraCounter(
                  code: 'Lb',
                  value: extras.legByes,
                  onMinus: editable && extras.legByes > 0
                      ? () => applyExtras(
                            extras.copyWith(legByes: extras.legByes - 1),
                          )
                      : null,
                  onPlus: editable
                      ? () => applyExtras(
                            extras.copyWith(legByes: extras.legByes + 1),
                          )
                      : null,
                ),
                _MiniExtraCounter(
                  code: 'Pen',
                  value: extras.penaltyRuns,
                  onMinus: editable && extras.penaltyRuns > 0
                      ? () => applyExtras(
                            extras.copyWith(penaltyRuns: extras.penaltyRuns - 1),
                          )
                      : null,
                  onPlus: editable
                      ? () => applyExtras(
                            extras.copyWith(penaltyRuns: extras.penaltyRuns + 1),
                          )
                      : null,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBattingPlayersSection(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme, {
    required CricketInnings inn,
    required String battingTeam,
    required bool forceExpanded,
    required bool editable,
  }) {
    final showPlayers = forceExpanded || inn.useIndividualBatters;
    final batterSum = inn.batters.fold<int>(0, (s, b) => s + b.runs);

    void updateBatter(int idx, CricketBatterEntry next) {
      final delta = next.runs - inn.batters[idx].runs;
      final list = [...inn.batters];
      list[idx] = next;
      _updateCurrentInnings(
        inn.copyWith(
          batters: list,
          runs: (inn.runs + delta).clamp(0, 9999),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Batting · $battingTeam', style: textTheme.labelLarge),
                    Text(
                      showPlayers
                          ? 'Individual batter runs ($batterSum runs logged)'
                          : 'Team score as a whole (${inn.runs}/${inn.wickets})',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!forceExpanded && editable)
                ChoiceChip(
                  label: Text(showPlayers ? 'Whole team' : 'By player'),
                  selected: showPlayers,
                  onSelected: (_) => _updateCurrentInnings(
                    inn.copyWith(useIndividualBatters: !showPlayers),
                  ),
                ),
            ],
          ),
          if (showPlayers) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            if (inn.batters.isEmpty)
              Text(
                'Add batters below to type individual runs.',
                style:
                    textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              )
            else
              ...inn.batters.asMap().entries.map((e) {
                final idx = e.key;
                final bat = e.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bat.isOut ? '${bat.name} (out)' : bat.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${bat.runs} (${bat.balls}b · ${bat.fours}x4 · ${bat.sixes}x6)',
                              style: VarsityCobaltTypography.monoSm.copyWith(
                                fontSize: 11,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (editable) ...[
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: bat.runs > 0
                              ? () => updateBatter(
                                    idx,
                                    bat.copyWith(runs: bat.runs - 1),
                                  )
                              : null,
                          icon: const Icon(Symbols.remove, size: 16),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => updateBatter(
                            idx,
                            bat.copyWith(
                              runs: bat.runs + 1,
                              balls: bat.balls + 1,
                            ),
                          ),
                          icon: const Icon(Symbols.add, size: 16),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Edit batter details',
                          onPressed: () => _editBatterDialog(
                            context,
                            entry: bat,
                            onSave: (next) => updateBatter(idx, next),
                          ),
                          icon: const Icon(Symbols.edit, size: 16),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            if (editable) ...[
              const SizedBox(height: VarsityCobaltSpacing.gutterXs),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _quickAddBatterCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Add batter name',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  FilledButton.tonal(
                    onPressed: () {
                      final name = _quickAddBatterCtrl.text.trim();
                      if (name.isEmpty) return;
                      _quickAddBatterCtrl.clear();
                      _updateCurrentInnings(
                        inn.copyWith(
                          batters: [...inn.batters, CricketBatterEntry(name: name)],
                        ),
                      );
                    },
                    child: const Text('Add'),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildFieldingPlayersSection(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme, {
    required CricketInnings inn,
    required String bowlingTeam,
    required bool forceExpanded,
    required bool editable,
  }) {
    final showPlayers = forceExpanded || inn.useIndividualBowlers;

    void updateBowler(int idx, CricketBowlerEntry next) {
      final list = [...inn.bowlers];
      list[idx] = next;
      _updateCurrentInnings(inn.copyWith(bowlers: list));
    }

    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Fielding · $bowlingTeam', style: textTheme.labelLarge),
                    Text(
                      showPlayers
                          ? 'Individual bowlers & fielders (${inn.bowlers.length})'
                          : 'Fielding team tracked as a whole',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!forceExpanded && editable)
                ChoiceChip(
                  label: Text(showPlayers ? 'Whole team' : 'By player'),
                  selected: showPlayers,
                  onSelected: (_) => _updateCurrentInnings(
                    inn.copyWith(useIndividualBowlers: !showPlayers),
                  ),
                ),
            ],
          ),
          if (showPlayers) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            if (inn.bowlers.isEmpty)
              Text(
                'Add bowlers/fielders below to log overs, wickets, or catches.',
                style:
                    textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              )
            else
              ...inn.bowlers.asMap().entries.map((e) {
                final idx = e.key;
                final bowl = e.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bowl.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${bowl.oversText}ov · ${bowl.runsConceded}R · ${bowl.wickets}W${bowl.catches > 0 ? ' · ${bowl.catches}C' : ''}',
                              style: VarsityCobaltTypography.monoSm.copyWith(
                                fontSize: 11,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (editable) ...[
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Add wicket',
                          onPressed: () => updateBowler(
                            idx,
                            bowl.copyWith(wickets: bowl.wickets + 1),
                          ),
                          icon: const Icon(Symbols.sports_baseball, size: 16),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Edit bowler stats',
                          onPressed: () => _editBowlerDialog(
                            context,
                            entry: bowl,
                            onSave: (next) => updateBowler(idx, next),
                          ),
                          icon: const Icon(Symbols.edit, size: 16),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            if (editable) ...[
              const SizedBox(height: VarsityCobaltSpacing.gutterXs),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _quickAddBowlerCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Add bowler / fielder name',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  FilledButton.tonal(
                    onPressed: () {
                      final name = _quickAddBowlerCtrl.text.trim();
                      if (name.isEmpty) return;
                      _quickAddBowlerCtrl.clear();
                      _updateCurrentInnings(
                        inn.copyWith(
                          bowlers: [...inn.bowlers, CricketBowlerEntry(name: name)],
                        ),
                      );
                    },
                    child: const Text('Add'),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSuperOverCard(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme, {
    required String team1Name,
    required String team2Name,
    required bool editable,
  }) {
    final so1 = _draft.superOverSide1Runs ?? 0;
    final so2 = _draft.superOverSide2Runs ?? 0;
    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        border: Border.all(color: scheme.tertiary.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Super Over Tiebreaker', style: textTheme.titleSmall),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Row(
            children: [
              Expanded(
                child: _CricketStepperBox(
                  label: team1Name,
                  value: '$so1',
                  onDecrement: editable && so1 > 0
                      ? () => setState(
                            () => _draft = _draft.copyWith(
                              superOverSide1Runs: so1 - 1,
                              superOverSide2Runs: so2,
                            ),
                          )
                      : null,
                  onIncrement: editable
                      ? () => setState(
                            () => _draft = _draft.copyWith(
                              superOverSide1Runs: so1 + 1,
                              superOverSide2Runs: so2,
                            ),
                          )
                      : null,
                ),
              ),
              const SizedBox(width: VarsityCobaltSpacing.gutterSm),
              Expanded(
                child: _CricketStepperBox(
                  label: team2Name,
                  value: '$so2',
                  onDecrement: editable && so2 > 0
                      ? () => setState(
                            () => _draft = _draft.copyWith(
                              superOverSide1Runs: so1,
                              superOverSide2Runs: so2 - 1,
                            ),
                          )
                      : null,
                  onIncrement: editable
                      ? () => setState(
                            () => _draft = _draft.copyWith(
                              superOverSide1Runs: so1,
                              superOverSide2Runs: so2 + 1,
                            ),
                          )
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _launchCoinToss({
    required String team1Name,
    required String team2Name,
    bool persistImmediately = false,
  }) async {
    final res = await showCricketCoinTossDialog(
      context,
      team1Name: team1Name,
      team2Name: team2Name,
      initialDecision: _draft.tossDecision ?? CricketTossDecision.bat,
      confirmLabel: 'Start Play',
      autoFlipOnOpen: true,
    );
    if (res == null || !mounted) return;
    setState(() {
      _draft = _draft.copyWith(
        tossUsed: true,
        pendingToss: false,
        tossWinnerSlot: res.tossWinnerSlot,
        tossDecision: res.decision,
      );
    });
    _setBattingFirstSlot(res.battingFirstSlot);
    if (persistImmediately) {
      try {
        final now = DateTime.now().toUtc();
        final updatedDetails = _draft.copyWith(updatedAt: now);
        final cur = widget.bundle.match;
        await ref.read(matchRepositoryProvider).saveMatchWithDetails(
              match: MatchRecord(
                id: cur.id,
                competitionId: cur.competitionId,
                stage: cur.stage,
                roundNumber: cur.roundNumber,
                matchLabel: cur.matchLabel,
                venueLabel: cur.venueLabel,
                bracketSlot: cur.bracketSlot,
                feederMatch1Id: cur.feederMatch1Id,
                feederMatch2Id: cur.feederMatch2Id,
                status: cur.status,
                scheduledAt: cur.scheduledAt,
                playedAt: cur.playedAt,
                notes: cur.notes,
                version: cur.version,
                createdAt: cur.createdAt,
                updatedAt: now,
              ),
              participants: widget.bundle.participants,
              details: updatedDetails,
              gameModule: const CricketModule(),
              expectedVersion: cur.version,
            );
      } catch (_) {
        // Non-fatal: scorekeeper retains updated toss state in memory until Save Result.
      }
    }
    if (!mounted) return;
    final winnerName = res.tossWinnerSlot == 1 ? team1Name : team2Name;
    final batFirstName = res.battingFirstSlot == 1 ? team1Name : team2Name;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$winnerName won the toss — $batFirstName will bat first.',
          ),
        ),
      );
  }

  Future<int?> _promptIntInput(
    BuildContext context, {
    required String title,
    required int initial,
  }) async {
    final ctrl = TextEditingController(text: '$initial');
    return showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = int.tryParse(ctrl.text.trim());
              if (parsed != null && parsed >= 0) {
                Navigator.of(ctx).pop(parsed);
              }
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  Future<void> _editSingleOverDialog(
    BuildContext context, {
    required int overNumber,
    required CricketOverRecord? existing,
    required ValueChanged<CricketOverRecord> onSave,
  }) async {
    final runsCtrl = TextEditingController(text: '${existing?.runs ?? 0}');
    final wktsCtrl = TextEditingController(text: '${existing?.wickets ?? 0}');
    final ballsCtrl =
        TextEditingController(text: '${existing?.legalBalls ?? 6}');
    final bowlerCtrl = TextEditingController(text: existing?.bowlerName ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Over $overNumber'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: runsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Runs in over',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: wktsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Wickets',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: ballsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Legal balls (0-6)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: bowlerCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Bowler name (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Save Over'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final runs = (int.tryParse(runsCtrl.text.trim()) ?? 0).clamp(0, 999);
      final wkts = (int.tryParse(wktsCtrl.text.trim()) ?? 0).clamp(0, 10);
      final balls = (int.tryParse(ballsCtrl.text.trim()) ?? 6).clamp(0, 6);
      final bowler = bowlerCtrl.text.trim();
      onSave(
        CricketOverRecord(
          overNumber: overNumber,
          runs: runs,
          wickets: wkts,
          legalBalls: balls,
          bowlerName: bowler.isEmpty ? null : bowler,
          balls: existing?.balls ?? const [],
        ),
      );
    }
  }

  Future<void> _editBatterDialog(
    BuildContext context, {
    required CricketBatterEntry entry,
    required ValueChanged<CricketBatterEntry> onSave,
  }) async {
    final runsCtrl = TextEditingController(text: '${entry.runs}');
    final ballsCtrl = TextEditingController(text: '${entry.balls}');
    final foursCtrl = TextEditingController(text: '${entry.fours}');
    final sixesCtrl = TextEditingController(text: '${entry.sixes}');
    var isOut = entry.isOut;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(entry.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: runsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Runs',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: ballsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Balls',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: foursCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '4s',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: sixesCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '6s',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Out'),
                value: isOut,
                onChanged: (v) => setDlg(() => isOut = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      onSave(
        entry.copyWith(
          runs: (int.tryParse(runsCtrl.text.trim()) ?? entry.runs).clamp(0, 999),
          balls: (int.tryParse(ballsCtrl.text.trim()) ?? entry.balls)
              .clamp(0, 999),
          fours: (int.tryParse(foursCtrl.text.trim()) ?? entry.fours)
              .clamp(0, 999),
          sixes: (int.tryParse(sixesCtrl.text.trim()) ?? entry.sixes)
              .clamp(0, 999),
          isOut: isOut,
        ),
      );
    }
  }

  Future<void> _editBowlerDialog(
    BuildContext context, {
    required CricketBowlerEntry entry,
    required ValueChanged<CricketBowlerEntry> onSave,
  }) async {
    final oversCtrl = TextEditingController(text: '${entry.legalBalls ~/ 6}');
    final ballsCtrl = TextEditingController(text: '${entry.legalBalls % 6}');
    final runsCtrl = TextEditingController(text: '${entry.runsConceded}');
    final wktsCtrl = TextEditingController(text: '${entry.wickets}');
    final catchesCtrl = TextEditingController(text: '${entry.catches}');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(entry.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: oversCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Overs',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: ballsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Balls (0-5)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: runsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Runs conceded',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: wktsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Wickets',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: catchesCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Catches / Field dismissals',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final ov = (int.tryParse(oversCtrl.text.trim()) ?? 0).clamp(0, 100);
      final b = (int.tryParse(ballsCtrl.text.trim()) ?? 0).clamp(0, 5);
      onSave(
        entry.copyWith(
          legalBalls: ov * 6 + b,
          runsConceded:
              (int.tryParse(runsCtrl.text.trim()) ?? entry.runsConceded)
                  .clamp(0, 999),
          wickets:
              (int.tryParse(wktsCtrl.text.trim()) ?? entry.wickets).clamp(0, 15),
          catches:
              (int.tryParse(catchesCtrl.text.trim()) ?? entry.catches).clamp(0, 15),
        ),
      );
    }
  }

  Future<void> _saveResult() async {
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _toastMessage = null;
    });

    try {
      final now = DateTime.now().toUtc();
      final nextStatus = _isLive ? MatchStatus.inProgress : MatchStatus.completed;
      const module = CricketModule();

      final updatedMatch = MatchRecord(
        id: widget.bundle.match.id,
        competitionId: widget.bundle.match.competitionId,
        stage: widget.bundle.match.stage,
        roundNumber: widget.bundle.match.roundNumber,
        matchLabel: widget.bundle.match.matchLabel,
        venueLabel: widget.bundle.match.venueLabel,
        bracketSlot: widget.bundle.match.bracketSlot,
        feederMatch1Id: widget.bundle.match.feederMatch1Id,
        feederMatch2Id: widget.bundle.match.feederMatch2Id,
        status: nextStatus,
        scheduledAt: widget.bundle.match.scheduledAt,
        playedAt: nextStatus == MatchStatus.completed
            ? (widget.bundle.match.playedAt ?? now)
            : null,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        version: widget.bundle.match.version,
        createdAt: widget.bundle.match.createdAt,
        updatedAt: now,
      );

      final details = _draft.copyWith(updatedAt: now);
      await ref.read(matchRepositoryProvider).saveMatchWithDetails(
            match: updatedMatch,
            participants: widget.bundle.participants,
            details: details,
            gameModule: module,
            expectedVersion: widget.bundle.match.version,
          );

      widget.onSaved?.call(widget.bundle.match.id);
      if (mounted) {
        setState(() {
          _isEditingCompleted = false;
          _toastMessage = _isLive
              ? 'Live cricket score saved.'
              : (widget.competition.isQuickMatch
                    ? 'Match result saved.'
                    : 'Score saved and NRR table updated.');
        });
      }
    } on DomainValidationException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } on ConcurrencyException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Could not save score: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _confirmReset() async {
    final now = DateTime.now().toUtc();
    setState(() {
      _draft = CricketMatchDetails.empty(
        matchId: widget.bundle.match.id,
        now: now,
        oversLimit: _draft.oversLimit,
        wicketsLimit: _draft.wicketsLimit,
        scoringMode: _draft.scoringMode,
        tossUsed: _draft.tossUsed,
        tossWinnerSlot: _draft.tossWinnerSlot,
        tossDecision: _draft.tossDecision,
        battingFirstSlot: _draft.battingFirstSlot,
      );
      _draft = _hydrateSquadDefaults(_draft);
      _selectedOverNumber = 1;
      _errorMessage = null;
      _toastMessage = null;
    });
  }
}

class _ScoreTeamColumn extends StatelessWidget {
  const _ScoreTeamColumn({
    required this.profile,
    required this.teamName,
    required this.inningBadge,
    required this.scoreText,
    required this.oversText,
    required this.selected,
    required this.onTap,
  });

  final ParticipantProfile? profile;
  final String teamName;
  final String inningBadge;
  final String scoreText;
  final String oversText;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
      child: Container(
        padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterSm),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.25)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
          border: Border.all(
            color: selected ? scheme.primary : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Text(
              inningBadge,
              style: VarsityCobaltTypography.labelSm.copyWith(
                color: scheme.primary,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 4),
            if (profile != null)
              ParticipantAvatar(
                shortCode: profile!.player.shortCode,
                colorKey: profile!.player.badgeColorKey,
                avatarKey: profile!.player.avatarKey,
                size: 32,
              ),
            const SizedBox(height: 4),
            Text(
              teamName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              scoreText,
              style: VarsityCobaltTypography.headlineMd.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              oversText,
              style: VarsityCobaltTypography.monoSm.copyWith(
                color: scheme.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CricketStepperBox extends StatelessWidget {
  const _CricketStepperBox({
    required this.label,
    required this.value,
    this.onDecrement,
    this.onIncrement,
    this.onEditTap,
  });

  final String label;
  final String value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 30,
                  height: 30,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                    onPressed: onDecrement,
                    icon: const Icon(Symbols.remove, size: 16),
                  ),
                ),
                Flexible(
                  child: InkWell(
                    onTap: onEditTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          style: VarsityCobaltTypography.headlineMd.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 30,
                  height: 30,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                    onPressed: onIncrement,
                    icon: const Icon(Symbols.add, size: 16),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineStatStepperRow extends StatelessWidget {
  const _InlineStatStepperRow({
    required this.label,
    required this.value,
    this.onDecrement,
    this.onIncrement,
  });

  final String label;
  final int value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: onDecrement,
          icon: const Icon(Symbols.remove, size: 16),
        ),
        Text('$value', style: VarsityCobaltTypography.monoSm),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: onIncrement,
          icon: const Icon(Symbols.add, size: 16),
        ),
      ],
    );
  }
}

class _MiniExtraCounter extends StatelessWidget {
  const _MiniExtraCounter({
    required this.code,
    required this.value,
    this.onMinus,
    this.onPlus,
  });

  final String code;
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(code, style: VarsityCobaltTypography.labelSm),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
            onPressed: onMinus,
            icon: const Icon(Symbols.remove, size: 14),
          ),
          Text('$value', style: VarsityCobaltTypography.monoSm),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
            onPressed: onPlus,
            icon: const Icon(Symbols.add, size: 14),
          ),
        ],
      ),
    );
  }
}
