import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/providers.dart';
import '../../domain/models/player.dart';
import '../../domain/models/validation_result.dart';
import '../../ui/theme/varsity_cobalt_tokens.dart';
import '../../ui/widgets/glass_app_bar.dart';
import '../../ui/widgets/participant_avatar.dart';
import '../../ui/widgets/status_pill.dart';

class PlayersScreen extends ConsumerStatefulWidget {
  const PlayersScreen({super.key});

  @override
  ConsumerState<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends ConsumerState<PlayersScreen> {
  bool _showArchived = false;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final playersAsync = ref.watch(allPlayersProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: 'Players directory',
        subtitle: 'Local profiles across competitions',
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
          Padding(
            padding: EdgeInsets.fromLTRB(
              VarsityCobaltSpacing.pageMargin,
              GlassAppBar.screenTopPadding(context),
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
                      borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
                      borderSide: BorderSide(color: scheme.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
                      borderSide: BorderSide(color: scheme.outlineVariant),
                    ),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value.trim().toLowerCase()),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                Row(
                  children: [
                    FilterChip(
                      label: const Text('Active'),
                      selected: !_showArchived,
                      onSelected: (_) => setState(() => _showArchived = false),
                    ),
                    const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                    FilterChip(
                      label: const Text('Show archived'),
                      selected: _showArchived,
                      onSelected: (_) => setState(() => _showArchived = true),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: playersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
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
                      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterXl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Symbols.group,
                            size: 40,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'No matching players'
                                : 'No players added yet',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                          Text(
                            'Add local players here or directly while creating a tournament.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: VarsityCobaltSpacing.gutterLg),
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

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    VarsityCobaltSpacing.pageMargin,
                    VarsityCobaltSpacing.gutterSm,
                    VarsityCobaltSpacing.pageMargin,
                    VarsityCobaltSpacing.gutterXl,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: VarsityCobaltSpacing.gutterSm),
                  itemBuilder: (context, index) {
                    final player = filtered[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: ListTile(
                        leading: Tooltip(
                          message: 'Change profile image',
                          child: InkWell(
                            onTap: () => _openAvatarPicker(context, player),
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
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (player.isArchived) ...[
                              const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                              const StatusPill(label: 'Archived'),
                            ],
                          ],
                        ),
                        subtitle: Text(
                          'Code: ${player.shortCode}',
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
                              child: Text(player.isArchived ? 'Restore' : 'Archive'),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete if unused'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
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
