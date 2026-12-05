import 'package:flutter/material.dart';

import '../../domain/models/player.dart';
import '../theme/varsity_cobalt_tokens.dart';

/// 2-letter monogram circle matching the Varsity Cobalt player/team badges.
class ParticipantAvatar extends StatelessWidget {
  const ParticipantAvatar({
    super.key,
    required this.shortCode,
    required this.colorKey,
    this.size = 36,
  });

  final String shortCode;
  final BadgeColorKey colorKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (colorKey) {
      BadgeColorKey.primary => (scheme.primary, scheme.onPrimary),
      BadgeColorKey.secondary => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
        ),
      BadgeColorKey.tertiary => (
          scheme.tertiaryContainer,
          scheme.onTertiaryContainer,
        ),
      BadgeColorKey.error => (scheme.errorContainer, scheme.onErrorContainer),
      BadgeColorKey.variant => (
          scheme.surfaceContainerHighest,
          scheme.onSurfaceVariant,
        ),
    };

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      child: Text(
        shortCode.toUpperCase(),
        style: VarsityCobaltTypography.monoSm.copyWith(
          color: fg,
          fontSize: size <= 28 ? 10 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
