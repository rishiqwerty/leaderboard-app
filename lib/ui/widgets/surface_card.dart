import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/varsity_cobalt_tokens.dart';
import 'animated_entrance.dart';

/// Consistent section header row with optional subtitle or trailing pill action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailingText,
    this.onTrailingTap,
    this.trailing,
  });

  final String title;
  final String? trailingText;
  final VoidCallback? onTrailingTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            style: textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: VarsityCobaltSpacing.gutterSm),
          trailing!,
        ] else if (trailingText != null) ...[
          const SizedBox(width: VarsityCobaltSpacing.gutterSm),
          if (onTrailingTap != null)
            InkWell(
              onTap: onTrailingTap,
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: VarsityCobaltSpacing.gutterXs,
                  vertical: 2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      trailingText!,
                      style: VarsityCobaltTypography.labelSm.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Symbols.chevron_right,
                      size: 16,
                      color: scheme.primary,
                    ),
                  ],
                ),
              ),
            )
          else
            Text(
              trailingText!,
              style: VarsityCobaltTypography.labelSm.copyWith(
                color: scheme.primary,
              ),
            ),
        ],
      ],
    );
  }
}

/// Standardized surface card with theme-aware border, radius, and optional press feedback.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
    this.borderRadius = VarsityCobaltRadii.md,
    this.borderColor,
    this.backgroundColor,
    this.elevationShadow = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? borderColor;
  final Color? backgroundColor;
  final bool elevationShadow;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveBg = backgroundColor ?? scheme.surfaceContainerLowest;
    final effectiveBorder = borderColor ?? scheme.outlineVariant;

    final card = Container(
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: effectiveBorder),
        boxShadow: elevationShadow && !isDark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(borderRadius),
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );

    if (onTap == null) return card;
    return TactileScale(onTap: onTap, child: card);
  }
}

/// Smoothly animated linear progress indicator for tournament completion.
class TournamentProgressBar extends StatelessWidget {
  const TournamentProgressBar({
    super.key,
    required this.progress,
    this.completed = false,
    this.height = 5,
  });

  final double progress;
  final bool completed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final clamped = progress.clamp(0.0, 1.0);
    final fillColor = completed ? scheme.secondary : scheme.primary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
      child: Container(
        height: height,
        width: double.infinity,
        color: scheme.surfaceContainerHighest,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: clamped, end: clamped),
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Reusable empty-state card following design system tokens.
class AppEmptyStateCard extends StatelessWidget {
  const AppEmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterXl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 24, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterMd),
          Text(
            title,
            style: textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: VarsityCobaltSpacing.gutterXs),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (action != null) ...[
            const SizedBox(height: VarsityCobaltSpacing.gutterLg),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Lightweight loading placeholder card honoring theme and reduced motion.
class AppLoadingCard extends StatelessWidget {
  const AppLoadingCard({
    super.key,
    this.height = 112,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterLg),
      child: SizedBox(
        height: height - VarsityCobaltSpacing.gutterLg * 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 140,
              height: 12,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.sm),
              ),
            ),
            Container(
              width: double.infinity,
              height: 16,
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.sm),
              ),
            ),
            Container(
              width: 180,
              height: 10,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(VarsityCobaltRadii.sm),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
