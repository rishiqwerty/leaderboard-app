import 'package:flutter/material.dart';

import '../theme/varsity_cobalt_tokens.dart';

enum StatusPillTone { neutral, primary, success, warning, error }

/// Compact status badge with optional leading status dot and theme-adaptive contrast.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = StatusPillTone.neutral,
    this.uppercase = false,
    this.showDot = false,
    this.icon,
  });

  final String label;
  final StatusPillTone tone;
  final bool uppercase;
  final bool showDot;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (tone) {
      StatusPillTone.neutral => (
          scheme.surfaceContainerHigh,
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: fg,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            uppercase ? label.toUpperCase() : label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VarsityCobaltTypography.labelSm.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}
