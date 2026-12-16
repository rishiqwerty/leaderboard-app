import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/providers.dart';
import '../../domain/games/game_module.dart';
import '../../domain/models/competition.dart';
import '../../domain/models/match_record.dart';
import '../../domain/models/standings.dart';
import '../../ui/theme/varsity_cobalt_theme.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
import '../../ui/widgets/confetti_burst.dart';
import '../../ui/widgets/floating_glass_bottom_nav.dart';
import '../../ui/widgets/game_icon.dart';
import '../../ui/widgets/glass_app_bar.dart';
import '../../ui/widgets/sport_action_burst.dart';
import '../../ui/widgets/tournament_logo.dart';
import 'tabs/knockout_bracket_tab.dart';
import 'tabs/overview_tab.dart';
import 'tabs/points_table_tab.dart';
import 'tabs/scorekeeper_tab.dart';
import 'widgets/card_round_sheet.dart';

class CompetitionWorkspaceScreen extends ConsumerStatefulWidget {
  const CompetitionWorkspaceScreen({
    super.key,
    required this.competitionId,
    this.initialTabIndex = 0,
    this.initialMatchId,
  });

  final String competitionId;
  final int initialTabIndex;
  final String? initialMatchId;

  @override
  ConsumerState<CompetitionWorkspaceScreen> createState() =>
      _CompetitionWorkspaceScreenState();
}

class _CompetitionWorkspaceScreenState
    extends ConsumerState<CompetitionWorkspaceScreen> {
  late int _currentTab;
  late final PageController _pageController;
  String? _selectedMatchId;
  String? _confettiTriggerKey;
  int _sportActionSeq = 0;
  SportActionEvent? _sportActionEvent;
  bool _isBracketChartMode = false;
  bool _reconciledByesForComp = false;

  Future<void> _handleLogCardRound({
    required Competition competition,
    required List<ParticipantProfile> profiles,
    required List<StandingRow> standings,
  }) async {
    final saved = await showLogCardRoundSheet(
      context: context,
      ref: ref,
      competition: competition,
      profiles: profiles,
      standings: standings,
    );
    if (saved && mounted) {
      setState(() {
        _sportActionEvent = SportActionEvent(
          id: ++_sportActionSeq,
          kind: SportActionKind.cardDeal,
          label: 'ROUND LOGGED',
          subtitle: 'Points table updated',
        );
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTabIndex.clamp(0, 3);
    _pageController = PageController(initialPage: _currentTab);
    _selectedMatchId = widget.initialMatchId;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openScorekeeperForMatch(String? matchId, {int tabIndex = 2}) {
    setState(() {
      _selectedMatchId = matchId;
      _currentTab = tabIndex;
      _isBracketChartMode = false;
    });
    if (_pageController.hasClients && _pageController.page?.round() != tabIndex) {
      _pageController.animateToPage(
        tabIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _switchTab(int index) {
    final target = index.clamp(0, 3);
    setState(() {
      _currentTab = target;
      if (target != 3) {
        _isBracketChartMode = false;
      }
    });
    if (_pageController.hasClients && _pageController.page?.round() != target) {
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _openLogoPicker(
    Competition competition,
    IconData fallbackIcon,
  ) async {
    final selection = await TournamentLogoPickerSheet.show(
      context,
      tournamentName: competition.name,
      initialLogoKey: competition.logoKey,
      initialCustomLogoPath: competition.customLogoPath,
      fallbackIcon: fallbackIcon,
    );
    if (selection == null || !mounted) return;

    await ref.read(competitionRepositoryProvider).updateCompetition(
          competition.copyWithLogo(
            logoKey: selection.logoKey,
            customLogoPath: selection.customLogoPath,
            clearLogo: selection.isEmpty,
            updatedAt: DateTime.now().toUtc(),
          ),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            selection.isEmpty
                ? 'Reset tournament logo to default.'
                : 'Updated tournament logo.',
          ),
        ),
      );
    }
  }

  Future<void> _openEditNameDialog(
    Competition competition, {
    IconData fallbackIcon = Symbols.emoji_events,
  }) async {
    final controller = TextEditingController(text: competition.name);
    var logoKey = competition.logoKey;
    var customLogoPath = competition.customLogoPath;
    var logoChanged = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: const Text('Edit tournament'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TournamentLogo(
                    logoKey: logoKey,
                    customLogoPath: customLogoPath,
                    fallbackIcon: fallbackIcon,
                    size: 44,
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final selection = await TournamentLogoPickerSheet.show(
                          dialogCtx,
                          tournamentName: controller.text.trim().isEmpty
                              ? competition.name
                              : controller.text.trim(),
                          initialLogoKey: logoKey,
                          initialCustomLogoPath: customLogoPath,
                          fallbackIcon: fallbackIcon,
                        );
                        if (selection != null && dialogCtx.mounted) {
                          setDialogState(() {
                            logoKey = selection.logoKey;
                            customLogoPath = selection.customLogoPath;
                            logoChanged = true;
                          });
                        }
                      },
                      icon: const Icon(Symbols.image, size: 16),
                      label: const Text('Change logo'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
              TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Tournament Name',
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
              onPressed: () {
                final trimmed = controller.text.trim();
                if (trimmed.isNotEmpty) {
                  Navigator.of(dialogCtx).pop(true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    final updatedName = controller.text.trim();
    if (saved == true &&
        mounted &&
        (updatedName != competition.name || logoChanged)) {
      var next = competition.copyWith(
        name: updatedName,
        updatedAt: DateTime.now().toUtc(),
      );
      if (logoChanged) {
        next = next.copyWithLogo(
          logoKey: logoKey,
          customLogoPath: customLogoPath,
          clearLogo: (logoKey == null || logoKey!.isEmpty) &&
              (customLogoPath == null || customLogoPath!.isEmpty),
          updatedAt: DateTime.now().toUtc(),
        );
      }
      await ref.read(competitionRepositoryProvider).updateCompetition(next);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Updated "$updatedName".')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final compAsync = ref.watch(competitionByIdProvider(widget.competitionId));
    final participantsAsync = ref.watch(
      competitionParticipantsProvider(widget.competitionId),
    );
    final standingsAsync = ref.watch(
      competitionStandingsProvider(widget.competitionId),
    );
    final matchesAsync = ref.watch(
      competitionMatchBundlesProvider(widget.competitionId),
    );

    return compAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, _) => Scaffold(
        appBar: GlassAppBar(
          title: 'Competition',
          subtitle: 'Error',
          leading: GlassCircleButton(
            icon: Symbols.arrow_back,
            tooltip: 'Back',
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(child: Text('Could not load competition: $err')),
      ),
      data: (competition) {
        if (competition == null) {
          return Scaffold(
            appBar: GlassAppBar(
              title: 'Not found',
              subtitle: 'Competition unavailable',
              leading: GlassCircleButton(
                icon: Symbols.arrow_back,
                tooltip: 'Back',
                onPressed: () => context.pop(),
              ),
            ),
            body: const Center(child: Text('Competition no longer exists.')),
          );
        }

        final profiles =
            participantsAsync.asData?.value ?? const <ParticipantProfile>[];
        final standings = standingsAsync.asData?.value ?? const <StandingRow>[];
        final matches =
            matchesAsync.asData?.value ?? const <MatchWithDetails<dynamic>>[];

        final module = ref
            .read(gameRegistryProvider)
            .requireById(competition.gameId);

        if (!_reconciledByesForComp &&
            competition.format.hasKnockoutBracket &&
            matches.isNotEmpty) {
          final byeFeederIds = {
            for (final m in matches)
              if (m.match.status == MatchStatus.cancelled &&
                  m.match.notes == 'Bye' &&
                  m.participants.length == 1)
                m.match.id: m.participants.single.competitionParticipantId,
          };
          if (byeFeederIds.isNotEmpty) {
            final needsByeRepair = matches.any((m) {
              final f1 = m.match.feederMatch1Id;
              final f2 = m.match.feederMatch2Id;
              final exp1 = f1 != null ? byeFeederIds[f1] : null;
              final exp2 = f2 != null ? byeFeederIds[f2] : null;
              final cur1 = m.participants
                  .where((p) => p.slot == 1)
                  .firstOrNull
                  ?.competitionParticipantId;
              final cur2 = m.participants
                  .where((p) => p.slot == 2)
                  .firstOrNull
                  ?.competitionParticipantId;
              return (exp1 != null && cur1 != exp1) ||
                  (exp2 != null && cur2 != exp2);
            });
            if (needsByeRepair) {
              _reconciledByesForComp = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  ref.read(matchRepositoryProvider).rebuildCompetitionStandings(
                        competitionId: competition.id,
                        gameModule: module,
                      );
                }
              });
            }
          }
        }
        final winner = ref
            .read(tournamentWinnerServiceProvider)
            .resolveWinner(
              competition: competition,
              profiles: profiles,
              standings: standings,
              matches: matches,
              gameModule: module,
            );

        // Trigger celebratory confetti once when entering or completing a tournament with a winner.
        if (winner != null) {
          final triggerId =
              '${competition.id}_${winner.profile.participant.id}';
          if (_confettiTriggerKey != triggerId) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() => _confettiTriggerKey = triggerId);
              }
            });
          }
        }

        final sportName = module.displayTitleFor(competition);
        final sportIcon = iconForGameKey(module.definition.iconKey);
        final isTableOnly = competition.isPointsTableOnly;
        final isQuickMatch = competition.isQuickMatch;
        final twoTabOnly = isTableOnly || isQuickMatch;
        final safeTabIndex = twoTabOnly ? _currentTab.clamp(0, 1) : _currentTab;
        final subtitle = switch (safeTabIndex) {
          0 => '$sportName · Overview',
          1 => isQuickMatch
              ? '$sportName · Scorecard'
              : '$sportName · Points Table',
          2 => '$sportName · Matches',
          _ => '$sportName · Bracket',
        };

        return Stack(
          children: [
            Scaffold(
              extendBody: true,
              extendBodyBehindAppBar: true,
              appBar: GlassAppBar(
                title: competition.name,
                subtitle: subtitle,
                leading: GlassCircleButton(
                  icon: Symbols.arrow_back,
                  tooltip: 'Back to all sports',
                  onPressed: () => context.pop(),
                ),
                titleLeading: competition.hasLogo
                    ? Tooltip(
                        message: 'Change tournament logo',
                        child: InkWell(
                          onTap: () => _openLogoPicker(competition, sportIcon),
                          borderRadius:
                              BorderRadius.circular(VarsityCobaltRadii.sm),
                          child: TournamentLogo(
                            logoKey: competition.logoKey,
                            customLogoPath: competition.customLogoPath,
                            fallbackIcon: sportIcon,
                            size: 32,
                          ),
                        ),
                      )
                    : null,
                actions: [
                  GlassCircleButton(
                    icon: Symbols.edit,
                    tooltip: 'Edit tournament name',
                    onPressed: () => _openEditNameDialog(
                      competition,
                      fallbackIcon: sportIcon,
                    ),
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterXs),
                  GlassCircleButton(
                    icon: Symbols.add,
                    tooltip: isTableOnly ? 'Log round scores' : 'Log match score',
                    filled: true,
                    onPressed: () {
                      if (isTableOnly) {
                        _handleLogCardRound(
                          competition: competition,
                          profiles: profiles,
                          standings: standings,
                        );
                      } else {
                        _openScorekeeperForMatch(
                          _selectedMatchId,
                          tabIndex: isQuickMatch ? 1 : 2,
                        );
                      }
                    },
                  ),
                ],
              ),
              body: SoftHeaderScrollBlend(
                topBarBottomPx:
                    MediaQuery.paddingOf(context).top + GlassAppBar.barHeight,
                child: PageView(
                  controller: _pageController,
                  physics: (_currentTab == 3 && _isBracketChartMode)
                      ? const NeverScrollableScrollPhysics()
                      : const BouncingScrollPhysics(),
                  onPageChanged: (idx) {
                    if (_currentTab != idx) {
                      setState(() {
                        _currentTab = idx;
                        if (idx != 3) {
                          _isBracketChartMode = false;
                        }
                      });
                    }
                  },
                children: [
                  OverviewTab(
                    key: const ValueKey('overview'),
                    competition: competition,
                    gameTitle: sportName,
                    profiles: profiles,
                    standings: standings,
                    matches: matches,
                    winner: winner,
                    onEditName: () => _openEditNameDialog(
                      competition,
                      fallbackIcon: sportIcon,
                    ),
                    onViewFullTable: () => _switchTab(isQuickMatch ? 0 : 1),
                    onViewBracket: () => _switchTab(3),
                    onOpenMatch: (id) => _openScorekeeperForMatch(
                      id,
                      tabIndex: isQuickMatch ? 1 : 2,
                    ),
                    onLogRoundScores: isTableOnly
                        ? () => _handleLogCardRound(
                              competition: competition,
                              profiles: profiles,
                              standings: standings,
                            )
                        : null,
                    onToggleFinishTable: isTableOnly
                        ? () => toggleFinishPointsTable(
                              context: context,
                              ref: ref,
                              competition: competition,
                            )
                        : null,
                  ),
                  if (isQuickMatch)
                    ScorekeeperTab(
                      key: const ValueKey('matches'),
                      competition: competition,
                      profiles: profiles,
                      matches: matches,
                      selectedMatchId: _selectedMatchId,
                      onSelectMatch: (id) =>
                          setState(() => _selectedMatchId = id),
                    )
                  else ...[
                    PointsTableTab(
                      key: const ValueKey('table'),
                      competition: competition,
                      profiles: profiles,
                      standings: standings,
                    ),
                    if (!isTableOnly) ...[
                      ScorekeeperTab(
                        key: const ValueKey('matches'),
                        competition: competition,
                        profiles: profiles,
                        matches: matches,
                        selectedMatchId: _selectedMatchId,
                        onSelectMatch: (id) =>
                            setState(() => _selectedMatchId = id),
                      ),
                      KnockoutBracketTab(
                        key: const ValueKey('bracket'),
                        competition: competition,
                        profiles: profiles,
                        matches: matches,
                        onOpenMatch: (id) => _openScorekeeperForMatch(id),
                        onChartModeChanged: (isChart) {
                          if (_isBracketChartMode != isChart) {
                            setState(() => _isBracketChartMode = isChart);
                          }
                        },
                      ),
                    ],
                  ],
                ],
                ),
              ),
              bottomNavigationBar: FloatingGlassBottomNav(
                currentIndex: safeTabIndex,
                onSelect: _switchTab,
                items: isQuickMatch
                    ? const [
                        FloatingGlassBottomNavItem(
                          icon: Symbols.home,
                          label: 'Overview',
                        ),
                        FloatingGlassBottomNavItem(
                          icon: Symbols.sports_cricket,
                          label: 'Scorecard',
                        ),
                      ]
                    : (isTableOnly
                          ? const [
                              FloatingGlassBottomNavItem(
                                icon: Symbols.home,
                                label: 'Overview',
                              ),
                              FloatingGlassBottomNavItem(
                                icon: Symbols.leaderboard,
                                label: 'Points Table',
                              ),
                            ]
                          : const [
                              FloatingGlassBottomNavItem(
                                icon: Symbols.home,
                                label: 'Overview',
                              ),
                              FloatingGlassBottomNavItem(
                                icon: Symbols.leaderboard,
                                label: 'Table',
                              ),
                              FloatingGlassBottomNavItem(
                                icon: Symbols.scoreboard,
                                label: 'Matches',
                              ),
                              FloatingGlassBottomNavItem(
                                icon: Symbols.account_tree,
                                label: 'Bracket',
                              ),
                            ]),
              ),
            ),
            Positioned.fill(
              child: ConfettiBurstOverlay(
                triggerKey: _confettiTriggerKey,
                style: AppAppearanceExtension.of(context).confettiStyle,
              ),
            ),
            Positioned.fill(
              child: SportActionBurstOverlay(event: _sportActionEvent),
            ),
          ],
        );
      },
    );
  }
}
