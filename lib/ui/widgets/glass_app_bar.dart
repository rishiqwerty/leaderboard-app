import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/varsity_cobalt_theme.dart';
import '../theme/varsity_cobalt_tokens.dart';

/// Glassmorphic top app bar matching the supplied HTML header shells.
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar({
    super.key,
    required this.title,
    required this.subtitle,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final Widget? leading;
  final List<Widget> actions;

  static const double barHeight = 76;

  /// Top padding for bodies of [Scaffold]s with `extendBodyBehindAppBar: true`
  /// when measured from the outer screen `BuildContext`.
  static double screenTopPadding(
    BuildContext context, {
    double extra = VarsityCobaltSpacing.gutterMd,
  }) =>
      MediaQuery.paddingOf(context).top + barHeight + extra;

  @override
  Size get preferredSize => const Size.fromHeight(barHeight);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appearance = AppAppearanceExtension.of(context);
    final sigma = appearance.blurSigma;
    final alpha = appearance.barSurfaceOpacity(isDark: isDark);
    final softEdge = appearance.useSoftBlurEdge;

    return Stack(
      children: [
        if (softEdge)
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.56, 0.80, 1.0],
                        colors: [
                          scheme.surface.withValues(
                            alpha: (alpha + 0.34).clamp(0.75, 0.98),
                          ),
                          scheme.surface.withValues(
                            alpha: (alpha + 0.20).clamp(0.58, 0.94),
                          ),
                          scheme.surface.withValues(alpha: alpha * 0.42),
                          scheme.surface.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          Positioned.fill(
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(alpha: alpha),
                    border: Border(
                      bottom: BorderSide(
                        color: scheme.outlineVariant.withValues(alpha: 0.65),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              VarsityCobaltSpacing.pageMargin,
              VarsityCobaltSpacing.gutterSm,
              VarsityCobaltSpacing.pageMargin,
              VarsityCobaltSpacing.gutterMd,
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium,
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (actions.isNotEmpty) ...[
                  const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                  ...actions,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Circular back button matching `w-9 h-9 rounded-full` top-bar icon buttons.
class GlassCircleButton extends StatelessWidget {
  const GlassCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appearance = AppAppearanceExtension.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceAlpha =
        (appearance.barSurfaceOpacity(isDark: isDark) + 0.08).clamp(0.65, 0.98);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filled
            ? scheme.primary.withValues(alpha: 0.92)
            : scheme.surfaceContainerLowest.withValues(alpha: surfaceAlpha),
        shape: CircleBorder(
          side: appearance.useSoftBlurEdge && !filled
              ? BorderSide.none
              : BorderSide(
                  color: filled
                      ? scheme.onPrimary.withValues(alpha: 0.2)
                      : scheme.outlineVariant,
                ),
        ),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              icon,
              size: 18,
              color: filled ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
