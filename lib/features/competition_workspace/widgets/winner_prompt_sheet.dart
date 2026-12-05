import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:share_plus/share_plus.dart';

import '../../../domain/games/game_module.dart';
import '../../../domain/models/competition.dart';
import '../../../domain/models/standings.dart';
import '../../../domain/services/tournament_winner_service.dart';
import '../../../domain/services/winner_prompt_builder.dart';
import '../../../ui/theme/varsity_cobalt_tokens.dart';

class WinnerPromptSheet extends StatefulWidget {
  const WinnerPromptSheet({
    super.key,
    required this.competition,
    required this.gameTitle,
    required this.winner,
    required this.profiles,
    required this.standings,
    required this.matches,
  });

  final Competition competition;
  final String gameTitle;
  final TournamentWinner winner;
  final List<ParticipantProfile> profiles;
  final List<StandingRow> standings;
  final List<MatchWithDetails<dynamic>> matches;

  @override
  State<WinnerPromptSheet> createState() => _WinnerPromptSheetState();
}

class _WinnerPromptSheetState extends State<WinnerPromptSheet> {
  static const _builder = WinnerPromptBuilder();
  PosterStyle _style = PosterStyle.varsityCobalt;
  PosterAspectRatio _aspectRatio = PosterAspectRatio.story9x16;
  final _instructionCtrl = TextEditingController();

  @override
  void dispose() {
    _instructionCtrl.dispose();
    super.dispose();
  }

  String get _prompt => _builder.buildPrompt(
        competition: widget.competition,
        winner: widget.winner,
        profiles: widget.profiles,
        standings: widget.standings,
        matches: widget.matches,
        style: _style,
        aspectRatio: _aspectRatio,
        customInstructions: _instructionCtrl.text,
        gameTitle: widget.gameTitle,
      );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          VarsityCobaltSpacing.pageMargin,
          VarsityCobaltSpacing.gutterSm,
          VarsityCobaltSpacing.pageMargin,
          MediaQuery.of(context).viewInsets.bottom + VarsityCobaltSpacing.gutterXl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Symbols.auto_awesome, color: scheme.primary),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                Expanded(
                  child: Text(
                    'Winner chart image prompt',
                    style: textTheme.headlineMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Symbols.close),
                ),
              ],
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                    Text(
                      'Customize instructions below and copy into any image generation model to render a champion chart.',
                      style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: VarsityCobaltSpacing.gutterMd),

            Text('Poster style', style: textTheme.labelLarge),
            const SizedBox(height: VarsityCobaltSpacing.gutterXs),
            Wrap(
              spacing: VarsityCobaltSpacing.gutterSm,
              runSpacing: VarsityCobaltSpacing.gutterXs,
              children: PosterStyle.values
                  .map(
                    (s) => ChoiceChip(
                      label: Text(s.label),
                      selected: _style == s,
                      onSelected: (_) => setState(() => _style = s),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),

            Text('Aspect ratio', style: textTheme.labelLarge),
            const SizedBox(height: VarsityCobaltSpacing.gutterXs),
            Wrap(
              spacing: VarsityCobaltSpacing.gutterSm,
              children: PosterAspectRatio.values
                  .map(
                    (r) => ChoiceChip(
                      label: Text(r.label),
                      selected: _aspectRatio == r,
                      onSelected: (_) => setState(() => _aspectRatio = r),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),

            TextField(
              controller: _instructionCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Your custom instructions (optional)',
                hintText: 'e.g. Add golden confetti and highlight Semi-Final scores',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),

            Text('Generated prompt preview', style: textTheme.labelLarge),
            const SizedBox(height: VarsityCobaltSpacing.gutterXs),
            Container(
              padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: SelectableText(
                _prompt,
                style: VarsityCobaltTypography.bodySm.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterLg),
                  ],
                ),
              ),
            ),
            const SizedBox(height: VarsityCobaltSpacing.gutterMd),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      final messenger = ScaffoldMessenger.of(context);
                      Clipboard.setData(ClipboardData(text: _prompt));
                      Navigator.of(context).pop();
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Winner chart prompt copied.'),
                        ),
                      );
                    },
                    icon: const Icon(Symbols.content_copy, size: 18),
                    label: const Text('Copy Prompt'),
                  ),
                ),
                const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                OutlinedButton.icon(
                  onPressed: () {
                    SharePlus.instance.share(
                      ShareParams(
                        text: _prompt,
                        subject: '${widget.competition.name} Winner Prompt',
                      ),
                    );
                  },
                  icon: const Icon(Symbols.share, size: 18),
                  label: const Text('Share'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
