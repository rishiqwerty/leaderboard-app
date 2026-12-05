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
                        leading: ParticipantAvatar(
                          shortCode: player.shortCode,
                          colorKey: player.badgeColorKey,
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

  Future<void> _openPlayerEditor(BuildContext context, {Player? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.displayName ?? '');
    final codeCtrl = TextEditingController(text: existing?.shortCode ?? '');
    var selectedColor = existing?.badgeColorKey ?? BadgeColorKey.primary;
    String? errorText;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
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
                  Text(
                    existing == null ? 'New player' : 'Edit player',
                    style: Theme.of(sheetContext).textTheme.headlineMedium,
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
                      if (existing == null && codeCtrl.text.trim().isEmpty) {
                        // Keep auto-derived preview clear.
                      }
                      if (errorText != null) {
                        setSheetState(() => errorText = null);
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
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterSm),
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
                        onSelected: (_) => setSheetState(() => selectedColor = key),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                  FilledButton(
                    onPressed: () async {
                      final trimmed = nameCtrl.text.trim();
                      if (trimmed.isEmpty) {
                        setSheetState(() => errorText = 'Enter a player name.');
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
                              isArchived: false,
                              createdAt: now,
                              updatedAt: now,
                            )
                          : existing.copyWith(
                              displayName: trimmed,
                              shortCode: code,
                              badgeColorKey: selectedColor,
                              updatedAt: now,
                            );

                      await ref.read(playerRepositoryProvider).savePlayer(player);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    child: Text(existing == null ? 'Save Player' : 'Update Player'),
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
