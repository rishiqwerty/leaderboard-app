import 'package:flutter/material.dart';

import '../../domain/models/player.dart';
import '../theme/varsity_cobalt_tokens.dart';

/// Player/team circular avatar displaying either a selected predefined
/// profile image or a 2-letter monogram circle matching Varsity Cobalt tokens.
class ParticipantAvatar extends StatelessWidget {
  const ParticipantAvatar({
    super.key,
    required this.shortCode,
    required this.colorKey,
    this.avatarKey,
    this.size = 36,
  });

  final String shortCode;
  final BadgeColorKey colorKey;
  final String? avatarKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final preset = PredefinedPlayerAvatar.findByKey(avatarKey);

    Widget buildMonogram() {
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

    if (preset != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
            width: 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          preset.assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => buildMonogram(),
        ),
      );
    }

    return buildMonogram();
  }
}

/// Highlights a participant's player name above an optional club/team subtitle.
class ParticipantNameLabel extends StatelessWidget {
  const ParticipantNameLabel({
    super.key,
    required this.name,
    this.teamLabel,
    this.nameStyle,
    this.teamStyle,
    this.textAlign = TextAlign.start,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final String name;
  final String? teamLabel;
  final TextStyle? nameStyle;
  final TextStyle? teamStyle;
  final TextAlign textAlign;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cleanTeam = teamLabel?.trim();
    final hasTeam = cleanTeam != null && cleanTeam.isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: nameStyle ??
              VarsityCobaltTypography.bodyMd.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
        ),
        if (hasTeam)
          Text(
            cleanTeam,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: textAlign,
            style: teamStyle ??
                VarsityCobaltTypography.labelSm.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurfaceVariant,
                ),
          ),
      ],
    );
  }
}
