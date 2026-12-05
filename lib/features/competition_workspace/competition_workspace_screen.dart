import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/providers.dart';
import '../../domain/games/game_module.dart';
import '../../domain/models/standings.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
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
  String? _selectedMatchId;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTabIndex.clamp(0, 3);
    _selectedMatchId = widget.initialMatchId;
  }

  void _openScorekeeperForMatch(String? matchId) {
    setState(() {
      _selectedMatchId = matchId;
      _currentTab = 2; // Matches / Scorekeeper tab
    });
  }

  void _switchTab(int index) {
    setState(() => _currentTab = index.clamp(0, 3));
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

        final subtitle = switch (_currentTab) {
          0 => 'Football · Overview',
          1 => 'Football · Points Table',
          2 => 'Football · Matches',
          _ => 'Football · Bracket',
        };

        return Scaffold(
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
                icon: Symbols.add,
                tooltip: 'Log match score',
                filled: true,
                onPressed: () => _openScorekeeperForMatch(_selectedMatchId),
              ),
            ],
          ),
          body: AnimatedSwitcher(
            duration: VarsityCobaltMotion.surfaceEnter,
            child: switch (_currentTab) {
              0 => OverviewTab(
                  key: const ValueKey('overview'),
                  competition: competition,
                  profiles: profiles,
                  standings: standings,
                  matches: matches,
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
                  onSelectMatch: (id) => setState(() => _selectedMatchId = id),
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

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: VarsityCobaltSpacing.gutterSm,
            vertical: VarsityCobaltSpacing.gutterXs,
          ),
          child: Row(
            children: List.generate(items.length, (idx) {
              final item = items[idx];
              final selected = idx == currentIndex;
              final color =
                  selected ? scheme.primary : scheme.onSurfaceVariant;
              return Expanded(
                child: InkWell(
                  onTap: () => onSelect(idx),
                  borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: VarsityCobaltSpacing.gutterXs,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: VarsityCobaltSpacing.gutterMd,
                            vertical: VarsityCobaltSpacing.gutterXs,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? scheme.surfaceContainerHighest
                                : Colors.transparent,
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
                        Text(
                          item.label,
                          style: VarsityCobaltTypography.labelSm.copyWith(
                            color: color,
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
    );
  }
}
