import 'dart:ui';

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
import '../../ui/widgets/game_icon.dart';
import '../../ui/widgets/glass_app_bar.dart';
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
  bool _isBracketChartMode = false;
  bool _reconciledByesForComp = false;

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
    final scheme = Theme.of(context).colorScheme;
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
                        showLogCardRoundSheet(
                          context: context,
                          ref: ref,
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
                        ? () => showLogCardRoundSheet(
                              context: context,
                              ref: ref,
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
              bottomNavigationBar: _CompetitionBottomNav(
                currentIndex: safeTabIndex,
                pointsTableOnly: isTableOnly,
                quickMatchMode: isQuickMatch,
                onSelect: _switchTab,
                scheme: scheme,
              ),
            ),
            Positioned.fill(
              child: ConfettiBurstOverlay(
                triggerKey: _confettiTriggerKey,
                style: AppAppearanceExtension.of(context).confettiStyle,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CompetitionBottomNav extends StatelessWidget {
  const _CompetitionBottomNav({
    required this.currentIndex,
    this.pointsTableOnly = false,
    this.quickMatchMode = false,
    required this.onSelect,
    required this.scheme,
  });

  final int currentIndex;
  final bool pointsTableOnly;
  final bool quickMatchMode;
  final ValueChanged<int> onSelect;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final items = quickMatchMode
        ? const [
            (icon: Symbols.home, label: 'Overview'),
            (icon: Symbols.sports_cricket, label: 'Scorecard'),
          ]
        : (pointsTableOnly
              ? const [
                  (icon: Symbols.home, label: 'Overview'),
                  (icon: Symbols.leaderboard, label: 'Points Table'),
                ]
              : const [
                  (icon: Symbols.home, label: 'Overview'),
                  (icon: Symbols.leaderboard, label: 'Table'),
                  (icon: Symbols.scoreboard, label: 'Matches'),
                  (icon: Symbols.account_tree, label: 'Bracket'),
                ]);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appearance = AppAppearanceExtension.of(context);
    final sigma = appearance.blurSigma;
    final glassAlpha = appearance.floatingGlassOpacity(isDark: isDark);
    final softEdge = appearance.useSoftBlurEdge;
    final glassBase =
        isDark ? scheme.surfaceContainerHigh : scheme.surfaceContainerLowest;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.18)
        : scheme.outlineVariant.withValues(alpha: 0.82);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          VarsityCobaltSpacing.pageMargin,
          0,
          VarsityCobaltSpacing.pageMargin,
          VarsityCobaltSpacing.gutterMd,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: softEdge
                      ? (isDark ? 0.45 : 0.14)
                      : (isDark ? 0.30 : 0.08),
                ),
                blurRadius: softEdge ? 26 : 16,
                spreadRadius: softEdge ? 1 : 0,
                offset: const Offset(0, 8),
              ),
              if (softEdge)
                BoxShadow(
                  color: scheme.primary.withValues(alpha: isDark ? 0.14 : 0.08),
                  blurRadius: 20,
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: VarsityCobaltSpacing.gutterSm,
                  vertical: VarsityCobaltSpacing.gutterXs,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      (Color.lerp(
                                glassBase,
                                Colors.white,
                                isDark ? 0.14 : 0.45,
                              ) ??
                              glassBase)
                          .withValues(alpha: (glassAlpha + 0.08).clamp(0.22, 0.98)),
                      glassBase.withValues(
                        alpha: (glassAlpha * 0.88).clamp(0.18, 0.96),
                      ),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: softEdge
                      ? null
                      : Border.all(color: borderColor, width: 1.0),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: Row(
                    children: List.generate(items.length, (idx) {
                      final item = items[idx];
                      final selected = idx == currentIndex;
                      final color = selected
                          ? scheme.primary
                          : scheme.onSurfaceVariant;
                      final pillColor = selected
                          ? scheme.primary.withValues(
                              alpha: isDark ? 0.24 : 0.12,
                            )
                          : Colors.transparent;
                      return Expanded(
                        child: InkWell(
                          onTap: () => onSelect(idx),
                          borderRadius: BorderRadius.circular(22),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: VarsityCobaltSpacing.gutterXs,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedContainer(
                                  duration: VarsityCobaltMotion.surfaceEnter,
                                  curve: Curves.easeOutCubic,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: VarsityCobaltSpacing.gutterMd,
                                    vertical: VarsityCobaltSpacing.gutterXs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: pillColor,
                                    borderRadius: BorderRadius.circular(
                                      VarsityCobaltRadii.full,
                                    ),
                                  ),
                                  child: Icon(
                                    item.icon,
                                    size: 20,
                                    fill: selected ? 1 : 0,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                AnimatedDefaultTextStyle(
                                  duration: VarsityCobaltMotion.surfaceEnter,
                                  style: VarsityCobaltTypography.labelSm
                                      .copyWith(
                                        color: color,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
