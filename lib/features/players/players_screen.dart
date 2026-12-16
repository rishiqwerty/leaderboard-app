import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/providers.dart';
import '../../domain/models/game_definition.dart';
import '../../domain/models/player.dart';
import '../../domain/models/player_career_stats.dart';
import '../../domain/models/validation_result.dart';
import '../../games/cricket/cricket_module.dart';
import '../../games/football/football_module.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
import '../../ui/widgets/game_icon.dart';
import '../../ui/widgets/glass_app_bar.dart';
import '../../ui/widgets/participant_avatar.dart';
import '../../ui/widgets/status_pill.dart';
import '../../ui/widgets/surface_card.dart';

enum _PlayersTab { directory, stats }

class PlayersScreen extends ConsumerStatefulWidget {
  const PlayersScreen({super.key});

  @override
  ConsumerState<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends ConsumerState<PlayersScreen> {
  _PlayersTab _activeTab = _PlayersTab.directory;
  bool _showArchived = false;
  String _searchQuery = '';
  String _selectedGameFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final playersAsync = ref.watch(allPlayersProvider);
    final careerStatsAsync = ref.watch(playerCareerStatsProvider);
    final gamesAsync = ref.watch(gamesCatalogueProvider);
    final careerById = {
      for (final item in careerStatsAsync.asData?.value ?? const <PlayerCareerSummary>[])
        item.player.id: item,
    };

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: 'Players directory',
        subtitle: _activeTab == _PlayersTab.stats
            ? 'Overall & per-game career stats'
            : 'Local profiles across competitions',
        leading: GlassCircleButton(
          icon: Symbols.arrow_back,
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
        actions: [
          GlassCircleButton(
            icon: Symbols.add,
            tooltip: 'Add player',
            filled: true,
            onPressed: () => _openPlayerEditor(context),
          ),
        ],
      ),
      body: SoftHeaderScrollBlend(
        topBarBottomPx:
            MediaQuery.paddingOf(context).top + GlassAppBar.barHeight,
        child: Column(
          children: [
            // SportsEye Underline Section Tabs (Directory | Stats)
            Padding(
              padding: EdgeInsets.fromLTRB(
                VarsityCobaltSpacing.pageMargin,
                GlassAppBar.screenTopPadding(context),
                VarsityCobaltSpacing.pageMargin,
                VarsityCobaltSpacing.gutterSm,
              ),
              child: _PlayersSectionTabs(
                selected: _activeTab,
                onChanged: (next) => setState(() => _activeTab = next),
              ),
            ),

            if (_activeTab == _PlayersTab.stats)
              Expanded(
                child: _PlayerStatsDirectoryTab(
                  careerStatsAsync: careerStatsAsync,
                  gamesAsync: gamesAsync,
                  selectedGameId: _selectedGameFilter,
                  onSelectGame: (id) => setState(() => _selectedGameFilter = id),
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  VarsityCobaltSpacing.pageMargin,
                  VarsityCobaltSpacing.gutterXs,
                  VarsityCobaltSpacing.pageMargin,
                  VarsityCobaltSpacing.gutterSm,
                ),
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search players...',
                        prefixIcon: const Icon(Symbols.search, size: 20),
                        filled: true,
                        fillColor: scheme.surfaceContainerLowest,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: VarsityCobaltSpacing.gutterMd,
                          vertical: VarsityCobaltSpacing.gutterSm,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            VarsityCobaltRadii.standard,
                          ),
                          borderSide: BorderSide(color: scheme.outlineVariant),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            VarsityCobaltRadii.standard,
                          ),
                          borderSide: BorderSide(color: scheme.outlineVariant),
                        ),
                      ),
                      onChanged: (value) =>
                          setState(() => _searchQuery = value.trim().toLowerCase()),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                    Row(
                      children: [
                        FilterChip(
                          label: const Text('Active'),
                          selected: !_showArchived,
                          onSelected: (_) =>
                              setState(() => _showArchived = false),
                        ),
                        const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                        FilterChip(
                          label: const Text('Show archived'),
                          selected: _showArchived,
                          onSelected: (_) =>
                              setState(() => _showArchived = true),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: playersAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(
                        VarsityCobaltSpacing.gutterLg,
                      ),
                      child: Text('Could not load players: $err'),
                    ),
                  ),
                  data: (players) {
                    final filtered = players.where((p) {
                      if (!_showArchived && p.isArchived) return false;
                      if (_searchQuery.isEmpty) return true;
                      return p.displayName.toLowerCase().contains(_searchQuery) ||
                          p.shortCode.toLowerCase().contains(_searchQuery);
                    }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(
                            VarsityCobaltSpacing.gutterXl,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Symbols.group,
                                size: 40,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(
                                height: VarsityCobaltSpacing.gutterMd,
                              ),
                              Text(
                                _searchQuery.isNotEmpty
                                    ? 'No matching players'
                                    : 'No players added yet',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(
                                height: VarsityCobaltSpacing.gutterXs,
                              ),
                              Text(
                                'Add local players here or directly while creating a tournament.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                              const SizedBox(
                                height: VarsityCobaltSpacing.gutterLg,
                              ),
                              FilledButton.icon(
                                onPressed: () => _openPlayerEditor(context),
                                icon: const Icon(Symbols.add, size: 18),
                                label: const Text('Add Player'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // Top Winners strip (only when real wins/titles exist).
                    final topWinners = (careerStatsAsync.asData?.value ??
                            const <PlayerCareerSummary>[])
                        .where(
                          (s) =>
                              !s.player.isArchived &&
                              (s.overall.wins > 0 || s.overall.titlesWon > 0),
                        )
                        .toList()
                      ..sort(_compareOverallWinners);
                    final topWinnerPlayerId =
                        topWinners.isNotEmpty ? topWinners.first.player.id : null;

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        VarsityCobaltSpacing.pageMargin,
                        VarsityCobaltSpacing.gutterXs,
                        VarsityCobaltSpacing.pageMargin,
                        VarsityCobaltSpacing.gutterXl,
                      ),
                      itemCount:
                          filtered.length + (topWinners.isNotEmpty ? 1 : 0),
                      itemBuilder: (context, rawIndex) {
                        if (topWinners.isNotEmpty && rawIndex == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: VarsityCobaltSpacing.gutterMd,
                            ),
                            child: _DirectoryTopWinnersBanner(
                              winners: topWinners.take(3).toList(),
                              onOpenStats: () => setState(
                                () => _activeTab = _PlayersTab.stats,
                              ),
                            ),
                          );
                        }
                        final index =
                            topWinners.isNotEmpty ? rawIndex - 1 : rawIndex;
                        final player = filtered[index];
                        final career = careerById[player.id]?.overall;
                        final isTopWinner =
                            topWinnerPlayerId != null &&
                            player.id == topWinnerPlayerId;
                        final hasStats =
                            career != null &&
                            (career.matchesPlayed > 0 ||
                                career.titlesWon > 0);
                        final subtitleParts = <String>[
                          'Code: ${player.shortCode}',
                          if (hasStats) '${career.wins}W-${career.losses}L',
                          if (career != null && career.titlesWon > 0)
                            '${career.titlesWon} ${career.titlesWon == 1 ? 'title' : 'titles'}',
                        ];

                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: VarsityCobaltSpacing.gutterSm,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(
                                VarsityCobaltRadii.md,
                              ),
                              border: Border.all(
                                color: isTopWinner
                                    ? scheme.secondary.withValues(alpha: 0.65)
                                    : scheme.outlineVariant,
                              ),
                            ),
                            child: ListTile(
                              leading: Tooltip(
                                message: 'Change profile image',
                                child: InkWell(
                                  onTap: () =>
                                      _openAvatarPicker(context, player),
                                  customBorder: const CircleBorder(),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      ParticipantAvatar(
                                        shortCode: player.shortCode,
                                        colorKey: player.badgeColorKey,
                                        avatarKey: player.avatarKey,
                                        size: 40,
                                      ),
                                      Positioned(
                                        right: -2,
                                        bottom: -2,
                                        child: Container(
                                          width: 16,
                                          height: 16,
                                          decoration: BoxDecoration(
                                            color: scheme.surfaceContainerLowest,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: scheme.outlineVariant,
                                            ),
                                          ),
                                          child: Icon(
                                            Symbols.photo_camera,
                                            size: 10,
                                            color: scheme.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              title: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      player.displayName,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  if (isTopWinner) ...[
                                    const SizedBox(
                                      width: VarsityCobaltSpacing.gutterXs,
                                    ),
                                    const StatusPill(
                                      label: 'Most Wins',
                                      tone: StatusPillTone.success,
                                    ),
                                  ],
                                  if (player.isArchived) ...[
                                    const SizedBox(
                                      width: VarsityCobaltSpacing.gutterSm,
                                    ),
                                    const StatusPill(label: 'Archived'),
                                  ],
                                ],
                              ),
                              subtitle: Text(
                                subtitleParts.join(' · '),
                                style: VarsityCobaltTypography.monoSm.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (action) => _handlePlayerAction(
                                  context,
                                  player,
                                  action,
                                ),
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'avatar',
                                    child: Text('Change profile image'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'archive',
                                    child: Text(
                                      player.isArchived ? 'Restore' : 'Archive',
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete if unused'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _handlePlayerAction(
    BuildContext context,
    Player player,
    String action,
  ) async {
    final repo = ref.read(playerRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);

    switch (action) {
      case 'avatar':
        await _openAvatarPicker(context, player);
      case 'edit':
        await _openPlayerEditor(context, existing: player);
      case 'archive':
        await repo.setArchived(player.id, archived: !player.isArchived);
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              player.isArchived
                  ? '${player.displayName} restored.'
                  : '${player.displayName} archived.',
            ),
          ),
        );
      case 'delete':
        try {
          await repo.deletePlayerIfUnused(player.id);
          messenger.showSnackBar(
            SnackBar(content: Text('${player.displayName} deleted.')),
          );
        } on DomainValidationException catch (e) {
          messenger.showSnackBar(SnackBar(content: Text(e.message)));
        }
    }
  }

  Future<void> _openAvatarPicker(BuildContext context, Player player) async {
    final messenger = ScaffoldMessenger.of(context);
    var selectedAvatarKey = player.avatarKey;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            Future<void> applySelection(String? nextAvatarKey) async {
              setSheetState(() => selectedAvatarKey = nextAvatarKey);
              final updated = player.copyWith(
                avatarKey: nextAvatarKey,
                clearAvatarKey: nextAvatarKey == null,
                updatedAt: DateTime.now().toUtc(),
              );
              await ref.read(playerRepositoryProvider).savePlayer(updated);
              if (sheetContext.mounted) {
                Navigator.of(sheetContext).pop();
              }
              final chosen = PredefinedPlayerAvatar.findByKey(nextAvatarKey);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    chosen == null
                        ? 'Switched ${player.displayName} back to initials badge.'
                        : 'Updated ${player.displayName}\'s profile image to ${chosen.label}.',
                  ),
                ),
              );
            }

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  VarsityCobaltSpacing.pageMargin,
                  VarsityCobaltSpacing.gutterXs,
                  VarsityCobaltSpacing.pageMargin,
                  VarsityCobaltSpacing.gutterLg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        ParticipantAvatar(
                          shortCode: player.shortCode,
                          colorKey: player.badgeColorKey,
                          avatarKey: selectedAvatarKey,
                          size: 44,
                        ),
                        const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Choose profile image',
                                style: Theme.of(sheetContext)
                                    .textTheme
                                    .titleLarge,
                              ),
                              Text(
                                player.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(sheetContext)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: VarsityCobaltSpacing.gutterSm,
                      crossAxisSpacing: VarsityCobaltSpacing.gutterSm,
                      childAspectRatio: 0.96,
                      children: [
                        _AvatarPresetTile(
                          label: 'Initials',
                          selected: selectedAvatarKey == null,
                          avatar: ParticipantAvatar(
                            shortCode: player.shortCode,
                            colorKey: player.badgeColorKey,
                            size: 48,
                          ),
                          onTap: () => applySelection(null),
                        ),
                        for (final preset in PredefinedPlayerAvatar.presets)
                          _AvatarPresetTile(
                            label: preset.label,
                            selected: selectedAvatarKey == preset.key,
                            avatar: ParticipantAvatar(
                              shortCode: player.shortCode,
                              colorKey: player.badgeColorKey,
                              avatarKey: preset.key,
                              size: 48,
                            ),
                            onTap: () => applySelection(preset.key),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openPlayerEditor(BuildContext context, {Player? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.displayName ?? '');
    final codeCtrl = TextEditingController(text: existing?.shortCode ?? '');
    var selectedColor = existing?.badgeColorKey ?? BadgeColorKey.primary;
    var selectedAvatarKey = existing?.avatarKey;
    String? errorText;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final previewCode = codeCtrl.text.trim().isEmpty
                ? Player.deriveShortCode(
                    nameCtrl.text.trim().isEmpty
                        ? (existing?.displayName ?? 'PL')
                        : nameCtrl.text,
                  )
                : codeCtrl.text.trim().toUpperCase();

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                VarsityCobaltSpacing.pageMargin,
                VarsityCobaltSpacing.gutterSm,
                VarsityCobaltSpacing.pageMargin,
                MediaQuery.of(sheetContext).viewInsets.bottom +
                    VarsityCobaltSpacing.gutterLg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ParticipantAvatar(
                        shortCode: previewCode,
                        colorKey: selectedColor,
                        avatarKey: selectedAvatarKey,
                        size: 44,
                      ),
                      const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                      Text(
                        existing == null ? 'New player' : 'Edit player',
                        style: Theme.of(sheetContext).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                  TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Player / Team Name',
                      errorText: errorText,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      if (errorText != null) {
                        setSheetState(() => errorText = null);
                      } else {
                        setSheetState(() {});
                      }
                    },
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                  TextField(
                    controller: codeCtrl,
                    maxLength: 3,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Short Code (optional, e.g. DU)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setSheetState(() {}),
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                  Text(
                    'Profile image',
                    style: Theme.of(sheetContext).textTheme.labelLarge,
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                  SizedBox(
                    height: 82,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _InlineAvatarChoice(
                          label: 'Initials',
                          selected: selectedAvatarKey == null,
                          avatar: ParticipantAvatar(
                            shortCode: previewCode,
                            colorKey: selectedColor,
                            size: 42,
                          ),
                          onTap: () =>
                              setSheetState(() => selectedAvatarKey = null),
                        ),
                        for (final preset in PredefinedPlayerAvatar.presets)
                          _InlineAvatarChoice(
                            label: preset.label,
                            selected: selectedAvatarKey == preset.key,
                            avatar: ParticipantAvatar(
                              shortCode: previewCode,
                              colorKey: selectedColor,
                              avatarKey: preset.key,
                              size: 42,
                            ),
                            onTap: () => setSheetState(
                              () => selectedAvatarKey = preset.key,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                  Text(
                    'Badge color',
                    style: Theme.of(sheetContext).textTheme.labelLarge,
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                  Wrap(
                    spacing: VarsityCobaltSpacing.gutterSm,
                    children: BadgeColorKey.values.map((key) {
                      final selected = key == selectedColor;
                      return ChoiceChip(
                        label: Text(key.value.toUpperCase()),
                        selected: selected,
                        onSelected: (_) =>
                            setSheetState(() => selectedColor = key),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                  FilledButton(
                    onPressed: () async {
                      final trimmed = nameCtrl.text.trim();
                      if (trimmed.isEmpty) {
                        setSheetState(
                          () => errorText = 'Enter a player name.',
                        );
                        return;
                      }
                      final now = DateTime.now().toUtc();
                      final code = codeCtrl.text.trim().isEmpty
                          ? Player.deriveShortCode(trimmed)
                          : codeCtrl.text.trim().toUpperCase();

                      final player = existing == null
                          ? Player(
                              id: ref.read(uuidProvider).v4(),
                              displayName: trimmed,
                              shortCode: code,
                              badgeColorKey: selectedColor,
                              avatarKey: selectedAvatarKey,
                              isArchived: false,
                              createdAt: now,
                              updatedAt: now,
                            )
                          : existing.copyWith(
                              displayName: trimmed,
                              shortCode: code,
                              badgeColorKey: selectedColor,
                              avatarKey: selectedAvatarKey,
                              clearAvatarKey: selectedAvatarKey == null,
                              updatedAt: now,
                            );

                      await ref.read(playerRepositoryProvider).savePlayer(player);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    child: Text(
                      existing == null ? 'Save Player' : 'Update Player',
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _AvatarPresetTile extends StatelessWidget {
  const _AvatarPresetTile({
    required this.label,
    required this.selected,
    required this.avatar,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Widget avatar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
      child: AnimatedContainer(
        duration: VarsityCobaltMotion.stateChange,
        padding: const EdgeInsets.symmetric(
          horizontal: VarsityCobaltSpacing.gutterXs,
          vertical: VarsityCobaltSpacing.gutterSm,
        ),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.22)
              : scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  avatar,
                  const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VarsityCobaltTypography.labelSm.copyWith(
                      color: selected ? scheme.primary : scheme.onSurface,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Positioned(
                top: 0,
                right: 0,
                child: Icon(
                  Symbols.check_circle,
                  size: 16,
                  fill: 1,
                  color: scheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InlineAvatarChoice extends StatelessWidget {
  const _InlineAvatarChoice({
    required this.label,
    required this.selected,
    required this.avatar,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Widget avatar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: VarsityCobaltSpacing.gutterSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        child: Container(
          width: 70,
          padding: const EdgeInsets.symmetric(
            horizontal: VarsityCobaltSpacing.gutterXs,
            vertical: VarsityCobaltSpacing.gutterXs,
          ),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer.withValues(alpha: 0.22)
                : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              avatar,
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VarsityCobaltTypography.labelSm.copyWith(
                  fontSize: 10,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

int _compareOverallWinners(PlayerCareerSummary a, PlayerCareerSummary b) =>
    _compareGameStats(a.overall, b.overall, a.player.displayName, b.player.displayName);

int _compareGameStats(
  PlayerGameStats a,
  PlayerGameStats b,
  String nameA,
  String nameB,
) {
  final w = b.wins.compareTo(a.wins);
  if (w != 0) return w;
  final t = b.titlesWon.compareTo(a.titlesWon);
  if (t != 0) return t;
  final wr = b.winRatePct.compareTo(a.winRatePct);
  if (wr != 0) return wr;
  final mp = b.matchesPlayed.compareTo(a.matchesPlayed);
  if (mp != 0) return mp;
  return nameA.toLowerCase().compareTo(nameB.toLowerCase());
}

class _PlayersSectionTabs extends StatelessWidget {
  const _PlayersSectionTabs({
    required this.selected,
    required this.onChanged,
  });

  final _PlayersTab selected;
  final ValueChanged<_PlayersTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const tabs = [
      (_PlayersTab.directory, 'Directory'),
      (_PlayersTab.stats, 'Stats'),
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = selected == tab.$1;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(tab.$1),
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tab.$2,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? scheme.secondary
                                : scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedContainer(
                      duration: VarsityCobaltMotion.stateChange,
                      height: 2.5,
                      width: isSelected ? 48 : 0,
                      decoration: BoxDecoration(
                        color: scheme.secondary,
                        borderRadius: BorderRadius.circular(
                          VarsityCobaltRadii.full,
                        ),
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

class _DirectoryTopWinnersBanner extends StatelessWidget {
  const _DirectoryTopWinnersBanner({
    required this.winners,
    required this.onOpenStats,
  });

  final List<PlayerCareerSummary> winners;
  final VoidCallback onOpenStats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
      borderRadius: VarsityCobaltRadii.lg,
      borderColor: scheme.secondary.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Symbols.emoji_events, size: 16, color: scheme.secondary),
              const SizedBox(width: 6),
              Text(
                'TOP WINNERS',
                style: VarsityCobaltTypography.labelSm.copyWith(
                  color: scheme.secondary,
                  fontSize: 10.5,
                  letterSpacing: 0.85,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: onOpenStats,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Full stats',
                        style: VarsityCobaltTypography.labelSm.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Symbols.chevron_right,
                        size: 14,
                        color: scheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterSm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: winners.asMap().entries.map((entry) {
                final rank = entry.key + 1;
                final item = entry.value;
                final isFirst = rank == 1;
                return Container(
                  margin: EdgeInsets.only(
                    right: rank < winners.length
                        ? VarsityCobaltSpacing.gutterSm
                        : 0,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isFirst
                        ? scheme.secondaryContainer.withValues(alpha: 0.45)
                        : scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                    border: Border.all(
                      color: isFirst
                          ? scheme.secondary.withValues(alpha: 0.5)
                          : scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ParticipantAvatar(
                        shortCode: item.player.shortCode,
                        colorKey: item.player.badgeColorKey,
                        avatarKey: item.player.avatarKey,
                        size: 30,
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '#$rank ${item.player.displayName}',
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            item.overall.titlesWon > 0
                                ? '${item.overall.wins}W · ${item.overall.titlesWon} ${item.overall.titlesWon == 1 ? 'title' : 'titles'}'
                                : '${item.overall.wins} wins · ${item.overall.winRatePct.toStringAsFixed(0)}%',
                            style: VarsityCobaltTypography.monoSm.copyWith(
                              fontSize: 10.5,
                              color: isFirst
                                  ? scheme.secondary
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerStatsDirectoryTab extends StatelessWidget {
  const _PlayerStatsDirectoryTab({
    required this.careerStatsAsync,
    required this.gamesAsync,
    required this.selectedGameId,
    required this.onSelectGame,
  });

  final AsyncValue<List<PlayerCareerSummary>> careerStatsAsync;
  final AsyncValue<List<GameDefinition>> gamesAsync;
  final String selectedGameId;
  final ValueChanged<String> onSelectGame;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final games = gamesAsync.asData?.value.where((g) => g.isActive).toList() ??
        const <GameDefinition>[];
    final gameById = {for (final g in games) g.id: g};
    final selectedGameName = selectedGameId == 'all'
        ? 'Overall'
        : (gameById[selectedGameId]?.name ?? selectedGameId);

    return careerStatsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Could not load player stats: $e')),
      data: (summaries) {
        final filtered = summaries
            .where((s) => s.statsFor(selectedGameId).hasAnyActivity)
            .toList()
          ..sort(
            (a, b) => _compareGameStats(
              a.statsFor(selectedGameId),
              b.statsFor(selectedGameId),
              a.player.displayName,
              b.player.displayName,
            ),
          );

        final top = filtered.firstOrNull;
        final topStat = top?.statsFor(selectedGameId);
        final totalMatches = filtered.fold<int>(
          0,
          (sum, s) => sum + s.statsFor(selectedGameId).matchesPlayed,
        );
        final totalWins = filtered.fold<int>(
          0,
          (sum, s) => sum + s.statsFor(selectedGameId).wins,
        );
        final totalTitles = filtered.fold<int>(
          0,
          (sum, s) => sum + s.statsFor(selectedGameId).titlesWon,
        );
        final isCricket = selectedGameId == CricketModule.gameSlug;
        final isFootballCategory =
            selectedGameId == FootballTeamModule.gameSlug ||
            selectedGameId == FootballModule.gameSlug;
        final isCardGames = selectedGameId == CardGameModule.gameSlug;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            VarsityCobaltSpacing.pageMargin,
            VarsityCobaltSpacing.gutterXs,
            VarsityCobaltSpacing.pageMargin,
            VarsityCobaltSpacing.gutterXl,
          ),
          children: [
            // Game Category Filter Strip
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: const Text('All Games'),
                      selected: selectedGameId == 'all',
                      onSelected: (_) => onSelectGame('all'),
                    ),
                  ),
                  for (final game in games)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        avatar: Icon(
                          iconForGameKey(game.iconKey),
                          size: 16,
                          color: selectedGameId == game.id
                              ? scheme.onSecondaryContainer
                              : scheme.primary,
                        ),
                        label: Text(game.name),
                        selected: selectedGameId == game.id,
                        onSelected: (_) => onSelectGame(game.id),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),

            if (top == null || topStat == null)
              SurfaceCard(
                padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterXl),
                child: Column(
                  children: [
                    Icon(
                      Symbols.leaderboard,
                      size: 36,
                      color: scheme.primary,
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                    Text(
                      'No $selectedGameName stats yet',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Play matches or finish competitions in $selectedGameName to see top winners and career records.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              // Cobalt Top Winner Hero Card for selected category
              Builder(
                builder: (context) {
                  final cardBg =
                      isDark ? scheme.primaryContainer : scheme.primary;
                  final metricLine = _categoryHighlightLine(
                    topStat,
                    isCricket: isCricket,
                    isFootballCategory: isFootballCategory,
                    isCardGames: isCardGames,
                  );

                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        VarsityCobaltRadii.lg,
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          cardBg,
                          Color.lerp(
                                cardBg,
                                Colors.black,
                                isDark ? 0.34 : 0.20,
                              ) ??
                              cardBg,
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: cardBg.withValues(alpha: isDark ? 0.32 : 0.20),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
                    child: Row(
                      children: [
                        ParticipantAvatar(
                          shortCode: top.player.shortCode,
                          colorKey: top.player.badgeColorKey,
                          avatarKey: top.player.avatarKey,
                          size: 48,
                        ),
                        const SizedBox(width: VarsityCobaltSpacing.gutterMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${selectedGameName.toUpperCase()} TOP WINNER',
                                style: VarsityCobaltTypography.labelSm.copyWith(
                                  color: scheme.secondaryContainer,
                                  fontSize: 10,
                                  letterSpacing: 0.85,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                top.player.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                metricLine,
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(
                              VarsityCobaltRadii.md,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${topStat.wins}',
                                style: VarsityCobaltTypography.titleMd.copyWith(
                                  color: scheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'WINS',
                                style: VarsityCobaltTypography.labelSm.copyWith(
                                  color: scheme.onSecondaryContainer,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),

              // 3 Category KPI Cards
              Row(
                children: [
                  Expanded(
                    child: _StatsKpiCard(
                      label: 'PLAYERS',
                      value: '${filtered.length}',
                    ),
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  Expanded(
                    child: _StatsKpiCard(
                      label: 'MATCHES',
                      value: '${totalMatches ~/ 2 > 0 ? totalMatches ~/ 2 : totalMatches}',
                    ),
                  ),
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  Expanded(
                    child: _StatsKpiCard(
                      label: totalTitles > 0 ? 'TITLES' : 'TOTAL WINS',
                      value: '${totalTitles > 0 ? totalTitles : totalWins}',
                      highlight: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterMd),

              // Leaderboard Card with Expandable Multi-Game Breakdown
              SurfaceCard(
                padding: EdgeInsets.zero,
                borderRadius: VarsityCobaltRadii.lg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        VarsityCobaltSpacing.gutterMd,
                        10,
                        VarsityCobaltSpacing.gutterMd,
                        8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$selectedGameName LEADERBOARD'.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VarsityCobaltTypography.labelSm.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontSize: 10,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Tap row',
                            style: textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: scheme.outlineVariant.withValues(alpha: 0.3),
                    ),
                    for (var i = 0; i < filtered.length; i++) ...[
                      _ExpandablePlayerStatsRow(
                        rank: i + 1,
                        summary: filtered[i],
                        selectedGameId: selectedGameId,
                        gameById: gameById,
                      ),
                      if (i < filtered.length - 1)
                        Divider(
                          height: 1,
                          indent: 58,
                          color: scheme.outlineVariant.withValues(alpha: 0.22),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  String _categoryHighlightLine(
    PlayerGameStats stat, {
    required bool isCricket,
    required bool isFootballCategory,
    required bool isCardGames,
  }) {
    final parts = <String>[
      '${stat.winRatePct.toStringAsFixed(0)}% win rate',
      '${stat.matchesPlayed} played',
      if (stat.titlesWon > 0)
        '${stat.titlesWon} ${stat.titlesWon == 1 ? 'title' : 'titles'}',
      if (isCricket && (stat.cricketRuns > 0 || stat.cricketWickets > 0))
        '${stat.cricketRuns} runs · ${stat.cricketWickets} wkts',
      if (isFootballCategory && (stat.goals > 0 || stat.assists > 0))
        '${stat.goals} goals${stat.assists > 0 ? ' · ${stat.assists} ast' : ''}',
      if (isCardGames && stat.totalPoints != 0)
        '${stat.totalPoints.toStringAsFixed(0)} pts',
    ];
    return parts.join(' · ');
  }
}

class _StatsKpiCard extends StatelessWidget {
  const _StatsKpiCard({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: VarsityCobaltSpacing.gutterSm,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
        border: Border.all(
          color: highlight
              ? scheme.secondary.withValues(alpha: 0.5)
              : scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VarsityCobaltTypography.labelSm.copyWith(
              fontSize: 9.5,
              color: highlight ? scheme.secondary : scheme.onSurfaceVariant,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: VarsityCobaltTypography.titleMd.copyWith(
              fontWeight: FontWeight.w800,
              color: highlight ? scheme.secondary : scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandablePlayerStatsRow extends StatefulWidget {
  const _ExpandablePlayerStatsRow({
    required this.rank,
    required this.summary,
    required this.selectedGameId,
    required this.gameById,
  });

  final int rank;
  final PlayerCareerSummary summary;
  final String selectedGameId;
  final Map<String, GameDefinition> gameById;

  @override
  State<_ExpandablePlayerStatsRow> createState() =>
      _ExpandablePlayerStatsRowState();
}

class _ExpandablePlayerStatsRowState extends State<_ExpandablePlayerStatsRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final stat = widget.summary.statsFor(widget.selectedGameId);
    final isTop = widget.rank == 1;
    final perGameList = widget.summary.byGame.values
        .where((g) => g.hasAnyActivity)
        .toList()
      ..sort((a, b) => b.wins.compareTo(a.wins));

    return Column(
      children: [
        InkWell(
          onTap: perGameList.isNotEmpty
              ? () => setState(() => _expanded = !_expanded)
              : null,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: isTop
                      ? scheme.secondary
                      : (widget.rank <= 3
                            ? scheme.primary.withValues(alpha: 0.65)
                            : Colors.transparent),
                  width: 3.5,
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: VarsityCobaltSpacing.gutterMd,
              vertical: 10,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    '${widget.rank}',
                    style: VarsityCobaltTypography.monoMd.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isTop
                          ? scheme.secondary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                ParticipantAvatar(
                  shortCode: widget.summary.player.shortCode,
                  colorKey: widget.summary.player.badgeColorKey,
                  avatarKey: widget.summary.player.avatarKey,
                  size: 34,
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.summary.player.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${stat.wins}W-${stat.draws}D-${stat.losses}L · ${stat.winRatePct.toStringAsFixed(0)}% win'
                        '${stat.titlesWon > 0 ? ' · ${stat.titlesWon}🏆' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VarsityCobaltTypography.monoSm.copyWith(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${stat.wins}W',
                      style: VarsityCobaltTypography.monoMd.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isTop ? scheme.secondary : scheme.primary,
                      ),
                    ),
                    if (stat.goals > 0 || stat.cricketRuns > 0)
                      Text(
                        stat.cricketRuns > 0
                            ? '${stat.cricketRuns} runs'
                            : '${stat.goals} goals',
                        style: VarsityCobaltTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                if (perGameList.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0.0,
                    duration: VarsityCobaltMotion.stateChange,
                    child: Icon(
                      Symbols.expand_more,
                      size: 18,
                      color: scheme.outline,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (perGameList.isNotEmpty)
          AnimatedSize(
            duration: VarsityCobaltMotion.stateChange,
            curve: Curves.easeOutCubic,
            child: _expanded
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(40, 8, 14, 12),
                    color: scheme.surfaceContainerLow.withValues(alpha: 0.5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: perGameList.map((g) {
                        final def = widget.gameById[g.gameId];
                        final gName = def?.name ?? g.gameId;
                        final extras = <String>[
                          '${g.wins}W-${g.draws}D-${g.losses}L',
                          '${g.competitionsPlayed} ${g.competitionsPlayed == 1 ? 'cup' : 'cups'}',
                          if (g.titlesWon > 0) '${g.titlesWon}🏆',
                          if (g.goals > 0) '${g.goals}G',
                          if (g.assists > 0) '${g.assists}A',
                          if (g.cricketRuns > 0) '${g.cricketRuns} runs',
                          if (g.cricketWickets > 0) '${g.cricketWickets} wkts',
                        ];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                iconForGameKey(
                                  def?.iconKey ?? 'sports_esports',
                                ),
                                size: 15,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  gName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  extras.join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.end,
                                  style: VarsityCobaltTypography.monoSm.copyWith(
                                    fontSize: 10.5,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}
