import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../app/providers.dart';
import '../../../domain/games/game_module.dart';
import '../../../domain/models/competition.dart';
import '../../../domain/models/standings.dart';
import '../../../ui/theme/varsity_cobalt_tokens.dart';
import '../../../ui/widgets/participant_avatar.dart';

/// Opens a batch round-scoring bottom sheet for Points-Table-only games (such as Card Games).
Future<bool> showLogCardRoundSheet({
  required BuildContext context,
  required WidgetRef ref,
  required Competition competition,
  required List<ParticipantProfile> profiles,
  required List<StandingRow> standings,
}) async {
  if (profiles.isEmpty) return false;
  final repo = ref.read(competitionRepositoryProvider);
  final existingAdj = await repo.listPointAdjustments(competition.id);
  var maxRound = 0;
  for (final adj in existingAdj) {
    final match = RegExp(r'^Round (\d+)').firstMatch(adj.reason);
    if (match != null) {
      final num = int.tryParse(match.group(1) ?? '') ?? 0;
      if (num > maxRound) maxRound = num;
    }
  }
  final nextRoundNum = maxRound + 1;

  if (!context.mounted) return false;

  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _LogCardRoundSheetContent(
      competition: competition,
      profiles: profiles,
      standings: standings,
      nextRoundNum: nextRoundNum,
    ),
  );
  return saved == true;
}

class _LogCardRoundSheetContent extends ConsumerStatefulWidget {
  const _LogCardRoundSheetContent({
    required this.competition,
    required this.profiles,
    required this.standings,
    required this.nextRoundNum,
  });

  final Competition competition;
  final List<ParticipantProfile> profiles;
  final List<StandingRow> standings;
  final int nextRoundNum;

  @override
  ConsumerState<_LogCardRoundSheetContent> createState() =>
      _LogCardRoundSheetContentState();
}

class _LogCardRoundSheetContentState
    extends ConsumerState<_LogCardRoundSheetContent> {
  late final Map<String, TextEditingController> _ctrls;
  late final TextEditingController _noteCtrl;
  String? _sheetError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _ctrls = {
      for (final p in widget.profiles) p.participant.id: TextEditingController(),
    };
    _noteCtrl = TextEditingController();
  }

  @override
  void dispose() {
    for (final ctrl in _ctrls.values) {
      ctrl.dispose();
    }
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final standingById = {
      for (final s in widget.standings) s.competitionParticipantId: s,
    };
    final module = ref
        .read(gameRegistryProvider)
        .requireById(widget.competition.gameId);
    final scoreUnit = module.scoreUnitFor(widget.competition);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        VarsityCobaltSpacing.pageMargin,
        VarsityCobaltSpacing.gutterSm,
        VarsityCobaltSpacing.pageMargin,
        MediaQuery.of(context).viewInsets.bottom + VarsityCobaltSpacing.gutterXl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Log Round ${widget.nextRoundNum} Scores',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Enter $scoreUnit (+/-) for each player. Blank fields count as 0.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            if (_sheetError != null) ...[
              const SizedBox(height: VarsityCobaltSpacing.gutterSm),
              Text(
                _sheetError!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            ...widget.profiles.map((profile) {
              final currentPts =
                  standingById[profile.participant.id]?.points ?? 0;
              final ptsText = currentPts == currentPts.roundToDouble()
                  ? '${currentPts.toInt()}'
                  : currentPts.toStringAsFixed(1);
              return Padding(
                padding: const EdgeInsets.only(
                  bottom: VarsityCobaltSpacing.gutterSm,
                ),
                child: Row(
                  children: [
                    ParticipantAvatar(
                      shortCode: profile.player.shortCode,
                      colorKey: profile.player.badgeColorKey,
                      avatarKey: profile.player.avatarKey,
                      size: 32,
                    ),
                    const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.primaryLabel,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Current: $ptsText',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 96,
                      child: TextField(
                        controller: _ctrls[profile.participant.id],
                        keyboardType: const TextInputType.numberWithOptions(
                          signed: true,
                          decimal: true,
                        ),
                        textAlign: TextAlign.right,
                        decoration: const InputDecoration(
                          hintText: '0',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: VarsityCobaltSpacing.gutterXs),
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Round note (optional)',
                hintText: 'e.g. Rummy Show / Double UNO',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterLg),
            FilledButton.icon(
              onPressed: _saving
                  ? null
                  : () async {
                      final parsed = <String, double>{};
                      var anyNonEmpty = false;
                      for (final profile in widget.profiles) {
                        final raw = _ctrls[profile.participant.id]!.text.trim();
                        if (raw.isNotEmpty) {
                          anyNonEmpty = true;
                          final val = double.tryParse(raw);
                          if (val == null) {
                            setState(
                              () => _sheetError =
                                  'Enter valid numbers for ${profile.primaryLabel}.',
                            );
                            return;
                          }
                          parsed[profile.participant.id] = val;
                        } else {
                          parsed[profile.participant.id] = 0;
                        }
                      }
                      if (!anyNonEmpty) {
                        setState(
                          () => _sheetError =
                              'Enter a score for at least one player.',
                        );
                        return;
                      }

                      setState(() {
                        _saving = true;
                        _sheetError = null;
                      });
                      final now = DateTime.now().toUtc();
                      final uuid = ref.read(uuidProvider);
                      final extraNote = _noteCtrl.text.trim();
                      final reason = extraNote.isEmpty
                          ? 'Round ${widget.nextRoundNum}'
                          : 'Round ${widget.nextRoundNum} · $extraNote';

                      await ref
                          .read(competitionRepositoryProvider)
                          .addPointAdjustmentsBatch([
                            for (final entry in parsed.entries)
                              PointAdjustment(
                                id: uuid.v4(),
                                competitionId: widget.competition.id,
                                competitionParticipantId: entry.key,
                                pointsDelta: entry.value,
                                reason: reason,
                                createdAt: now,
                              ),
                          ]);
                      await ref
                          .read(matchRepositoryProvider)
                          .rebuildCompetitionStandings(
                            competitionId: widget.competition.id,
                            gameModule: module,
                          );
                      if (mounted && context.mounted) {
                        Navigator.of(context).pop(true);
                      }
                    },
              icon: const Icon(Symbols.add_task, size: 18),
              label: Text('Save Round ${widget.nextRoundNum}'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Completes or reopens a Points-Table-only competition cleanly.
Future<void> toggleFinishPointsTable({
  required BuildContext context,
  required WidgetRef ref,
  required Competition competition,
}) async {
  final isFinished = competition.status == CompetitionStatus.completed;
  if (!isFinished) {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('End game & crown winner?'),
        content: const Text(
          'This marks the table complete and crowns the #1 ranked player on the Points Table as champion.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Keep playing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Crown Winner'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
  }

  final now = DateTime.now().toUtc();
  final updated = competition.copyWith(
    status: isFinished ? CompetitionStatus.active : CompetitionStatus.completed,
    completedAt: isFinished ? null : now,
    clearCompletedAt: isFinished,
    updatedAt: now,
  );
  await ref.read(competitionRepositoryProvider).updateCompetition(updated);
}
