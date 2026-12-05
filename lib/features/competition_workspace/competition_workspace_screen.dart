import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/providers.dart';
import '../../domain/games/game_module.dart';
import '../../domain/models/competition.dart';
import '../../domain/models/standings.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
import '../../ui/widgets/confetti_burst.dart';
import '../../ui/widgets/glass_app_bar.dart';
import 'tabs/knockout_bracket_tab.dart';
import 'tabs/overview_tab.dart';
import 'tabs/points_table_tab.dart';
import 'tabs/scorekeeper_tab.dart';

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
  int _previousTab = 0;
  String? _selectedMatchId;
  String? _confettiTriggerKey;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTabIndex.clamp(0, 3);
    _previousTab = _currentTab;
    _selectedMatchId = widget.initialMatchId;
  }

  void _openScorekeeperForMatch(String? matchId) {
    setState(() {
      _previousTab = _currentTab;
      _selectedMatchId = matchId;
      _currentTab = 2; // Matches / Scorekeeper tab
    });
  }

  void _switchTab(int index) {
    final target = index.clamp(0, 3);
    if (target == _currentTab) return;
    setState(() {
      _previousTab = _currentTab;
      _currentTab = target;
    });
  }

  Future<void> _openEditNameDialog(Competition competition) async {
    final controller = TextEditingController(text: competition.name);
    final updatedName = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Edit tournament name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Tournament Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final trimmed = controller.text.trim();
              if (trimmed.isNotEmpty) {
                Navigator.of(dialogCtx).pop(trimmed);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (updatedName != null &&
        updatedName != competition.name &&
        mounted) {
      await ref.read(competitionRepositoryProvider).updateCompetition(
            competition.copyWith(
              name: updatedName,
              updatedAt: DateTime.now().toUtc(),
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Renamed tournament to "$updatedName".')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final compAsync = ref.watch(competitionByIdProvider(widget.competitionId));
    final participantsAsync =
        ref.watch(competitionParticipantsProvider(widget.competitionId));
    final standingsAsync =
        ref.watch(competitionStandingsProvider(widget.competitionId));
    final matchesAsync =
        ref.watch(competitionMatchBundlesProvider(widget.competitionId));

    return compAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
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

        final module =
            ref.read(gameRegistryProvider).requireById(competition.gameId);
        final winner = ref.read(tournamentWinnerServiceProvider).resolveWinner(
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

        final subtitle = switch (_currentTab) {
          0 => 'Football · Overview',
          1 => 'Football · Points Table',
          2 => 'Football · Matches',
          _ => 'Football · Bracket',
        };

        return Stack(
          children: [
            Scaffold(
              extendBody: true,
              appBar: GlassAppBar(
                title: competition.name,
                subtitle: subtitle,
                leading: GlassCircleButton(
                  icon: Symbols.arrow_back,
                  tooltip: 'Back to all sports',
                  onPressed: () => context.pop(),
                ),
                actions: [
                  GlassCircleButton(
                    icon: Symbols.edit,
                    tooltip: 'Edit tournament name',
                    onPressed: () => _openEditNameDialog(competition),
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterXs),
                  GlassCircleButton(
                    icon: Symbols.add,
                    tooltip: 'Log match score',
                    filled: true,
                    onPressed: () =>
                        _openScorekeeperForMatch(_selectedMatchId),
                  ),
                ],
              ),
              body: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final dir = _currentTab >= _previousTab ? 1.0 : -1.0;
                  final slideTween = Tween<Offset>(
                    begin: Offset(0.035 * dir, 0),
                    end: Offset.zero,
                  );
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: slideTween.animate(animation),
                      child: child,
                    ),
                  );
                },
                child: switch (_currentTab) {
                  0 => OverviewTab(
                      key: const ValueKey('overview'),
                      competition: competition,
                      profiles: profiles,
                      standings: standings,
                      matches: matches,
                      winner: winner,
                      onEditName: () => _openEditNameDialog(competition),
                      onViewFullTable: () => _switchTab(1),
                      onViewBracket: () => _switchTab(3),
                      onOpenMatch: _openScorekeeperForMatch,
                    ),
                  1 => PointsTableTab(
                      key: const ValueKey('table'),
                      competition: competition,
                      profiles: profiles,
                      standings: standings,
                    ),
                  2 => ScorekeeperTab(
                      key: const ValueKey('matches'),
                      competition: competition,
                      profiles: profiles,
                      matches: matches,
                      selectedMatchId: _selectedMatchId,
                      onSelectMatch: (id) =>
                          setState(() => _selectedMatchId = id),
                    ),
                  _ => KnockoutBracketTab(
                      key: const ValueKey('bracket'),
                      competition: competition,
                      profiles: profiles,
                      matches: matches,
                      onOpenMatch: _openScorekeeperForMatch,
                    ),
                },
              ),
              bottomNavigationBar: _CompetitionBottomNav(
                currentIndex: _currentTab,
                onSelect: _switchTab,
                scheme: scheme,
              ),
            ),
            Positioned.fill(
              child: ConfettiBurstOverlay(triggerKey: _confettiTriggerKey),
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
    required this.onSelect,
    required this.scheme,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: Symbols.home, label: 'Overview'),
      (icon: Symbols.leaderboard, label: 'Table'),
      (icon: Symbols.scoreboard, label: 'Matches'),
      (icon: Symbols.account_tree, label: 'Bracket'),
    ];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glassColor = isDark
        ? scheme.surfaceContainerHigh.withValues(alpha: 0.72)
        : scheme.surfaceContainerLowest.withValues(alpha: 0.78);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : scheme.outlineVariant.withValues(alpha: 0.75);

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
                color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.10),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: VarsityCobaltSpacing.gutterSm,
                  vertical: VarsityCobaltSpacing.gutterXs,
                ),
                decoration: BoxDecoration(
                  color: glassColor,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: borderColor, width: 1.0),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: Row(
                    children: List.generate(items.length, (idx) {
                    final item = items[idx];
                    final selected = idx == currentIndex;
                    final color =
                        selected ? scheme.primary : scheme.onSurfaceVariant;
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
                                style: VarsityCobaltTypography.labelSm.copyWith(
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
