import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/providers.dart';
import '../../domain/models/competition.dart';
import '../../domain/models/football_events.dart';
import '../../domain/models/game_definition.dart';
import '../../domain/models/player.dart';
import '../../domain/models/validation_result.dart';
import '../../domain/services/schedule_generator.dart';
import '../../games/football/football_models.dart';
import '../../games/football/football_module.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
import '../../ui/widgets/glass_app_bar.dart';
import '../../ui/widgets/participant_avatar.dart';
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
  const CreateCompetitionScreen({super.key, this.initialGameId});

  final String? initialGameId;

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

  String _selectedGameId = FootballModule.gameSlug;
  String _customScoreUnit = 'Points';
  CompetitionFormat _format = CompetitionFormat.league;
  KnockoutNineStrategy _nineStrategy = KnockoutNineStrategy.playInForEighth;
  String? _playInPlayer1Id;
  String? _playInPlayer2Id;
  String? _extraPlayerId;
  bool _hasConfirmedOddChoice = false;
  int? _scoreLockHours = 12;
  int _groupsKoCutoff = 4;
  String? _selectedLogoKey;
  String? _customLogoPath;
  BadgeColorKey _inlineColor = BadgeColorKey.primary;
  final List<_DraftParticipant> _participants = [];
  final List<_DraftSquadMember> _draftSquad = [];
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isTeamSport => _selectedGameId == FootballTeamModule.gameSlug;

  String get _aliasFieldLabel => switch (_selectedGameId) {
        TekkenModule.gameSlug => 'Fighter / Character label (optional)',
        WweModule.gameSlug => 'Superstar / Faction label (optional)',
        Custom1v1Module.gameSlug => 'Team / Character label (optional)',
        _ => 'Club / Team label (optional)',
      };

  String get _aliasFieldHint => switch (_selectedGameId) {
        TekkenModule.gameSlug => 'e.g. Fighter A / Style',
        WweModule.gameSlug => 'e.g. Wrestler A / Team',
        Custom1v1Module.gameSlug => 'e.g. Team Red / Character',
        _ => 'e.g. Northside Club',
      };

  @override
  void initState() {
    super.initState();
    if (widget.initialGameId != null) {
      _selectedGameId = widget.initialGameId!;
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final gamesAsync = ref.watch(gamesCatalogueProvider);
    final existingPlayersAsync = ref.watch(activePlayersProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: 'Create tournament',
        subtitle: 'Format, rules & players',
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
              child: Text(
                _errorMessage!,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onErrorContainer),
              ),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          ],

          // Sport selector
          gamesAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Error loading games: $e'),
            data: (games) {
              final activeGames = games.where((g) => g.isActive).toList();
              return DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: activeGames.any((g) => g.id == _selectedGameId)
                    ? _selectedGameId
                    : activeGames.firstOrNull?.id,
                decoration: const InputDecoration(
                  labelText: 'Game / Sport',
                  border: OutlineInputBorder(),
                ),
                items: activeGames
                    .map(
                      (g) => DropdownMenuItem(
                        value: g.id,
                        child: Text(
                          g.id == FootballTeamModule.gameSlug
                              ? 'Football (Team Squads)'
                              : g.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null && value != _selectedGameId) {
                    final wasTeam = _isTeamSport;
                    final willBeTeam = value == FootballTeamModule.gameSlug;
                    setState(() {
                      _selectedGameId = value;
                      if (wasTeam != willBeTeam) {
                        _participants.clear();
                        _draftSquad.clear();
                        _playInPlayer1Id = null;
                        _playInPlayer2Id = null;
                        _extraPlayerId = null;
                        _hasConfirmedOddChoice = false;
                      }
                    });
                  }
                },
              );
            },
          ),
          if (_selectedGameId == Custom1v1Module.gameSlug) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            TextField(
              controller: _customGameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Game Title (optional)',
                hintText: 'e.g. Table Tennis, Boxing, Console Football',
                border: OutlineInputBorder(),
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
              children: ['Points', 'Goals', 'Rounds', 'Sets'].map((unit) {
                return ChoiceChip(
                  label: Text(unit),
                  selected: _customScoreUnit == unit,
                  onSelected: (_) => setState(() => _customScoreUnit = unit),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),

          // Tournament Logo + Name Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Tooltip(
                message: 'Choose tournament logo',
                child: InkWell(
                  onTap: () async {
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
                  },
                  borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      TournamentLogo(
                        logoKey: _selectedLogoKey,
                        customLogoPath: _customLogoPath,
                        fallbackIcon: Symbols.emoji_events,
                        size: 52,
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
                            border: Border.all(color: scheme.outlineVariant),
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
                  decoration: const InputDecoration(
                    labelText: 'Tournament Name',
                    hintText: 'e.g. Weekend Champions Cup',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterLg),

          // Format Selector (League vs Groups+Knockout vs Knockout)
          Text(
            'Competition format',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          SegmentedButton<CompetitionFormat>(
            segments: CompetitionFormat.values
                .map(
                  (f) => ButtonSegment(
                    value: f,
                    label: Text(switch (f) {
                      CompetitionFormat.league => 'League',
                      CompetitionFormat.groupsKnockout => 'Groups + KO',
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
          const SizedBox(height: VarsityCobaltSpacing.gutterLg),

          if (_format == CompetitionFormat.knockout &&
              (_participants.length == 5 || _participants.length == 9)) ...[
            _buildOddKnockoutCard(context),
            const SizedBox(height: VarsityCobaltSpacing.gutterLg),
          ] else if (_format == CompetitionFormat.knockout &&
              _isNonPowerOfTwo(_participants.length)) ...[
            _buildGeneralOddKnockoutBanner(context),
            const SizedBox(height: VarsityCobaltSpacing.gutterLg),
          ],

          // Scoring Config (when standings table applies)
          if (_format.hasStandingsTable) ...[
            Text(
              'Points & table rules',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _winPtsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Win pts',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                Expanded(
                  child: TextField(
                    controller: _drawPtsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Draw pts',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                Expanded(
                  child: TextField(
                    controller: _lossPtsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Loss pts',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            if (_format == CompetitionFormat.groupsKnockout) ...[
              Text(
                'Knockout round after groups',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterXs),
              Text(
                _participants.length >= 8
                    ? 'Choose how far back the knockout bracket starts after group play.'
                    : 'Final or Semi-Finals available now. Add 8+ players to unlock Quarter-Finals (${_participants.length}/8).',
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
                    onSelected: (_) => setState(() => _groupsKoCutoff = 2),
                  ),
                  ChoiceChip(
                    label: const Text('Semi-Finals (Top 4)'),
                    selected:
                        _groupsKoCutoff == 4 ||
                        (_groupsKoCutoff == 8 && _participants.length < 8),
                    onSelected: (_) => setState(() => _groupsKoCutoff = 4),
                  ),
                  ChoiceChip(
                    label: Text(
                      _participants.length >= 8
                          ? 'Quarter-Finals (Top 8)'
                          : 'Quarter-Finals (8+)',
                    ),
                    selected: _groupsKoCutoff == 8 && _participants.length >= 8,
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
                decoration: const InputDecoration(
                  labelText: 'Qualification Cutoff (Top N, optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: VarsityCobaltSpacing.gutterLg),
          ],

          // Score lock after completion (default 12h)
          Text(
            'Lock scores after completion',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          Text(
            'Prevents accidental score changes after tournament ends (name stays editable).',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Wrap(
            spacing: VarsityCobaltSpacing.gutterSm,
            runSpacing: VarsityCobaltSpacing.gutterXs,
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
                  selected: _scoreLockHours == option.hours,
                  onSelected: (_) =>
                      setState(() => _scoreLockHours = option.hours),
                ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterLg),

          // Inline Player / Team Squad Entry
          Row(
            children: [
              Expanded(
                child: Text(
                  _isTeamSport
                      ? 'Add teams (${_participants.length} teams)'
                      : 'Add players (${_participants.length} selected)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (_participants.length >= 2)
                TextButton.icon(
                  onPressed: _shuffleParticipants,
                  icon: const Icon(Symbols.shuffle, size: 16),
                  label: const Text('Shuffle'),
                ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          if (_isTeamSport)
            _buildTeamSquadBuilderCard(context, scheme, existingPlayersAsync)
          else ...[
            Container(
              padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _inlinePlayerCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'New player name',
                      hintText: 'e.g. Rishav',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addInlinePlayer(),
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                  TextField(
                    controller: _inlineAliasCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: _aliasFieldLabel,
                      hintText: _aliasFieldHint,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addInlinePlayer(),
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                  Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: BadgeColorKey.values.map((key) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(key.value),
                                  selected: _inlineColor == key,
                                  onSelected: (_) =>
                                      setState(() => _inlineColor = key),
                                ),
                              );
                            }).toList(),
                          ),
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
                ],
              ),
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
                      Text(
                        'Or pick existing local players',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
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
                                _participants.add(
                                  _DraftParticipant(
                                    player: player,
                                    isNewPlayer: false,
                                    groupLabel: _participants.length.isEven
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

          // Selected Participants / Teams List
          if (_participants.isNotEmpty) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            ..._participants.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              final squadText = item.squadMembers
                  .map((m) => m.player.displayName)
                  .join(', ');
              return Padding(
                padding: const EdgeInsets.only(
                  bottom: VarsityCobaltSpacing.gutterSm,
                ),
                child: Material(
                  color: scheme.surfaceContainerLowest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                  child: ListTile(
                    onTap: () => _isTeamSport
                        ? _editTeamSquadDialog(idx)
                        : _editParticipantAliasDialog(idx),
                    leading: ParticipantAvatar(
                      shortCode: _isTeamSport
                          ? Player.deriveShortCode(item.entryTitle)
                          : item.player.shortCode,
                      colorKey: item.player.badgeColorKey,
                      avatarKey: _isTeamSport ? null : item.player.avatarKey,
                    ),
                    title: Text(
                      item.entryTitle,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: _isTeamSport
                        ? Text(
                            '${item.squadMembers.length} players · $squadText',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          )
                        : Text(
                            item.displayAlias ?? 'Tap to add team / club',
                            style: TextStyle(
                              color: item.displayAlias != null
                                  ? scheme.onSurfaceVariant
                                  : scheme.primary,
                            ),
                          ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_format == CompetitionFormat.groupsKnockout)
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
                                setState(() => item.groupLabel = val);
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
                ),
              );
            }),
          ],

          const SizedBox(height: VarsityCobaltSpacing.gutterLg),
          FilledButton(
            onPressed: _isSaving ? null : _submitCompetition,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _isSaving
                    ? 'Creating...'
                    : 'Create Tournament & Generate Fixtures',
              ),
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
      setState(() => _errorMessage = 'Enter a player name before adding.');
      return;
    }

    final duplicate = _participants.any(
      (p) => p.player.displayName.toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      setState(() => _errorMessage = '$name is already in this tournament.');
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
    return Container(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _teamNameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Team Name',
              hintText: 'e.g. Northside FC',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: BadgeColorKey.values.map((key) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(key.value),
                    selected: _inlineColor == key,
                    onSelected: (_) => setState(() => _inlineColor = key),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inlinePlayerCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Add squad player',
                    hintText: 'e.g. Atul',
                    border: OutlineInputBorder(),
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
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          FilledButton.tonalIcon(
            onPressed: _addTeamFromBuilder,
            icon: const Icon(Symbols.group_add, size: 18),
            label: const Text('Add Team'),
          ),
        ],
      ),
    );
  }

  void _addInlineSquadPlayer() {
    final name = _inlinePlayerCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = 'Enter a squad player name first.');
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
      setState(() => _errorMessage = '$name is already on a team.');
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
      _draftSquad.add(_DraftSquadMember(player: newPlayer, isNewPlayer: true));
      _inlinePlayerCtrl.clear();
    });
  }

  void _addTeamFromBuilder() {
    final teamName = _teamNameCtrl.text.trim();
    if (teamName.isEmpty) {
      setState(() => _errorMessage = 'Enter a team name before adding.');
      return;
    }
    if (_draftSquad.isEmpty) {
      setState(
        () => _errorMessage = 'Add at least 1 squad player for $teamName.',
      );
      return;
    }
    final dupTeam = _participants.any(
      (p) => p.entryTitle.toLowerCase() == teamName.toLowerCase(),
    );
    if (dupTeam) {
      setState(() => _errorMessage = '$teamName is already added.');
      return;
    }
    final captain = _draftSquad.first;
    final teamColorPlayer = captain.player.copyWith(
      badgeColorKey: _inlineColor,
    );
    final updatedMembers = [
      _DraftSquadMember(
        player: captain.isNewPlayer ? teamColorPlayer : captain.player,
        isNewPlayer: captain.isNewPlayer,
      ),
      ..._draftSquad.skip(1),
    ];

    setState(() {
      _errorMessage = null;
      _participants.add(
        _DraftParticipant(
          player: updatedMembers.first.player,
          isNewPlayer: updatedMembers.first.isNewPlayer,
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
                      decoration: const InputDecoration(
                        labelText: 'Team Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: playerCtrl,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Add player to squad',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                        FilledButton.tonal(
                          onPressed: () {
                            final name = playerCtrl.text.trim();
                            if (name.isEmpty) return;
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
                        if (teamCtrl.text.trim().isEmpty || members.isEmpty) {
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
        item.displayAlias = teamCtrl.text.trim();
        item.squadMembers = members;
        item.player = members.first.player;
        item.isNewPlayer = members.first.isNewPlayer;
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

  Future<void> _submitCompetition() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = 'Tournament name is required.');
      return;
    }
    if (_participants.length < 2) {
      setState(
        () => _errorMessage = _isTeamSport
            ? 'Add at least 2 teams to start.'
            : 'Add at least 2 players to start.',
      );
      return;
    }

    if (_format == CompetitionFormat.knockout &&
        (_participants.length == 5 || _participants.length == 9) &&
        !_hasConfirmedOddChoice) {
      final proceed = await _promptOddKnockoutDecision(context);
      if (!proceed || !mounted) return;
    }

    final winPts = double.tryParse(_winPtsCtrl.text.trim()) ?? 3;
    final drawPts = double.tryParse(_drawPtsCtrl.text.trim()) ?? 1;
    final lossPts = double.tryParse(_lossPtsCtrl.text.trim()) ?? 0;
    final cutoff = _format == CompetitionFormat.groupsKnockout
        ? (_groupsKoCutoff == 8 && _participants.length < 8
              ? 4
              : _groupsKoCutoff)
        : int.tryParse(_cutoffCtrl.text.trim());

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

      final customGameName = _selectedGameId == Custom1v1Module.gameSlug
          ? _customGameCtrl.text.trim()
          : '';
      final scoringConfig = FootballScoringConfig(
        winPoints: winPts,
        drawPoints: drawPts,
        lossPoints: lossPts,
        customGameName: customGameName.isEmpty ? null : customGameName,
        scoreUnit: _selectedGameId == Custom1v1Module.gameSlug
            ? _customScoreUnit
            : null,
      ).toJson()
        ..['scoreLockHours'] = _scoreLockHours
        ..addAll({
          if (_selectedLogoKey != null) 'logoKey': _selectedLogoKey,
          if (_customLogoPath != null) 'customLogoPath': _customLogoPath,
        });

      final compParticipants = <CompetitionParticipant>[
        for (var i = 0; i < _participants.length; i++)
          CompetitionParticipant(
            id: uuid.v4(),
            competitionId: compId,
            playerId: _participants[i].player.id,
            displayAlias: _participants[i].displayAlias,
            groupLabel: _format == CompetitionFormat.groupsKnockout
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

      if (_format == CompetitionFormat.knockout &&
          (compParticipants.length == 5 || compParticipants.length == 9)) {
        final cpByPlayerId = {
          for (final cp in compParticipants) cp.playerId: cp.id,
        };
        final p1Id =
            _playInPlayer1Id ??
            _participants[_participants.length - 2].player.id;
        final p2Id = _playInPlayer2Id ?? _participants.last.player.id;
        final extraId = _extraPlayerId ?? _participants.last.player.id;
        if (_nineStrategy == KnockoutNineStrategy.playInForEighth &&
            p1Id == p2Id) {
          throw const DomainValidationException(
            'Select two different players for the Play-In match.',
          );
        }
        scoringConfig['knockoutConfig'] = KnockoutBracketConfig(
          nineStrategy: _nineStrategy,
          playInParticipant1Id: cpByPlayerId[p1Id],
          playInParticipant2Id: cpByPlayerId[p2Id],
          extraParticipantId: cpByPlayerId[extraId],
        ).toJson();
      }

      final competition = Competition(
        id: compId,
        gameId: _selectedGameId,
        name: name,
        format: _format,
        status: CompetitionStatus.active,
        qualificationCutoff: _format.hasStandingsTable ? cutoff : null,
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
            content: Text('Created "$name" with ${generated.length} fixtures.'),
          ),
        );
        context.pop();
      }
    } on DomainValidationException catch (e) {
      setState(() => _errorMessage = e.message);
    } catch (e) {
      setState(() => _errorMessage = 'Failed to create tournament: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  bool _isNonPowerOfTwo(int n) {
    if (n < 3) return false;
    return (n & (n - 1)) != 0;
  }

  Future<bool> _promptOddKnockoutDecision(BuildContext context) async {
    final count = _participants.length;
    final targetSlot = count == 5 ? '#4' : '#8';
    final baseRound = count == 5 ? 'Semis (4 players)' : 'Quarters (8 players)';
    var modalStrategy = _nineStrategy;
    var modalP1 =
        _playInPlayer1Id != null &&
            _participants.any((d) => d.player.id == _playInPlayer1Id)
        ? _playInPlayer1Id!
        : _participants[count - 2].player.id;
    var modalP2 =
        _playInPlayer2Id != null &&
            _participants.any((d) => d.player.id == _playInPlayer2Id)
        ? _playInPlayer2Id!
        : _participants.last.player.id;
    var modalExtra =
        _extraPlayerId != null &&
            _participants.any((d) => d.player.id == _extraPlayerId)
        ? _extraPlayerId!
        : _participants.last.player.id;

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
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
                      '$count players in Knockout — choose how to proceed',
                      style: Theme.of(sheetCtx).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                    Text(
                      'Pick one of these 3 ways to handle the extra player without awkward byes:',
                      style: Theme.of(sheetCtx).textTheme.bodySmall,
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(sheetCtx).pop('league'),
                      icon: const Icon(Symbols.swap_horiz, size: 18),
                      label: const Text(
                        '1. Change to League Mode (Round-Robin)',
                      ),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                    RadioGroup<KnockoutNineStrategy>(
                      groupValue: modalStrategy,
                      onChanged: (v) {
                        if (v != null) setSheetState(() => modalStrategy = v);
                      },
                      child: Column(
                        children: [
                          RadioListTile<KnockoutNineStrategy>(
                            contentPadding: EdgeInsets.zero,
                            value: KnockoutNineStrategy.playInForEighth,
                            title: Text(
                              '2. Play-In match to decide $targetSlot',
                            ),
                            subtitle: Text(
                              'Pick 2 players for an extra match before $baseRound.',
                            ),
                          ),
                          if (modalStrategy ==
                              KnockoutNineStrategy.playInForEighth)
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    isExpanded: true,
                                    initialValue: modalP1,
                                    decoration: const InputDecoration(
                                      labelText: 'Play-In 1',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: _participants
                                        .map(
                                          (d) => DropdownMenuItem(
                                            value: d.player.id,
                                            child: Text(
                                              d.entryTitle,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setSheetState(() => modalP1 = v);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(
                                  width: VarsityCobaltSpacing.gutterSm,
                                ),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    isExpanded: true,
                                    initialValue: modalP2,
                                    decoration: const InputDecoration(
                                      labelText: 'Play-In 2',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: _participants
                                        .map(
                                          (d) => DropdownMenuItem(
                                            value: d.player.id,
                                            child: Text(
                                              d.entryTitle,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setSheetState(() => modalP2 = v);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          RadioListTile<KnockoutNineStrategy>(
                            contentPadding: EdgeInsets.zero,
                            value: KnockoutNineStrategy.bestWinnerVsExtra,
                            title: const Text(
                              '3. Knockout + Top-Scoring Winner vs Extra',
                            ),
                            subtitle: Text(
                              '$baseRound play normally; the winner with most goals faces the Extra Player.',
                            ),
                          ),
                          if (modalStrategy ==
                              KnockoutNineStrategy.bestWinnerVsExtra)
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: modalExtra,
                              decoration: const InputDecoration(
                                labelText: 'Extra Player',
                                border: OutlineInputBorder(),
                              ),
                              items: _participants
                                  .map(
                                    (d) => DropdownMenuItem(
                                      value: d.player.id,
                                      child: Text(
                                        d.entryTitle,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setSheetState(() => modalExtra = v);
                                }
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                    FilledButton(
                      onPressed: () {
                        if (modalStrategy ==
                                KnockoutNineStrategy.playInForEighth &&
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
        _hasConfirmedOddChoice = true;
      });
      return true;
    }
    return false;
  }

  Widget _buildGeneralOddKnockoutBanner(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = _participants.length;
    return Material(
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        side: BorderSide(color: scheme.primary),
      ),
      child: Padding(
        padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$count players in Knockout — top seeds receive Round-1 byes, or switch to League mode.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            OutlinedButton.icon(
              onPressed: () =>
                  setState(() => _format = CompetitionFormat.league),
              icon: const Icon(Symbols.swap_horiz, size: 18),
              label: const Text('Change to League Mode (Round-Robin)'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOddKnockoutCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final count = _participants.length;
    final targetSlot = count == 5 ? '#4' : '#8';
    final baseRound = count == 5 ? 'Semis' : 'Quarters';
    final p1 =
        _playInPlayer1Id != null &&
            _participants.any((d) => d.player.id == _playInPlayer1Id)
        ? _playInPlayer1Id!
        : _participants[count - 2].player.id;
    final p2 =
        _playInPlayer2Id != null &&
            _participants.any((d) => d.player.id == _playInPlayer2Id)
        ? _playInPlayer2Id!
        : _participants.last.player.id;
    final extra =
        _extraPlayerId != null &&
            _participants.any((d) => d.player.id == _extraPlayerId)
        ? _extraPlayerId!
        : _participants.last.player.id;

    return Material(
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        side: BorderSide(color: scheme.primary),
      ),
      child: Padding(
        padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Symbols.info, size: 18, color: scheme.primary),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                Expanded(
                  child: Text(
                    '$count players in Knockout — choose how to proceed',
                    style: textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _format = CompetitionFormat.league;
                  _hasConfirmedOddChoice = true;
                });
              },
              icon: const Icon(Symbols.swap_horiz, size: 18),
              label: const Text('Change to League Mode (Round-Robin)'),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterSm),
            RadioGroup<KnockoutNineStrategy>(
              groupValue: _nineStrategy,
              onChanged: (v) {
                if (v != null) {
                  setState(() {
                    _nineStrategy = v;
                    _hasConfirmedOddChoice = true;
                  });
                }
              },
              child: Column(
                children: [
                  RadioListTile<KnockoutNineStrategy>(
                    contentPadding: EdgeInsets.zero,
                    value: KnockoutNineStrategy.playInForEighth,
                    title: Text('Play-In match to decide $targetSlot'),
                    subtitle: Text(
                      'Pick 2 players for an extra match before $baseRound.',
                    ),
                  ),
                  if (_nineStrategy ==
                      KnockoutNineStrategy.playInForEighth) ...[
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: p1,
                            decoration: const InputDecoration(
                              labelText: 'Play-In 1',
                              border: OutlineInputBorder(),
                            ),
                            items: _participants
                                .map(
                                  (d) => DropdownMenuItem(
                                    value: d.player.id,
                                    child: Text(
                                      d.entryTitle,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() {
                              _playInPlayer1Id = v;
                              _hasConfirmedOddChoice = true;
                            }),
                          ),
                        ),
                        const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: p2,
                            decoration: const InputDecoration(
                              labelText: 'Play-In 2',
                              border: OutlineInputBorder(),
                            ),
                            items: _participants
                                .map(
                                  (d) => DropdownMenuItem(
                                    value: d.player.id,
                                    child: Text(
                                      d.entryTitle,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() {
                              _playInPlayer2Id = v;
                              _hasConfirmedOddChoice = true;
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                  ],
                  RadioListTile<KnockoutNineStrategy>(
                    contentPadding: EdgeInsets.zero,
                    value: KnockoutNineStrategy.bestWinnerVsExtra,
                    title: const Text('Knockout + Top-Scoring Winner vs Extra'),
                    subtitle: Text(
                      '$baseRound play normally; the winner with most goals faces the Extra Player.',
                    ),
                  ),
                  if (_nineStrategy == KnockoutNineStrategy.bestWinnerVsExtra)
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: extra,
                      decoration: const InputDecoration(
                        labelText: 'Extra Player (joins next round)',
                        border: OutlineInputBorder(),
                      ),
                      items: _participants
                          .map(
                            (d) => DropdownMenuItem(
                              value: d.player.id,
                              child: Text(
                                d.entryTitle,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() {
                        _extraPlayerId = v;
                        _hasConfirmedOddChoice = true;
                      }),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
