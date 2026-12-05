import 'package:flutter/material.dart';

import '../theme/varsity_cobalt_tokens.dart';

enum StatusPillTone { neutral, primary, success, warning, error }

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = StatusPillTone.neutral,
    this.uppercase = false,
  });

  final String label;
  final StatusPillTone tone;
  final bool uppercase;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (tone) {
      StatusPillTone.neutral => (
          scheme.surfaceContainer,
          scheme.onSurfaceVariant,
        ),
      StatusPillTone.primary => (scheme.primary, scheme.onPrimary),
      StatusPillTone.success => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
        ),
      StatusPillTone.warning => (
          scheme.tertiaryContainer,
          scheme.onTertiaryContainer,
        ),
      StatusPillTone.error => (
          scheme.errorContainer,
          scheme.onErrorContainer,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: VarsityCobaltSpacing.gutterSm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
      ),
      child: Text(
        uppercase ? label.toUpperCase() : label,
        style: VarsityCobaltTypography.labelSm.copyWith(color: fg),
      ),
    );
  }
}
