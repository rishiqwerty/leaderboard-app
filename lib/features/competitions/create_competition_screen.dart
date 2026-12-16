import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../domain/models/competition.dart';
import '../../domain/models/football_events.dart';
import '../../domain/models/game_definition.dart';
import '../../domain/models/player.dart';
import '../../domain/models/validation_result.dart';
import '../../domain/services/schedule_generator.dart';
import '../../games/cricket/cricket_models.dart';
import '../../games/cricket/cricket_module.dart';
import '../../games/football/football_models.dart';
import '../../games/football/football_module.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
import '../../ui/widgets/game_icon.dart';
import '../../ui/widgets/glass_app_bar.dart';
import '../../ui/widgets/participant_avatar.dart';
import '../../ui/widgets/surface_card.dart';
import '../../ui/widgets/tournament_logo.dart';

class _DraftSquadMember {
  const _DraftSquadMember({required this.player, required this.isNewPlayer});

  final Player player;
  final bool isNewPlayer;
}

class _DraftParticipant {
  _DraftParticipant({
    required this.player,
    required this.isNewPlayer,
    this.displayAlias,
    this.groupLabel = 'A',
    List<_DraftSquadMember>? squadMembers,
  }) : squadMembers = squadMembers ?? [];

  Player player;
  bool isNewPlayer;
  String? displayAlias;
  String groupLabel;
  List<_DraftSquadMember> squadMembers;

  String get entryTitle =>
      squadMembers.isNotEmpty ? (displayAlias ?? player.displayName) : player.displayName;
}

class CreateCompetitionScreen extends ConsumerStatefulWidget {
  const CreateCompetitionScreen({
    super.key,
    this.initialGameId,
    this.initialQuickMatch = false,
  });

  final String? initialGameId;
  final bool initialQuickMatch;

  @override
  ConsumerState<CreateCompetitionScreen> createState() =>
      _CreateCompetitionScreenState();
}

class _CreateCompetitionScreenState
    extends ConsumerState<CreateCompetitionScreen> {
  final _nameCtrl = TextEditingController();
  final _customGameCtrl = TextEditingController();
  final _inlinePlayerCtrl = TextEditingController();
  final _inlineAliasCtrl = TextEditingController();
  final _teamNameCtrl = TextEditingController();
  final _winPtsCtrl = TextEditingController(text: '3');
  final _drawPtsCtrl = TextEditingController(text: '1');
  final _lossPtsCtrl = TextEditingController(text: '0');
  final _cutoffCtrl = TextEditingController(text: '4');
  final _scrollCtrl = ScrollController();

  String _selectedGameId = FootballModule.gameSlug;
  String _customScoreUnit = 'Points';
  CompetitionFormat _format = CompetitionFormat.league;
  bool _cricketQuickMatch = false;
  int? _cricketOversLimit = 10;
  int _cricketWicketsLimit = 10;
  CricketScoringMode _cricketScoringMode = CricketScoringMode.simple;
  bool _cricketTossUsed = false;
  int _cricketBattingFirstSlot = 1;
  final _cricketCustomOversCtrl = TextEditingController();
  KnockoutNineStrategy _nineStrategy = KnockoutNineStrategy.playInForEighth;
  String? _playInPlayer1Id;
  String? _playInPlayer2Id;
  String? _extraPlayerId;
  String? _directByePlayerId;
  bool _hasConfirmedOddChoice = false;
  int? _scoreLockHours = 12;
  int _groupsKoCutoff = 4;
  bool _lowestScoreWins = false;
  String? _selectedLogoKey;
  String? _customLogoPath;
  BadgeColorKey _inlineColor = BadgeColorKey.primary;
  final List<_DraftParticipant> _participants = [];
  final List<_DraftSquadMember> _draftSquad = [];
  bool _isSaving = false;
  String? _errorMessage;
  String? _nameError;
  String? _winPtsError;
  String? _drawPtsError;
  String? _lossPtsError;
  String? _cutoffError;
  String? _inlinePlayerError;
  String? _teamNameError;
  String? _squadError;
  String? _participantsError;

  bool get _isCricket => _selectedGameId == CricketModule.gameSlug;

  bool get _isCricketQuickMatch => _isCricket && _cricketQuickMatch;

  bool get _isTeamSport =>
      _selectedGameId == FootballTeamModule.gameSlug || _isCricket;

  bool get _isPointsTableOnly => _selectedGameId == CardGameModule.gameSlug;

  String get _entrantNounSingular => switch (_selectedGameId) {
        FootballTeamModule.gameSlug || CricketModule.gameSlug => 'team',
        TekkenModule.gameSlug => 'fighter',
        WweModule.gameSlug => 'wrestler',
        _ => 'player',
      };

  String get _entrantNounPlural => '${_entrantNounSingular}s';

  String get _entrantNounCap =>
      '${_entrantNounSingular[0].toUpperCase()}${_entrantNounSingular.substring(1)}';

  bool get _supportsCustomTitleAndUnit =>
      _selectedGameId == Custom1v1Module.gameSlug ||
      _selectedGameId == CardGameModule.gameSlug;

  String get _scoreUnitLower => switch (_selectedGameId) {
        Custom1v1Module.gameSlug ||
        CardGameModule.gameSlug => _customScoreUnit.toLowerCase(),
        TekkenModule.gameSlug => 'rounds',
        WweModule.gameSlug => 'points',
        _ => 'goals',
      };

  String get _aliasFieldLabel => switch (_selectedGameId) {
        TekkenModule.gameSlug => 'Fighter / Character label (optional)',
        WweModule.gameSlug => 'Superstar / Faction label (optional)',
        CardGameModule.gameSlug => 'Deck / Table label (optional)',
        Custom1v1Module.gameSlug => 'Team / Character label (optional)',
        _ => 'Club / Team label (optional)',
      };

  String get _aliasFieldHint => switch (_selectedGameId) {
        TekkenModule.gameSlug => 'e.g. Fighter A / Style',
        WweModule.gameSlug => 'e.g. Wrestler A / Team',
        CardGameModule.gameSlug => 'e.g. Seat 1 / Control Deck',
        Custom1v1Module.gameSlug => 'e.g. Team Red / Character',
        _ => 'e.g. Northside Club',
      };

  @override
  void initState() {
    super.initState();
    if (widget.initialGameId != null) {
      _selectedGameId = widget.initialGameId!;
    }
    _cricketQuickMatch = _isCricket && widget.initialQuickMatch;
    if (_isCricket) {
      _winPtsCtrl.text = '2';
      _drawPtsCtrl.text = '1';
      _lossPtsCtrl.text = '0';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _customGameCtrl.dispose();
    _inlinePlayerCtrl.dispose();
    _inlineAliasCtrl.dispose();
    _teamNameCtrl.dispose();
    _winPtsCtrl.dispose();
    _drawPtsCtrl.dispose();
    _lossPtsCtrl.dispose();
    _cutoffCtrl.dispose();
    _cricketCustomOversCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String labelText,
    String? hintText,
    String? errorText,
    bool isDense = true,
    Widget? prefixIcon,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      isDense: isDense,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: scheme.surfaceContainerLow.withValues(
        alpha: isDark ? 0.55 : 0.65,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.75),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
    );
  }

  Future<void> _pickLogo(BuildContext context) async {
    final selection = await TournamentLogoPickerSheet.show(
      context,
      tournamentName: _nameCtrl.text.trim().isEmpty
          ? 'New tournament'
          : _nameCtrl.text.trim(),
      initialLogoKey: _selectedLogoKey,
      initialCustomLogoPath: _customLogoPath,
      fallbackIcon: Symbols.emoji_events,
    );
    if (selection != null && mounted) {
      setState(() {
        _selectedLogoKey = selection.logoKey;
        _customLogoPath = selection.customLogoPath;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gamesAsync = ref.watch(gamesCatalogueProvider);
    final existingPlayersAsync = ref.watch(activePlayersProvider);
    final formatSummary = _isCricketQuickMatch
        ? (_cricketOversLimit == null
              ? 'Unlimited overs'
              : '$_cricketOversLimit ov Quick Match')
        : (_isPointsTableOnly ? 'Points Table' : _format.label);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: _isCricketQuickMatch
            ? 'New cricket match'
            : 'Create tournament',
        subtitle: _isCricketQuickMatch
            ? 'Overs, toss & teams'
            : 'Format, rules & players',
        leading: GlassCircleButton(
          icon: Symbols.arrow_back,
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
      ),
      body: SoftHeaderScrollBlend(
        topBarBottomPx:
            MediaQuery.paddingOf(context).top + GlassAppBar.barHeight,
        child: ListView(
          controller: _scrollCtrl,
          padding: EdgeInsets.fromLTRB(
            VarsityCobaltSpacing.pageMargin,
            GlassAppBar.screenTopPadding(context),
            VarsityCobaltSpacing.pageMargin,
            VarsityCobaltSpacing.gutterXl,
          ),
          children: [
            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(
                    VarsityCobaltRadii.standard,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Symbols.error_outline,
                      size: 18,
                      color: scheme.onErrorContainer,
                    ),
                    const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onErrorContainer,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            ],

            // 1. Sport & Identity Card
            _CreateSectionCard(
              title: 'SPORT & IDENTITY',
              trailing: _isCricketQuickMatch ? 'Quick match' : 'Required',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  gamesAsync.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (e, _) => Text('Error loading games: $e'),
                    data: (games) {
                      final activeGames =
                          games.where((g) => g.isActive).toList();
                      return DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue:
                            activeGames.any((g) => g.id == _selectedGameId)
                                ? _selectedGameId
                                : activeGames.firstOrNull?.id,
                        decoration: _inputDecoration(
                          context,
                          labelText: 'Game / Sport',
                        ),
                        items: activeGames
                            .map(
                              (g) => DropdownMenuItem(
                                value: g.id,
                                child: Row(
                                  children: [
                                    Icon(
                                      iconForGameKey(g.iconKey),
                                      size: 18,
                                      color: scheme.primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        g.id == FootballTeamModule.gameSlug
                                            ? 'Football (Team Squads)'
                                            : g.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null && value != _selectedGameId) {
                            final wasTeam = _isTeamSport;
                            final willBeTeam =
                                value == FootballTeamModule.gameSlug ||
                                value == CricketModule.gameSlug;
                            setState(() {
                              _selectedGameId = value;
                              if (value != CricketModule.gameSlug) {
                                _cricketQuickMatch = false;
                              } else {
                                if (_winPtsCtrl.text.trim() == '3') {
                                  _winPtsCtrl.text = '2';
                                }
                              }
                              if (value == CardGameModule.gameSlug) {
                                _format = CompetitionFormat.league;
                                _hasConfirmedOddChoice = false;
                              }
                              if (wasTeam != willBeTeam) {
                                _participants.clear();
                                _draftSquad.clear();
                                _playInPlayer1Id = null;
                                _playInPlayer2Id = null;
                                _extraPlayerId = null;
                                _directByePlayerId = null;
                                _hasConfirmedOddChoice = false;
                                _participantsError = null;
                                _teamNameError = null;
                                _squadError = null;
                                _inlinePlayerError = null;
                              }
                            });
                          }
                        },
                      );
                    },
                  ),
                  if (_isCricket) ...[
                    const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                    Text(
                      'Play mode',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          icon: Icon(Symbols.sports_cricket, size: 18),
                          label: Text('Quick Match'),
                        ),
                        ButtonSegment(
                          value: false,
                          icon: Icon(Symbols.emoji_events, size: 18),
                          label: Text('Tournament'),
                        ),
                      ],
                      selected: {_cricketQuickMatch},
                      onSelectionChanged: (sel) {
                        setState(() {
                          _cricketQuickMatch = sel.first;
                          _hasConfirmedOddChoice = false;
                          _participantsError = null;
                        });
                      },
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                    Text(
                      _cricketQuickMatch
                          ? 'Single head-to-head match with overs, optional toss & scorecard.'
                          : 'Full league, groups + knockout, or bracket tournament with NRR table.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                  if (_supportsCustomTitleAndUnit) ...[
                    const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                    TextField(
                      controller: _customGameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: _inputDecoration(
                        context,
                        labelText: _selectedGameId == CardGameModule.gameSlug
                            ? 'Card Game Title (optional)'
                            : 'Game Title (optional)',
                        hintText: _selectedGameId == CardGameModule.gameSlug
                            ? 'e.g. Poker, Rummy, UNO, Callbreak, TCG'
                            : 'e.g. Table Tennis, Boxing, Console Football',
                      ),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                    Text(
                      'Score unit',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                    Wrap(
                      spacing: VarsityCobaltSpacing.gutterSm,
                      runSpacing: VarsityCobaltSpacing.gutterXs,
                      children:
                          (_selectedGameId == CardGameModule.gameSlug
                                  ? const [
                                      'Points',
                                      'Hands',
                                      'Rounds',
                                      'Wins',
                                      'Sets',
                                    ]
                                  : const [
                                      'Points',
                                      'Goals',
                                      'Rounds',
                                      'Hands',
                                      'Sets',
                                    ])
                              .map((unit) {
                                return ChoiceChip(
                                  label: Text(unit),
                                  selected: _customScoreUnit == unit,
                                  onSelected: (_) =>
                                      setState(() => _customScoreUnit = unit),
                                );
                              })
                              .toList(),
                    ),
                  ],
                  const SizedBox(height: VarsityCobaltSpacing.gutterSm),

                  // Tournament Logo + Name Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Tooltip(
                        message: 'Choose tournament logo',
                        child: InkWell(
                          onTap: () => _pickLogo(context),
                          borderRadius: BorderRadius.circular(
                            VarsityCobaltRadii.md,
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              TournamentLogo(
                                logoKey: _selectedLogoKey,
                                customLogoPath: _customLogoPath,
                                fallbackIcon: Symbols.emoji_events,
                                size: 46,
                              ),
                              Positioned(
                                right: -4,
                                bottom: -4,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerLowest,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: scheme.outlineVariant,
                                    ),
                                  ),
                                  child: Icon(
                                    Symbols.add_photo_alternate,
                                    size: 12,
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                      Expanded(
                        child: TextField(
                          controller: _nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          onChanged: (_) {
                            setState(() {
                              _nameError = null;
                              _errorMessage = null;
                            });
                          },
                          decoration: _inputDecoration(
                            context,
                            labelText: _isCricketQuickMatch
                                ? 'Match Title'
                                : 'Tournament Name',
                            hintText: _isCricketQuickMatch
                                ? 'e.g. Sunday Turf T10'
                                : (_isCricket
                                      ? 'e.g. Monsoon Box Cricket Cup'
                                      : 'e.g. Weekend Champions Cup'),
                            errorText: _nameError,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),

            if (_isCricket) ...[
              _buildCricketOptionsCard(context, scheme),
              const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            ],

            // 2. Format, Scoring Rules & Lock Card
            if (!_isCricketQuickMatch) ...[
              _CreateSectionCard(
                title: _isPointsTableOnly ? 'WIN RULE & LOCK' : 'FORMAT & SCORING',
                trailing: formatSummary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_isPointsTableOnly) ...[
                      Container(
                        padding: const EdgeInsets.all(
                          VarsityCobaltSpacing.gutterMd,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(
                            VarsityCobaltRadii.md,
                          ),
                          border: Border.all(
                            color: scheme.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Symbols.leaderboard,
                              size: 20,
                              color: scheme.primary,
                            ),
                            const SizedBox(
                              width: VarsityCobaltSpacing.gutterSm,
                            ),
                            Expanded(
                              child: Text(
                                'Points Table Mode · Log points round by round for everyone at the table (no 1v1 fixtures or knockout).',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurface),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                      Text(
                        'Win rule',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                      Wrap(
                        spacing: VarsityCobaltSpacing.gutterSm,
                        runSpacing: VarsityCobaltSpacing.gutterXs,
                        children: [
                          ChoiceChip(
                            label: const Text('Highest score wins'),
                            selected: !_lowestScoreWins,
                            onSelected: (_) =>
                                setState(() => _lowestScoreWins = false),
                          ),
                          ChoiceChip(
                            label: const Text(
                              'Lowest score wins (e.g. Rummy)',
                            ),
                            selected: _lowestScoreWins,
                            onSelected: (_) =>
                                setState(() => _lowestScoreWins = true),
                          ),
                        ],
                      ),
                    ] else ...[
                      Text(
                        'Competition format',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      SegmentedButton<CompetitionFormat>(
                        style: SegmentedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        segments: CompetitionFormat.values
                            .map(
                              (f) => ButtonSegment(
                                value: f,
                                label: Text(switch (f) {
                                  CompetitionFormat.league => 'League',
                                  CompetitionFormat.groupsKnockout =>
                                    'Groups + KO',
                                  CompetitionFormat.knockout => 'Knockout',
                                }),
                              ),
                            )
                            .toList(),
                        selected: {_format},
                        onSelectionChanged: (sel) {
                          setState(() {
                            _format = sel.first;
                            _hasConfirmedOddChoice = false;
                          });
                        },
                      ),
                      if (_format == CompetitionFormat.knockout &&
                          _isNonPowerOfTwo(_participants.length)) ...[
                        const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                        _buildOddKnockoutCard(context),
                      ],
                    ],

                    if (!_isPointsTableOnly && _format.hasStandingsTable) ...[
                      const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                      Divider(
                        height: 1,
                        color: scheme.outlineVariant.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                      Text(
                        'Points & table rules',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _winPtsCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) {
                                if (_winPtsError != null) {
                                  setState(() => _winPtsError = null);
                                }
                              },
                              decoration: _inputDecoration(
                                context,
                                labelText: 'Win pts',
                                errorText: _winPtsError,
                              ),
                            ),
                          ),
                          const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                          Expanded(
                            child: TextField(
                              controller: _drawPtsCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) {
                                if (_drawPtsError != null) {
                                  setState(() => _drawPtsError = null);
                                }
                              },
                              decoration: _inputDecoration(
                                context,
                                labelText: _isCricket ? 'Tie pts' : 'Draw pts',
                                errorText: _drawPtsError,
                              ),
                            ),
                          ),
                          const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                          Expanded(
                            child: TextField(
                              controller: _lossPtsCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) {
                                if (_lossPtsError != null) {
                                  setState(() => _lossPtsError = null);
                                }
                              },
                              decoration: _inputDecoration(
                                context,
                                labelText: 'Loss pts',
                                errorText: _lossPtsError,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                      if (_format == CompetitionFormat.groupsKnockout) ...[
                        Text(
                          'Knockout round after groups',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                        Text(
                          _participants.length >= 8
                              ? 'Choose how far back the knockout bracket starts after group play.'
                              : 'Final or Semi-Finals available now. Add 8+ $_entrantNounPlural to unlock Quarter-Finals (${_participants.length}/8).',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                        Wrap(
                          spacing: VarsityCobaltSpacing.gutterSm,
                          runSpacing: VarsityCobaltSpacing.gutterXs,
                          children: [
                            ChoiceChip(
                              label: const Text('Final only (Top 2)'),
                              selected: _groupsKoCutoff == 2,
                              onSelected: (_) =>
                                  setState(() => _groupsKoCutoff = 2),
                            ),
                            ChoiceChip(
                              label: const Text('Semi-Finals (Top 4)'),
                              selected:
                                  _groupsKoCutoff == 4 ||
                                  (_groupsKoCutoff == 8 &&
                                      _participants.length < 8),
                              onSelected: (_) =>
                                  setState(() => _groupsKoCutoff = 4),
                            ),
                            ChoiceChip(
                              label: Text(
                                _participants.length >= 8
                                    ? 'Quarter-Finals (Top 8)'
                                    : 'Quarter-Finals (8+)',
                              ),
                              selected:
                                  _groupsKoCutoff == 8 &&
                                  _participants.length >= 8,
                              onSelected: _participants.length >= 8
                                  ? (_) => setState(() => _groupsKoCutoff = 8)
                                  : null,
                            ),
                          ],
                        ),
                      ] else ...[
                        TextField(
                          controller: _cutoffCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) {
                            if (_cutoffError != null) {
                              setState(() => _cutoffError = null);
                            }
                          },
                          decoration: _inputDecoration(
                            context,
                            labelText: 'Qualification Cutoff (Top N, optional)',
                            errorText: _cutoffError,
                          ),
                        ),
                      ],
                    ],

                    const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                    Divider(
                      height: 1,
                      color: scheme.outlineVariant.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                    Text(
                      'Lock scores after completion',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Prevents accidental score changes after tournament ends (name stays editable).',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontSize: 11.5,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final option in [
                          (hours: 1, label: '1 hour'),
                          (hours: 12, label: '12 hours'),
                          (hours: 24, label: '24 hours'),
                          (hours: 48, label: '48 hours'),
                          (hours: null, label: 'Never'),
                        ])
                          ChoiceChip(
                            label: Text(option.label),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            selected: _scoreLockHours == option.hours,
                            onSelected: (_) =>
                                setState(() => _scoreLockHours = option.hours),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            ],

            // 3. Inline Player / Team Squad Entry Card
            _CreateSectionCard(
              title: _isTeamSport
                  ? 'Add teams (${_participants.length} teams)'
                  : 'Add $_entrantNounPlural (${_participants.length} selected)',
              preserveTitleCase: true,
              trailingWidget: _participants.length >= 2
                  ? InkWell(
                      onTap: _shuffleParticipants,
                      borderRadius: BorderRadius.circular(
                        VarsityCobaltRadii.full,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Symbols.shuffle,
                              size: 14,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Shuffle',
                              style: VarsityCobaltTypography.labelSm.copyWith(
                                color: scheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_participantsError != null) ...[
                    Container(
                      padding: const EdgeInsets.all(
                        VarsityCobaltSpacing.gutterSm,
                      ),
                      margin: const EdgeInsets.only(
                        bottom: VarsityCobaltSpacing.gutterSm,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(
                          VarsityCobaltRadii.standard,
                        ),
                      ),
                      child: Text(
                        _participantsError!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onErrorContainer,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                  if (_isTeamSport)
                    _buildTeamSquadBuilderCard(
                      context,
                      scheme,
                      existingPlayersAsync,
                    )
                  else ...[
                    TextField(
                      controller: _inlinePlayerCtrl,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) {
                        if (_inlinePlayerError != null) {
                          setState(() => _inlinePlayerError = null);
                        }
                      },
                      decoration: _inputDecoration(
                        context,
                        labelText: 'New player name',
                        hintText: 'e.g. Rishav',
                        errorText: _inlinePlayerError,
                      ),
                      onSubmitted: (_) => _addInlinePlayer(),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                    TextField(
                      controller: _inlineAliasCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: _inputDecoration(
                        context,
                        labelText: _aliasFieldLabel,
                        hintText: _aliasFieldHint,
                      ),
                      onSubmitted: (_) => _addInlinePlayer(),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                    Row(
                      children: [
                        Expanded(
                          child: _BadgeColorSwatchRow(
                            selected: _inlineColor,
                            onSelected: (key) =>
                                setState(() => _inlineColor = key),
                          ),
                        ),
                        const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                        FilledButton.tonalIcon(
                          onPressed: _addInlinePlayer,
                          icon: const Icon(Symbols.person_add, size: 18),
                          label: const Text('Add'),
                        ),
                      ],
                    ),

                    // Existing Players Quick Picker
                    existingPlayersAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (existing) {
                        final selectedIds =
                            _participants.map((p) => p.player.id).toSet();
                        final available = existing
                            .where((p) => !selectedIds.contains(p.id))
                            .toList();
                        if (available.isEmpty) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(
                            top: VarsityCobaltSpacing.gutterMd,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Divider(
                                height: 1,
                                color: scheme.outlineVariant.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                              const SizedBox(
                                height: VarsityCobaltSpacing.gutterSm,
                              ),
                              Text(
                                'Or pick existing local players',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                              const SizedBox(
                                height: VarsityCobaltSpacing.gutterXs,
                              ),
                              Wrap(
                                spacing: VarsityCobaltSpacing.gutterSm,
                                runSpacing: VarsityCobaltSpacing.gutterXs,
                                children: available.map((player) {
                                  return ActionChip(
                                    avatar: ParticipantAvatar(
                                      shortCode: player.shortCode,
                                      colorKey: player.badgeColorKey,
                                      avatarKey: player.avatarKey,
                                      size: 22,
                                    ),
                                    label: Text(player.displayName),
                                    onPressed: () {
                                      setState(() {
                                        _participants.add(
                                          _DraftParticipant(
                                            player: player,
                                            isNewPlayer: false,
                                            groupLabel:
                                                _participants.length.isEven
                                                    ? 'A'
                                                    : 'B',
                                          ),
                                        );
                                        _hasConfirmedOddChoice = false;
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),

            // Selected Participants / Teams Unified Roster Card
            if (_participants.isNotEmpty) ...[
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),
              SurfaceCard(
                padding: EdgeInsets.zero,
                borderRadius: VarsityCobaltRadii.lg,
                borderColor: scheme.outlineVariant.withValues(
                  alpha: isDark ? 0.35 : 0.45,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        VarsityCobaltSpacing.gutterMd,
                        11,
                        VarsityCobaltSpacing.gutterMd,
                        9,
                      ),
                      child: Row(
                        children: [
                          Text(
                            _isTeamSport ? 'MATCH ROSTER' : 'PLAYER ROSTER',
                            style: VarsityCobaltTypography.labelSm.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontSize: 10,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${_participants.length} entered',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: scheme.outlineVariant.withValues(alpha: 0.28),
                    ),
                    for (var idx = 0; idx < _participants.length; idx++) ...[
                      Builder(
                        builder: (context) {
                          final item = _participants[idx];
                          final squadText = item.squadMembers
                              .map((m) => m.player.displayName)
                              .join(', ');
                          final stripeColor =
                              _format == CompetitionFormat.groupsKnockout
                                  ? (item.groupLabel == 'A'
                                        ? scheme.primary
                                        : scheme.secondary)
                                  : scheme.primary.withValues(alpha: 0.45);
                          return InkWell(
                            onTap: () => _isTeamSport
                                ? _editTeamSquadDialog(idx)
                                : _editParticipantAliasDialog(idx),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                    color: stripeColor,
                                    width: 3.5,
                                  ),
                                ),
                              ),
                              padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                              child: Row(
                                children: [
                                  ParticipantAvatar(
                                    shortCode: _isTeamSport
                                        ? Player.deriveShortCode(
                                            item.entryTitle,
                                          )
                                        : item.player.shortCode,
                                    colorKey: item.player.badgeColorKey,
                                    avatarKey: _isTeamSport
                                        ? null
                                        : item.player.avatarKey,
                                    size: 38,
                                  ),
                                  const SizedBox(
                                    width: VarsityCobaltSpacing.gutterSm,
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.entryTitle,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          _isTeamSport
                                              ? (item.squadMembers.isEmpty
                                                    ? 'Team total scoring (squad optional)'
                                                    : '${item.squadMembers.length} players · $squadText')
                                              : (item.displayAlias ??
                                                    'Tap to add team / club'),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: _isTeamSport ||
                                                        item.displayAlias !=
                                                            null
                                                    ? scheme.onSurfaceVariant
                                                    : scheme.primary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (_format ==
                                      CompetitionFormat.groupsKnockout)
                                    DropdownButton<String>(
                                      value: item.groupLabel,
                                      underline: const SizedBox.shrink(),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'A',
                                          child: Text('Grp A'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'B',
                                          child: Text('Grp B'),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(
                                            () => item.groupLabel = val,
                                          );
                                        }
                                      },
                                    ),
                                  IconButton(
                                    icon: const Icon(Symbols.edit, size: 18),
                                    tooltip: _isTeamSport
                                        ? 'Edit team & squad'
                                        : 'Edit team / label',
                                    onPressed: () => _isTeamSport
                                        ? _editTeamSquadDialog(idx)
                                        : _editParticipantAliasDialog(idx),
                                  ),
                                  IconButton(
                                    icon: const Icon(Symbols.close, size: 18),
                                    tooltip: 'Remove',
                                    onPressed: () {
                                      setState(() {
                                        _participants.removeAt(idx);
                                        _hasConfirmedOddChoice = false;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      if (idx < _participants.length - 1)
                        Divider(
                          height: 1,
                          indent: 62,
                          color: scheme.outlineVariant.withValues(alpha: 0.22),
                        ),
                    ],
                  ],
                ),
              ),
            ],

            const SizedBox(height: VarsityCobaltSpacing.gutterLg),
            FilledButton(
              onPressed: _isSaving ? null : _submitCompetition,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                ),
              ),
              child: Text(
                _isSaving
                    ? 'Creating...'
                    : (_isCricketQuickMatch
                          ? 'Start Cricket Match'
                          : (_isPointsTableOnly
                                ? 'Create Card Game Table'
                                : 'Create Tournament & Generate Fixtures')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addInlinePlayer() {
    final name = _inlinePlayerCtrl.text.trim();
    if (name.isEmpty) {
      setState(() {
        _inlinePlayerError = 'Enter a $_entrantNounSingular name before adding.';
        _errorMessage = 'Enter a $_entrantNounSingular name before adding.';
      });
      return;
    }

    final duplicate = _participants.any(
      (p) => p.player.displayName.toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      setState(() {
        _inlinePlayerError = '$name is already in this tournament.';
        _errorMessage = '$name is already in this tournament.';
      });
      return;
    }

    final now = DateTime.now().toUtc();
    final alias = _inlineAliasCtrl.text.trim();
    final newPlayer = Player(
      id: ref.read(uuidProvider).v4(),
      displayName: name,
      shortCode: Player.deriveShortCode(name),
      badgeColorKey: _inlineColor,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );

    setState(() {
      _errorMessage = null;
      _inlinePlayerError = null;
      _participantsError = null;
      _participants.add(
        _DraftParticipant(
          player: newPlayer,
          isNewPlayer: true,
          displayAlias: alias.isEmpty ? null : alias,
          groupLabel: _participants.length.isEven ? 'A' : 'B',
        ),
      );
      _inlinePlayerCtrl.clear();
      _inlineAliasCtrl.clear();
      _hasConfirmedOddChoice = false;
      _inlineColor = BadgeColorKey
          .values[(_inlineColor.index + 1) % BadgeColorKey.values.length];
    });
  }

  Set<String> get _assignedSquadPlayerIds => {
        for (final p in _participants) ...[
          p.player.id,
          for (final sm in p.squadMembers) sm.player.id,
        ],
        for (final sm in _draftSquad) sm.player.id,
      };

  Widget _buildTeamSquadBuilderCard(
    BuildContext context,
    ColorScheme scheme,
    AsyncValue<List<Player>> existingPlayersAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _teamNameCtrl,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) {
            if (_teamNameError != null) {
              setState(() => _teamNameError = null);
            }
          },
          decoration: _inputDecoration(
            context,
            labelText: 'Team Name',
            hintText: 'e.g. Northside FC',
            errorText: _teamNameError,
          ),
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterSm),
        _BadgeColorSwatchRow(
          selected: _inlineColor,
          onSelected: (key) => setState(() => _inlineColor = key),
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterSm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _inlinePlayerCtrl,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) {
                  if (_inlinePlayerError != null || _squadError != null) {
                    setState(() {
                      _inlinePlayerError = null;
                      _squadError = null;
                    });
                  }
                },
                decoration: _inputDecoration(
                  context,
                  labelText: _isCricket
                      ? 'Add squad player (optional)'
                      : 'Add squad player',
                  hintText: _isCricket ? 'e.g. Virat' : 'e.g. Atul',
                  errorText: _inlinePlayerError,
                ),
                onSubmitted: (_) => _addInlineSquadPlayer(),
              ),
            ),
            const SizedBox(width: VarsityCobaltSpacing.gutterSm),
            FilledButton.tonalIcon(
              onPressed: _addInlineSquadPlayer,
              icon: const Icon(Symbols.person_add, size: 18),
              label: const Text('Squad +'),
            ),
          ],
        ),
        existingPlayersAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (existing) {
            final used = _assignedSquadPlayerIds;
            final available =
                existing.where((p) => !used.contains(p.id)).toList();
            if (available.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(
                top: VarsityCobaltSpacing.gutterSm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pick existing players for squad',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                  Wrap(
                    spacing: VarsityCobaltSpacing.gutterSm,
                    runSpacing: VarsityCobaltSpacing.gutterXs,
                    children: available.map((player) {
                      return ActionChip(
                        avatar: ParticipantAvatar(
                          shortCode: player.shortCode,
                          colorKey: player.badgeColorKey,
                          avatarKey: player.avatarKey,
                          size: 22,
                        ),
                        label: Text(player.displayName),
                        onPressed: () {
                          setState(() {
                            _errorMessage = null;
                            _draftSquad.add(
                              _DraftSquadMember(
                                player: player,
                                isNewPlayer: false,
                              ),
                            );
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          },
        ),
        if (_draftSquad.isNotEmpty) ...[
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Text(
            'Squad (${_draftSquad.length})',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          Wrap(
            spacing: VarsityCobaltSpacing.gutterSm,
            runSpacing: VarsityCobaltSpacing.gutterXs,
            children: _draftSquad.asMap().entries.map((entry) {
              final mIdx = entry.key;
              final member = entry.value;
              return InputChip(
                avatar: ParticipantAvatar(
                  shortCode: member.player.shortCode,
                  colorKey: member.player.badgeColorKey,
                  avatarKey: member.player.avatarKey,
                  size: 20,
                ),
                label: Text(
                  mIdx == 0
                      ? '${member.player.displayName} (C)'
                      : member.player.displayName,
                ),
                onDeleted: () => setState(() => _draftSquad.removeAt(mIdx)),
              );
            }).toList(),
          ),
        ],
        if (_squadError != null) ...[
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Text(
            _squadError!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.error,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
        const SizedBox(height: VarsityCobaltSpacing.gutterMd),
        FilledButton.tonalIcon(
          onPressed: _addTeamFromBuilder,
          icon: const Icon(Symbols.group_add, size: 18),
          label: const Text('Add Team'),
        ),
      ],
    );
  }

  void _addInlineSquadPlayer() {
    final name = _inlinePlayerCtrl.text.trim();
    if (name.isEmpty) {
      setState(() {
        _inlinePlayerError = 'Enter a squad player name first.';
        _errorMessage = 'Enter a squad player name first.';
      });
      return;
    }
    final duplicateInTeam = _draftSquad.any(
      (m) => m.player.displayName.toLowerCase() == name.toLowerCase(),
    );
    final duplicateOtherTeam = _participants.any(
      (p) => p.squadMembers.any(
        (m) => m.player.displayName.toLowerCase() == name.toLowerCase(),
      ),
    );
    if (duplicateInTeam || duplicateOtherTeam) {
      setState(() {
        _inlinePlayerError = '$name is already on a team.';
        _errorMessage = '$name is already on a team.';
      });
      return;
    }
    final now = DateTime.now().toUtc();
    final newPlayer = Player(
      id: ref.read(uuidProvider).v4(),
      displayName: name,
      shortCode: Player.deriveShortCode(name),
      badgeColorKey: _inlineColor,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    setState(() {
      _errorMessage = null;
      _inlinePlayerError = null;
      _squadError = null;
      _draftSquad.add(_DraftSquadMember(player: newPlayer, isNewPlayer: true));
      _inlinePlayerCtrl.clear();
    });
  }

  void _addTeamFromBuilder() {
    final teamName = _teamNameCtrl.text.trim();
    if (teamName.isEmpty) {
      setState(() {
        _teamNameError = 'Team name is required.';
        _errorMessage = 'Enter a team name before adding.';
      });
      return;
    }
    if (_draftSquad.isEmpty && !_isCricket) {
      setState(() {
        _squadError = 'Add at least 1 squad player for $teamName.';
        _errorMessage = 'Add at least 1 squad player for $teamName.';
      });
      return;
    }
    if (_isCricketQuickMatch && _participants.length >= 2) {
      setState(() {
        _participantsError =
            'Quick Match uses 2 teams. Switch to Tournament for 3+ teams.';
        _errorMessage =
            'Quick Match uses 2 teams. Switch to Tournament for 3+ teams.';
      });
      return;
    }
    final dupTeam = _participants.any(
      (p) => p.entryTitle.toLowerCase() == teamName.toLowerCase(),
    );
    if (dupTeam) {
      setState(() {
        _teamNameError = '$teamName is already added.';
        _errorMessage = '$teamName is already added.';
      });
      return;
    }
    final now = DateTime.now().toUtc();
    final updatedMembers = <_DraftSquadMember>[];
    Player teamRepPlayer;
    bool teamRepIsNew;
    if (_draftSquad.isNotEmpty) {
      final captain = _draftSquad.first;
      final teamColorPlayer = captain.player.copyWith(
        badgeColorKey: _inlineColor,
      );
      updatedMembers.addAll([
        _DraftSquadMember(
          player: captain.isNewPlayer ? teamColorPlayer : captain.player,
          isNewPlayer: captain.isNewPlayer,
        ),
        ..._draftSquad.skip(1),
      ]);
      teamRepPlayer = updatedMembers.first.player;
      teamRepIsNew = updatedMembers.first.isNewPlayer;
    } else {
      teamRepPlayer = Player(
        id: ref.read(uuidProvider).v4(),
        displayName: teamName,
        shortCode: Player.deriveShortCode(teamName),
        badgeColorKey: _inlineColor,
        isArchived: false,
        createdAt: now,
        updatedAt: now,
      );
      teamRepIsNew = true;
    }

    setState(() {
      _errorMessage = null;
      _teamNameError = null;
      _squadError = null;
      _inlinePlayerError = null;
      _participantsError = null;
      _participants.add(
        _DraftParticipant(
          player: teamRepPlayer,
          isNewPlayer: teamRepIsNew,
          displayAlias: teamName,
          groupLabel: _participants.length.isEven ? 'A' : 'B',
          squadMembers: updatedMembers,
        ),
      );
      _teamNameCtrl.clear();
      _inlinePlayerCtrl.clear();
      _draftSquad.clear();
      _hasConfirmedOddChoice = false;
      _inlineColor = BadgeColorKey
          .values[(_inlineColor.index + 1) % BadgeColorKey.values.length];
    });
  }

  Future<void> _editParticipantAliasDialog(int idx) async {
    final item = _participants[idx];
    final ctrl = TextEditingController(text: item.displayAlias ?? '');
    final updated = await showDialog<String?>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('${item.player.displayName} · Label'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: _aliasFieldLabel,
            hintText: _aliasFieldHint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop('__cancel__'),
            child: const Text('Cancel'),
          ),
          if (item.displayAlias != null)
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(''),
              child: const Text('Clear'),
            ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (updated != null && updated != '__cancel__' && mounted) {
      setState(() {
        item.displayAlias = updated.isEmpty ? null : updated;
      });
    }
  }

  Future<void> _editTeamSquadDialog(int idx) async {
    final item = _participants[idx];
    final teamCtrl = TextEditingController(text: item.entryTitle);
    final playerCtrl = TextEditingController();
    final members = [...item.squadMembers];
    final existingPlayers =
        ref.read(activePlayersProvider).asData?.value ?? const <Player>[];

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        String? teamNameError;
        String? playerError;
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final otherUsed = <String>{
              for (var i = 0; i < _participants.length; i++)
                if (i != idx) ...[
                  _participants[i].player.id,
                  for (final sm in _participants[i].squadMembers) sm.player.id,
                ],
              for (final sm in members) sm.player.id,
            };
            final available =
                existingPlayers.where((p) => !otherUsed.contains(p.id)).toList();

            return Padding(
              padding: EdgeInsets.fromLTRB(
                VarsityCobaltSpacing.pageMargin,
                VarsityCobaltSpacing.gutterSm,
                VarsityCobaltSpacing.pageMargin,
                MediaQuery.of(sheetCtx).viewInsets.bottom +
                    VarsityCobaltSpacing.gutterXl,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Edit team & squad',
                      style: Theme.of(sheetCtx).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                    TextField(
                      controller: teamCtrl,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) {
                        if (teamNameError != null) {
                          setSheetState(() => teamNameError = null);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Team Name',
                        errorText: teamNameError,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: playerCtrl,
                            textCapitalization: TextCapitalization.words,
                            onChanged: (_) {
                              if (playerError != null) {
                                setSheetState(() => playerError = null);
                              }
                            },
                            decoration: InputDecoration(
                              labelText: 'Add player to squad',
                              errorText: playerError,
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                        FilledButton.tonal(
                          onPressed: () {
                            final name = playerCtrl.text.trim();
                            if (name.isEmpty) {
                              setSheetState(
                                () => playerError = 'Enter a player name.',
                              );
                              return;
                            }
                            final now = DateTime.now().toUtc();
                            final p = Player(
                              id: ref.read(uuidProvider).v4(),
                              displayName: name,
                              shortCode: Player.deriveShortCode(name),
                              badgeColorKey: BadgeColorKey.secondary,
                              isArchived: false,
                              createdAt: now,
                              updatedAt: now,
                            );
                            setSheetState(() {
                              playerError = null;
                              members.add(
                                _DraftSquadMember(player: p, isNewPlayer: true),
                              );
                              playerCtrl.clear();
                            });
                          },
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                    if (available.isNotEmpty) ...[
                      const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                      Wrap(
                        spacing: VarsityCobaltSpacing.gutterXs,
                        runSpacing: VarsityCobaltSpacing.gutterXs,
                        children: available.map((p) {
                          return ActionChip(
                            label: Text(p.displayName),
                            onPressed: () {
                              setSheetState(() {
                                members.add(
                                  _DraftSquadMember(
                                    player: p,
                                    isNewPlayer: false,
                                  ),
                                );
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                    Wrap(
                      spacing: VarsityCobaltSpacing.gutterSm,
                      runSpacing: VarsityCobaltSpacing.gutterXs,
                      children: members.asMap().entries.map((e) {
                        return InputChip(
                          label: Text(
                            e.key == 0
                                ? '${e.value.player.displayName} (C)'
                                : e.value.player.displayName,
                          ),
                          onDeleted: members.length > 1
                              ? () => setSheetState(() => members.removeAt(e.key))
                              : null,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                    FilledButton(
                      onPressed: () {
                        if (teamCtrl.text.trim().isEmpty) {
                          setSheetState(
                            () => teamNameError = 'Team name is required.',
                          );
                          return;
                        }
                        if (members.isEmpty && !_isCricket) {
                          setSheetState(
                            () => playerError = 'Add at least 1 player.',
                          );
                          return;
                        }
                        Navigator.of(sheetCtx).pop(true);
                      },
                      child: const Text('Save Team Changes'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (saved == true && mounted) {
      setState(() {
        final nextName = teamCtrl.text.trim();
        item.displayAlias = nextName;
        item.squadMembers = members;
        if (members.isNotEmpty) {
          item.player = members.first.player;
          item.isNewPlayer = members.first.isNewPlayer;
        } else if (item.isNewPlayer) {
          item.player = item.player.copyWith(
            displayName: nextName,
            shortCode: Player.deriveShortCode(nextName),
          );
        }
      });
    }
  }

  void _shuffleParticipants() {
    if (_participants.length < 2) return;
    setState(() {
      _participants.shuffle(Random());
      for (var i = 0; i < _participants.length; i++) {
        _participants[i].groupLabel = i.isEven ? 'A' : 'B';
      }
      _hasConfirmedOddChoice = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Players shuffled for random seeding.')),
    );
  }

  void _showWarningSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submitCompetition() async {
    final name = _nameCtrl.text.trim();
    final effectiveFormat =
        _isCricketQuickMatch ? CompetitionFormat.league : _format;
    final checkOutcomePts =
        !_isPointsTableOnly && !_isCricketQuickMatch && effectiveFormat.hasStandingsTable;
    final winPts = checkOutcomePts
        ? double.tryParse(_winPtsCtrl.text.trim())
        : (_isCricket ? 2.0 : 3.0);
    final drawPts = checkOutcomePts
        ? double.tryParse(_drawPtsCtrl.text.trim())
        : 1.0;
    final lossPts = checkOutcomePts
        ? double.tryParse(_lossPtsCtrl.text.trim())
        : 0.0;
    final rawCutoff = _cutoffCtrl.text.trim();
    final parsedCutoff = rawCutoff.isEmpty ? null : int.tryParse(rawCutoff);
    final invalidCutoff =
        !_isPointsTableOnly &&
        !_isCricketQuickMatch &&
        effectiveFormat == CompetitionFormat.league &&
        rawCutoff.isNotEmpty &&
        (parsedCutoff == null || parsedCutoff < 1);

    String? firstError;
    if (name.isEmpty) {
      firstError = _isCricketQuickMatch
          ? 'Match title is required.'
          : 'Tournament name is required.';
    } else if (checkOutcomePts &&
        (winPts == null || winPts < 0 || drawPts == null || drawPts < 0 || lossPts == null || lossPts < 0)) {
      firstError = 'Enter valid non-negative Win, Draw & Loss points.';
    } else if (invalidCutoff) {
      firstError = 'Qualification cutoff must be a positive number.';
    } else if (_participants.length < 2) {
      firstError = _isTeamSport
          ? 'Add at least 2 teams to start.'
          : 'Add at least 2 $_entrantNounPlural to start.';
    } else if (_isCricketQuickMatch && _participants.length != 2) {
      firstError = 'Quick Match plays exactly 2 teams.';
    }

    if (firstError != null) {
      setState(() {
        _nameError = name.isEmpty ? 'Required' : null;
        _winPtsError = checkOutcomePts && (winPts == null || winPts < 0)
            ? 'Required'
            : null;
        _drawPtsError = checkOutcomePts && (drawPts == null || drawPts < 0)
            ? 'Required'
            : null;
        _lossPtsError = checkOutcomePts && (lossPts == null || lossPts < 0)
            ? 'Required'
            : null;
        _cutoffError = invalidCutoff ? 'Enter 1 or higher' : null;
        _participantsError = _participants.length < 2
            ? (_isTeamSport
                  ? 'Add at least 2 teams to create the tournament.'
                  : 'Add at least 2 $_entrantNounPlural to create the tournament.')
            : (_isCricketQuickMatch && _participants.length != 2
                  ? 'Quick Match plays exactly 2 teams.'
                  : null);
        _errorMessage = firstError;
      });
      if ((name.isEmpty ||
              (checkOutcomePts &&
                  (winPts == null || drawPts == null || lossPts == null)) ||
              invalidCutoff) &&
          _scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
      _showWarningSnack(firstError);
      return;
    }

    if (!_isPointsTableOnly &&
        !_isCricketQuickMatch &&
        effectiveFormat == CompetitionFormat.knockout &&
        _isNonPowerOfTwo(_participants.length) &&
        !_hasConfirmedOddChoice) {
      final proceed = await _promptOddKnockoutDecision(context);
      if (!proceed || !mounted) return;
    }

    final cutoff = (_isPointsTableOnly || _isCricketQuickMatch)
        ? null
        : (effectiveFormat == CompetitionFormat.groupsKnockout
              ? (_groupsKoCutoff == 8 && _participants.length < 8
                    ? 4
                    : _groupsKoCutoff)
              : parsedCutoff);

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final uuid = ref.read(uuidProvider);
      final now = DateTime.now().toUtc();
      final compId = uuid.v4();
      final module = ref
          .read(gameRegistryProvider)
          .requireById(_selectedGameId);

      final customGameName = _supportsCustomTitleAndUnit
          ? _customGameCtrl.text.trim()
          : '';
      final scoringConfig = _isCricket
          ? (CricketScoringConfig(
              winPoints: winPts ?? 2,
              drawPoints: drawPts ?? 1,
              lossPoints: lossPts ?? 0,
              defaultOversLimit: _cricketOversLimit,
              defaultWicketsLimit: _cricketWicketsLimit,
              defaultScoringMode: _cricketScoringMode,
              isQuickMatch: _isCricketQuickMatch,
            ).toJson()
            ..['scoreLockHours'] = _isCricketQuickMatch ? null : _scoreLockHours
            ..addAll({
              if (_isCricketQuickMatch)
                'quickMatchToss': {
                  'tossUsed': _cricketTossUsed,
                  if (_cricketTossUsed) 'pendingToss': true,
                  'battingFirstSlot': _cricketTossUsed ? 1 : _cricketBattingFirstSlot,
                },
              if (_selectedLogoKey != null) 'logoKey': _selectedLogoKey,
              if (_customLogoPath != null) 'customLogoPath': _customLogoPath,
            }))
          : (FootballScoringConfig(
              winPoints: winPts ?? 3,
              drawPoints: drawPts ?? 1,
              lossPoints: lossPts ?? 0,
              customGameName: customGameName.isEmpty ? null : customGameName,
              scoreUnit: _supportsCustomTitleAndUnit ? _customScoreUnit : null,
            ).toJson()
            ..['scoreLockHours'] = _scoreLockHours
            ..addAll({
              if (_isPointsTableOnly) 'scoreMode': 'points_table',
              if (_isPointsTableOnly && _lowestScoreWins) 'lowestWins': true,
              if (_selectedLogoKey != null) 'logoKey': _selectedLogoKey,
              if (_customLogoPath != null) 'customLogoPath': _customLogoPath,
            }));

      final compParticipants = <CompetitionParticipant>[
        for (var i = 0; i < _participants.length; i++)
          CompetitionParticipant(
            id: uuid.v4(),
            competitionId: compId,
            playerId: _participants[i].player.id,
            displayAlias: _participants[i].displayAlias,
            groupLabel: effectiveFormat == CompetitionFormat.groupsKnockout
                ? _participants[i].groupLabel
                : null,
            seed: i + 1,
            status: ParticipantStatus.active,
            joinedAt: now,
          ),
      ];

      final squadMembers = <SquadMember>[];
      final newPlayersMap = <String, Player>{};
      for (var i = 0; i < _participants.length; i++) {
        final draft = _participants[i];
        final cp = compParticipants[i];
        if (draft.squadMembers.isNotEmpty) {
          for (var sIdx = 0; sIdx < draft.squadMembers.length; sIdx++) {
            final sm = draft.squadMembers[sIdx];
            if (sm.isNewPlayer) newPlayersMap[sm.player.id] = sm.player;
            squadMembers.add(
              SquadMember(
                id: uuid.v4(),
                competitionId: compId,
                competitionParticipantId: cp.id,
                playerId: sm.player.id,
                roleLabel: sIdx == 0 ? 'Captain' : null,
                joinedAt: now.add(Duration(milliseconds: sIdx)),
              ),
            );
          }
        } else if (draft.isNewPlayer) {
          newPlayersMap[draft.player.id] = draft.player;
        }
      }

      if (! _isCricketQuickMatch &&
          effectiveFormat == CompetitionFormat.knockout &&
          _isNonPowerOfTwo(compParticipants.length)) {
        final targetSize = ScheduleGenerator.lowerPowerOfTwo(
          compParticipants.length,
        );
        final extraCount = compParticipants.length - targetSize;
        final cpByPlayerId = {
          for (final cp in compParticipants) cp.playerId: cp.id,
        };
        final p1Id =
            _playInPlayer1Id ??
            _participants[_participants.length - 2].player.id;
        final p2Id = _playInPlayer2Id ?? _participants.last.player.id;
        final extraId = _extraPlayerId ?? _participants.last.player.id;
        final directByeId = _directByePlayerId ?? _participants.first.player.id;
        if (_nineStrategy == KnockoutNineStrategy.playInForEighth &&
            extraCount == 1 &&
            p1Id == p2Id) {
          throw DomainValidationException(
            'Select two different $_entrantNounPlural for the Play-In match.',
          );
        }
        final resolvedStrategy =
            (targetSize < 4 &&
                    _nineStrategy == KnockoutNineStrategy.bestWinnerVsExtra)
                ? KnockoutNineStrategy.playInForEighth
                : _nineStrategy;
        scoringConfig['knockoutConfig'] = KnockoutBracketConfig(
          nineStrategy: resolvedStrategy,
          playInParticipant1Id: extraCount == 1 ? cpByPlayerId[p1Id] : null,
          playInParticipant2Id: extraCount == 1 ? cpByPlayerId[p2Id] : null,
          extraParticipantId: cpByPlayerId[extraId],
          directByeParticipantId: extraCount >= 2 ? cpByPlayerId[directByeId] : null,
        ).toJson();
      }

      final competition = Competition(
        id: compId,
        gameId: _selectedGameId,
        name: name,
        format: effectiveFormat,
        status: CompetitionStatus.active,
        qualificationCutoff:
            (_isCricketQuickMatch || !effectiveFormat.hasStandingsTable)
                ? null
                : cutoff,
        scoringConfigJson: scoringConfig,
        createdAt: now,
        updatedAt: now,
      );

      final generated = ref
          .read(scheduleGeneratorProvider)
          .generate(
            competition: competition,
            participants: compParticipants,
            idFactory: uuid.v4,
            now: now,
          );

      await ref
          .read(competitionRepositoryProvider)
          .createCompetitionWithParticipants(
            competition: competition,
            newPlayersToCreate: newPlayersMap.values.toList(),
            participants: compParticipants,
            squadMembers: squadMembers,
            generatedMatches: generated,
            gameModule: module,
          );

      await ref
          .read(settingsRepositoryProvider)
          .setLastSelectedCompetitionId(compId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isCricketQuickMatch
                  ? 'Created cricket match "$name".'
                  : (_isPointsTableOnly
                        ? 'Created "$name" points table for ${_participants.length} players.'
                        : 'Created "$name" with ${generated.length} fixtures.'),
            ),
          ),
        );
        if (_isCricketQuickMatch) {
          context.pushReplacement(AppRoutes.competitionDetail(compId, tab: 1));
        } else {
          context.pop();
        }
      }
    } on DomainValidationException catch (e) {
      setState(() => _errorMessage = e.message);
    } catch (e) {
      setState(() => _errorMessage = 'Failed to create tournament: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildCricketOptionsCard(BuildContext context, ColorScheme scheme) {
    final textTheme = Theme.of(context).textTheme;
    final team1Name = _participants.isNotEmpty
        ? _participants[0].entryTitle
        : 'Team 1';
    final team2Name = _participants.length >= 2
        ? _participants[1].entryTitle
        : 'Team 2';

    return _CreateSectionCard(
      title: 'CRICKET RULES',
      trailing: _isCricketQuickMatch ? 'Overs & toss' : 'Overs & scoring',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Overs per innings',
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          Wrap(
            spacing: VarsityCobaltSpacing.gutterXs,
            runSpacing: VarsityCobaltSpacing.gutterXs,
            children: [
              for (final ov in [6, 8, 10, 15, 20, 50])
                ChoiceChip(
                  label: Text('$ov ov'),
                  selected: _cricketOversLimit == ov,
                  onSelected: (_) => setState(() {
                    _cricketOversLimit = ov;
                    _cricketCustomOversCtrl.clear();
                  }),
                ),
              ChoiceChip(
                label: const Text('Unlimited'),
                selected: _cricketOversLimit == null,
                onSelected: (_) => setState(() {
                  _cricketOversLimit = null;
                  _cricketCustomOversCtrl.clear();
                }),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cricketCustomOversCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration(
                    context,
                    labelText: 'Custom overs (optional)',
                    hintText: 'e.g. 12',
                    isDense: true,
                  ),
                  onChanged: (val) {
                    final parsed = int.tryParse(val.trim());
                    if (parsed != null && parsed > 0) {
                      setState(() => _cricketOversLimit = parsed);
                    }
                  },
                ),
              ),
              const SizedBox(width: VarsityCobaltSpacing.gutterSm),
              DropdownButton<int>(
                value: _cricketWicketsLimit,
                items: const [6, 8, 10]
                    .map(
                      (w) => DropdownMenuItem(
                        value: w,
                        child: Text('$w wkts'),
                      ),
                    )
                    .toList(),
                onChanged: (w) {
                  if (w != null) setState(() => _cricketWicketsLimit = w);
                },
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          Text(
            'Scoring mode',
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          SegmentedButton<CricketScoringMode>(
            segments: const [
              ButtonSegment(
                value: CricketScoringMode.simple,
                label: Text('Simple (Score & Overs)'),
              ),
              ButtonSegment(
                value: CricketScoringMode.advanced,
                label: Text('Advanced (Players)'),
              ),
            ],
            selected: {_cricketScoringMode},
            onSelectionChanged: (sel) =>
                setState(() => _cricketScoringMode = sel.first),
          ),
          if (_isCricketQuickMatch) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            Divider(
              height: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.3),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Use Coin Toss when match starts'),
              subtitle: Text(
                _cricketTossUsed
                    ? 'App randomly flips coin at start and asks winner to Bat or Bowl'
                    : 'Skipped · Pick who bats first directly',
              ),
              value: _cricketTossUsed,
              onChanged: (v) => setState(() => _cricketTossUsed = v),
            ),
            if (_cricketTossUsed)
              Container(
                padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterSm),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(
                    VarsityCobaltRadii.standard,
                  ),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Symbols.toll, size: 18, color: scheme.primary),
                    const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                    Expanded(
                      child: Text(
                        'Coin toss runs automatically when the match begins — neither side is pre-selected.',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              Text(
                'Who bats first?',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterXs),
              Wrap(
                spacing: VarsityCobaltSpacing.gutterXs,
                children: [
                  ChoiceChip(
                    label: Text('$team1Name bats 1st'),
                    selected: _cricketBattingFirstSlot == 1,
                    onSelected: (_) =>
                        setState(() => _cricketBattingFirstSlot = 1),
                  ),
                  ChoiceChip(
                    label: Text('$team2Name bats 1st'),
                    selected: _cricketBattingFirstSlot == 2,
                    onSelected: (_) =>
                        setState(() => _cricketBattingFirstSlot = 2),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  bool _isNonPowerOfTwo(int n) =>
      ScheduleGenerator.isNonPowerOfTwoCount(n);

  String _resolvedParticipantId(String? candidateId, int fallbackIndex) {
    if (candidateId != null &&
        _participants.any((d) => d.player.id == candidateId)) {
      return candidateId;
    }
    final clamped = fallbackIndex.clamp(0, _participants.length - 1);
    return _participants[clamped].player.id;
  }

  String _stageShortName(int targetSize) => switch (targetSize) {
        2 => 'Final',
        4 => 'Semis',
        8 => 'Quarters',
        16 => 'Round of 16',
        _ => 'Main Bracket',
      };

  String _stageModalRound(int targetSize) => switch (targetSize) {
        2 => 'Final (2 $_entrantNounPlural)',
        4 => 'Semis (4 $_entrantNounPlural)',
        8 => 'Quarters (8 $_entrantNounPlural)',
        16 => 'Round of 16 (16 $_entrantNounPlural)',
        _ => 'Main Bracket ($targetSize $_entrantNounPlural)',
      };

  Widget _buildOddStrategyOptionsColumn({
    required BuildContext context,
    required bool numberedTitles,
    required KnockoutNineStrategy strategy,
    required String p1Id,
    required String p2Id,
    required String extraId,
    required String directByeId,
    required VoidCallback onSelectLeague,
    required ValueChanged<KnockoutNineStrategy> onSelectStrategy,
    required ValueChanged<String> onChangedP1,
    required ValueChanged<String> onChangedP2,
    required ValueChanged<String> onChangedExtra,
    required ValueChanged<String> onChangedDirectBye,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final count = _participants.length;
    final targetSize = ScheduleGenerator.lowerPowerOfTwo(count);
    final extraCount = count - targetSize;
    final directCount = targetSize - extraCount;
    final upperSize = targetSize * 2;
    final byesCount = upperSize - count;
    final baseShort = _stageShortName(targetSize);
    final baseDetailed = numberedTitles ? _stageModalRound(targetSize) : baseShort;
    final supportsBestWinner = targetSize >= 4;
    final effectiveStrategy =
        (!supportsBestWinner &&
                strategy == KnockoutNineStrategy.bestWinnerVsExtra)
            ? KnockoutNineStrategy.playInForEighth
            : strategy;

    final p1Prefix = numberedTitles ? '1. ' : '';
    final p2Prefix = numberedTitles ? '2. ' : '';
    final p3Prefix = numberedTitles ? '3. ' : '';
    final p4Prefix = numberedTitles ? (supportsBestWinner ? '4. ' : '3. ') : '';

    final duplicatePlayIn = extraCount == 1 && p1Id == p2Id;

    // Preview pairings for multi-Play-In counts like 6 or 7 teams.
    final prioritized = [..._participants];
    final byeIdx = prioritized.indexWhere((d) => d.player.id == directByeId);
    if (byeIdx > 0 && extraCount >= 2) {
      final picked = prioritized.removeAt(byeIdx);
      prioritized.insert(0, picked);
    }
    final directPreview = prioritized
        .take(directCount)
        .map((d) => d.entryTitle)
        .join(', ');
    final pool = prioritized.skip(directCount).toList();
    final playInPairLabels = [
      for (var j = 0; j < extraCount && pool.length >= 2; j++)
        '${pool[j].entryTitle} vs ${pool[pool.length - 1 - j].entryTitle}',
    ];

    List<DropdownMenuItem<String>> entrantItems() => _participants
        .map(
          (d) => DropdownMenuItem(
            value: d.player.id,
            child: Text(d.entryTitle, overflow: TextOverflow.ellipsis),
          ),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: onSelectLeague,
          icon: const Icon(Symbols.swap_horiz, size: 18),
          label: Text('${p1Prefix}Change to League Mode (Round-Robin)'),
        ),
        const SizedBox(height: VarsityCobaltSpacing.gutterSm),
        RadioGroup<KnockoutNineStrategy>(
          groupValue: effectiveStrategy,
          onChanged: (v) {
            if (v != null) onSelectStrategy(v);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RadioListTile<KnockoutNineStrategy>(
                contentPadding: EdgeInsets.zero,
                value: KnockoutNineStrategy.playInForEighth,
                title: Text(
                  extraCount == 1
                      ? '${p2Prefix}Play-In match to decide #$targetSize'
                      : '$p2Prefix$extraCount Play-In matches to decide $baseShort',
                ),
                subtitle: Text(
                  extraCount == 1
                      ? 'Pick 2 $_entrantNounPlural for an extra match before $baseDetailed.'
                      : (directCount == 1
                            ? '1 top $_entrantNounSingular advances straight to $baseShort; remaining ${extraCount * 2} play $extraCount Play-In matches.'
                            : 'Top $directCount $_entrantNounPlural advance straight to $baseShort; remaining ${extraCount * 2} play $extraCount Play-In matches.'),
                ),
              ),
              if (effectiveStrategy == KnockoutNineStrategy.playInForEighth) ...[
                if (extraCount == 1) ...[
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: p1Id,
                          decoration: const InputDecoration(
                            labelText: 'Play-In 1',
                            border: OutlineInputBorder(),
                          ),
                          items: entrantItems(),
                          onChanged: (v) {
                            if (v != null) onChangedP1(v);
                          },
                        ),
                      ),
                      const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: p2Id,
                          decoration: const InputDecoration(
                            labelText: 'Play-In 2',
                            border: OutlineInputBorder(),
                          ),
                          items: entrantItems(),
                          onChanged: (v) {
                            if (v != null) onChangedP2(v);
                          },
                        ),
                      ),
                    ],
                  ),
                  if (duplicatePlayIn) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Select two different $_entrantNounPlural for Play-In 1 and Play-In 2.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                    ),
                  ],
                ] else ...[
                  if (directCount == 1) ...[
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: directByeId,
                      decoration: InputDecoration(
                        labelText: 'Direct Seed #1 (joins $baseShort)',
                        border: const OutlineInputBorder(),
                      ),
                      items: entrantItems(),
                      onChanged: (v) {
                        if (v != null) onChangedDirectBye(v);
                      },
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                  ] else
                    Text(
                      'Direct to $baseShort: $directPreview',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  if (playInPairLabels.isNotEmpty)
                    Text(
                      'Play-Ins: ${playInPairLabels.join(' · ')}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                ],
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
              ],
              if (supportsBestWinner) ...[
                RadioListTile<KnockoutNineStrategy>(
                  contentPadding: EdgeInsets.zero,
                  value: KnockoutNineStrategy.bestWinnerVsExtra,
                  title: Text(
                    '${p3Prefix}Knockout + Top-Scoring Winner vs Extra',
                  ),
                  subtitle: Text(
                    extraCount == 1
                        ? '$baseDetailed play normally; the winner with most $_scoreUnitLower faces the Extra $_entrantNounCap.'
                        : '$baseDetailed play normally; the remaining $extraCount $_entrantNounPlural play an Extra Qualifier for a shot at the top-scoring winner.',
                  ),
                ),
                if (effectiveStrategy ==
                    KnockoutNineStrategy.bestWinnerVsExtra) ...[
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: extraId,
                    decoration: InputDecoration(
                      labelText: numberedTitles && extraCount == 1
                          ? 'Extra $_entrantNounCap'
                          : 'Extra $_entrantNounCap (${extraCount == 1 ? 'joins next round' : 'seeded in Extra Qualifier'})',
                      border: const OutlineInputBorder(),
                    ),
                    items: entrantItems(),
                    onChanged: (v) {
                      if (v != null) onChangedExtra(v);
                    },
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                ],
              ],
              RadioListTile<KnockoutNineStrategy>(
                contentPadding: EdgeInsets.zero,
                value: KnockoutNineStrategy.standardByes,
                title: Text(
                  '${p4Prefix}Standard Knockout with Round-1 Byes',
                ),
                subtitle: Text(
                  '$upperSize-slot bracket where the top $byesCount seeded $_entrantNounPlural receive automatic Round-1 byes.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<bool> _promptOddKnockoutDecision(BuildContext context) async {
    final count = _participants.length;
    var modalStrategy = _nineStrategy;
    var modalP1 = _resolvedParticipantId(_playInPlayer1Id, count - 2);
    var modalP2 = _resolvedParticipantId(_playInPlayer2Id, count - 1);
    var modalExtra = _resolvedParticipantId(_extraPlayerId, count - 1);
    var modalDirectBye = _resolvedParticipantId(_directByePlayerId, 0);

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final targetSize = ScheduleGenerator.lowerPowerOfTwo(count);
            final extraCount = count - targetSize;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                VarsityCobaltSpacing.pageMargin,
                VarsityCobaltSpacing.gutterSm,
                VarsityCobaltSpacing.pageMargin,
                MediaQuery.of(sheetCtx).viewInsets.bottom +
                    VarsityCobaltSpacing.gutterXl,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '$count $_entrantNounPlural in Knockout — choose how to proceed',
                      style: Theme.of(sheetCtx).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                    Text(
                      'Pick how these $count $_entrantNounPlural should play in the knockout stage:',
                      style: Theme.of(sheetCtx).textTheme.bodySmall,
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                    _buildOddStrategyOptionsColumn(
                      context: sheetCtx,
                      numberedTitles: true,
                      strategy: modalStrategy,
                      p1Id: modalP1,
                      p2Id: modalP2,
                      extraId: modalExtra,
                      directByeId: modalDirectBye,
                      onSelectLeague: () =>
                          Navigator.of(sheetCtx).pop('league'),
                      onSelectStrategy: (v) =>
                          setSheetState(() => modalStrategy = v),
                      onChangedP1: (v) => setSheetState(() => modalP1 = v),
                      onChangedP2: (v) => setSheetState(() => modalP2 = v),
                      onChangedExtra: (v) =>
                          setSheetState(() => modalExtra = v),
                      onChangedDirectBye: (v) =>
                          setSheetState(() => modalDirectBye = v),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                    FilledButton(
                      onPressed: () {
                        if (modalStrategy ==
                                KnockoutNineStrategy.playInForEighth &&
                            extraCount == 1 &&
                            modalP1 == modalP2) {
                          return;
                        }
                        Navigator.of(sheetCtx).pop('confirm');
                      },
                      child: const Text('Use Selected Knockout Format'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result == 'league') {
      setState(() {
        _format = CompetitionFormat.league;
        _hasConfirmedOddChoice = true;
      });
      return true;
    }
    if (result == 'confirm') {
      setState(() {
        _nineStrategy = modalStrategy;
        _playInPlayer1Id = modalP1;
        _playInPlayer2Id = modalP2;
        _extraPlayerId = modalExtra;
        _directByePlayerId = modalDirectBye;
        _hasConfirmedOddChoice = true;
      });
      return true;
    }
    return false;
  }

  Widget _buildOddKnockoutCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final count = _participants.length;
    final targetSize = ScheduleGenerator.lowerPowerOfTwo(count);
    final extraCount = count - targetSize;
    final directCount = targetSize - extraCount;
    final upperSize = targetSize * 2;
    final byesCount = upperSize - count;
    final baseShort = _stageShortName(targetSize);
    final supportsBestWinner = targetSize >= 4;
    final effectiveStrategy =
        (!supportsBestWinner &&
                _nineStrategy == KnockoutNineStrategy.bestWinnerVsExtra)
            ? KnockoutNineStrategy.playInForEighth
            : _nineStrategy;

    final p1 = _resolvedParticipantId(_playInPlayer1Id, count - 2);
    final p2 = _resolvedParticipantId(_playInPlayer2Id, count - 1);
    final extra = _resolvedParticipantId(_extraPlayerId, count - 1);
    final directBye = _resolvedParticipantId(_directByePlayerId, 0);

    final strategySummary = switch (effectiveStrategy) {
      KnockoutNineStrategy.playInForEighth =>
        extraCount == 1
            ? '1 Play-In match decides #$targetSize before $baseShort.'
            : (directCount == 1
                  ? 'Top 1 $_entrantNounSingular waits in $baseShort; $extraCount Play-In matches fill the rest.'
                  : 'Top $directCount go to $baseShort; ${extraCount * 2} play $extraCount Play-In matches.'),
      KnockoutNineStrategy.bestWinnerVsExtra =>
        extraCount == 1
            ? '$baseShort play normally; top winner by $_scoreUnitLower faces Extra $_entrantNounCap.'
            : '$baseShort play normally; $extraCount play an Extra Qualifier vs top winner.',
      KnockoutNineStrategy.standardByes =>
        '$upperSize-slot bracket with $byesCount automatic Round-1 bye${byesCount == 1 ? '' : 's'} for top seeds.',
    };

    return SurfaceCard(
      padding: EdgeInsets.zero,
      borderRadius: VarsityCobaltRadii.md,
      borderColor: scheme.primary.withValues(alpha: 0.45),
      backgroundColor: scheme.primary.withValues(alpha: 0.05),
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: scheme.primary, width: 4)),
        ),
        padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Symbols.info, size: 18, color: scheme.primary),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                Expanded(
                  child: Text(
                    '$count $_entrantNounPlural in Knockout — choose how to proceed',
                    style: textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterXs),
            Wrap(
              spacing: VarsityCobaltSpacing.gutterXs,
              runSpacing: VarsityCobaltSpacing.gutterXs,
              children: [
                ActionChip(
                  avatar: const Icon(Symbols.swap_horiz, size: 16),
                  label: const Text('League Mode'),
                  onPressed: () => setState(() {
                    _format = CompetitionFormat.league;
                    _hasConfirmedOddChoice = true;
                  }),
                ),
                ChoiceChip(
                  label: Text(
                    extraCount == 1 ? 'Play-In (#$targetSize)' : '$extraCount Play-Ins',
                  ),
                  selected:
                      effectiveStrategy == KnockoutNineStrategy.playInForEighth,
                  onSelected: (_) => setState(() {
                    _nineStrategy = KnockoutNineStrategy.playInForEighth;
                    _hasConfirmedOddChoice = true;
                  }),
                ),
                if (supportsBestWinner)
                  ChoiceChip(
                    label: const Text('Best Winner vs Extra'),
                    selected:
                        effectiveStrategy ==
                        KnockoutNineStrategy.bestWinnerVsExtra,
                    onSelected: (_) => setState(() {
                      _nineStrategy = KnockoutNineStrategy.bestWinnerVsExtra;
                      _hasConfirmedOddChoice = true;
                    }),
                  ),
                ChoiceChip(
                  label: const Text('Round-1 Byes'),
                  selected:
                      effectiveStrategy == KnockoutNineStrategy.standardByes,
                  onSelected: (_) => setState(() {
                    _nineStrategy = KnockoutNineStrategy.standardByes;
                    _hasConfirmedOddChoice = true;
                  }),
                ),
              ],
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterXs),
            Row(
              children: [
                Expanded(
                  child: Text(
                    strategySummary,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _promptOddKnockoutDecision(context),
                  child: const Text('Customize'),
                ),
              ],
            ),
            if (effectiveStrategy == KnockoutNineStrategy.playInForEighth &&
                extraCount >= 2 &&
                directCount == 1) ...[
              const SizedBox(height: VarsityCobaltSpacing.gutterXs),
              Text(
                'Direct Seed #1: ${_participants.firstWhere((d) => d.player.id == directBye, orElse: () => _participants.first).entryTitle}',
                style: textTheme.labelMedium?.copyWith(color: scheme.primary),
              ),
            ] else if (effectiveStrategy ==
                    KnockoutNineStrategy.bestWinnerVsExtra &&
                supportsBestWinner) ...[
              const SizedBox(height: VarsityCobaltSpacing.gutterXs),
              Text(
                'Extra $_entrantNounCap: ${_participants.firstWhere((d) => d.player.id == extra, orElse: () => _participants.last).entryTitle}',
                style: textTheme.labelMedium?.copyWith(color: scheme.primary),
              ),
            ] else if (effectiveStrategy ==
                    KnockoutNineStrategy.playInForEighth &&
                extraCount == 1) ...[
              const SizedBox(height: VarsityCobaltSpacing.gutterXs),
              Text(
                'Play-In: ${_participants.firstWhere((d) => d.player.id == p1).entryTitle} vs ${_participants.firstWhere((d) => d.player.id == p2).entryTitle}',
                style: textTheme.labelMedium?.copyWith(color: scheme.primary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BadgeColorSwatchRow extends StatelessWidget {
  const _BadgeColorSwatchRow({
    required this.selected,
    required this.onSelected,
  });

  final BadgeColorKey selected;
  final ValueChanged<BadgeColorKey> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Color swatchFor(BadgeColorKey key) => switch (key) {
          BadgeColorKey.primary => scheme.primary,
          BadgeColorKey.secondary => scheme.secondary,
          BadgeColorKey.tertiary => scheme.tertiary,
          BadgeColorKey.error => scheme.error,
          BadgeColorKey.variant => scheme.outline,
        };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Color',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontSize: 11,
                ),
          ),
          const SizedBox(width: 6),
          for (final key in BadgeColorKey.values) ...[
            InkWell(
              onTap: () => onSelected(key),
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
              child: Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: swatchFor(key),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected == key
                        ? scheme.onSurface
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: selected == key
                    ? const Icon(Symbols.check, size: 12, color: Colors.white)
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CreateSectionCard extends StatelessWidget {
  const _CreateSectionCard({
    required this.title,
    this.preserveTitleCase = false,
    this.trailing,
    this.trailingWidget,
    required this.child,
  });

  final String title;
  final bool preserveTitleCase;
  final String? trailing;
  final Widget? trailingWidget;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SurfaceCard(
      padding: EdgeInsets.zero,
      borderRadius: VarsityCobaltRadii.lg,
      borderColor: scheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              VarsityCobaltSpacing.gutterMd,
              8,
              VarsityCobaltSpacing.gutterMd,
              7,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: preserveTitleCase
                        ? textTheme.titleMedium?.copyWith(fontSize: 13.5)
                        : VarsityCobaltTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontSize: 10,
                            letterSpacing: 0.7,
                          ),
                  ),
                ),
                if (trailingWidget != null) ...[
                  const SizedBox(width: 8),
                  trailingWidget!,
                ] else if (trailing != null) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      trailing!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.28),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: child,
          ),
        ],
      ),
    );
  }
}
