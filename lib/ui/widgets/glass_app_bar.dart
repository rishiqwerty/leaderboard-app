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
    this.titleLeading,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final Widget? leading;
  final Widget? titleLeading;
  final List<Widget> actions;

  static const double barHeight = 76;

  /// Top padding for bodies of [Scaffold]s with `extendBodyBehindAppBar: true`
  /// when measured from the outer screen `BuildContext`.
  static double screenTopPadding(
    BuildContext context, {
    double extra = VarsityCobaltSpacing.gutterMd,
  }) =>
      MediaQuery.paddingOf(context).top + barHeight + extra;

  /// Top padding for nested tab views inside a [Scaffold] with
  /// `extendBodyBehindAppBar: true`, where `MediaQuery.paddingOf(context).top`
  /// already includes [barHeight].
  static double nestedTabTopPadding(
    BuildContext context, {
    double extra =
        VarsityCobaltSpacing.gutterXl + VarsityCobaltSpacing.gutterXs,
  }) =>
      MediaQuery.paddingOf(context).top + extra;

  @override
  Size get preferredSize => const Size.fromHeight(barHeight);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appearance = AppAppearanceExtension.of(context);
    final sigma = appearance.blurSigma;
    final softEdge = appearance.useSoftBlurEdge;
    final veilOpacity =
        (0.30 + appearance.glassBlurLevel * 0.45).clamp(0.25, 0.78);

    return Stack(
      children: [
        if (softEdge)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.62, 0.85, 1.0],
                    colors: [
                      scheme.surface.withValues(
                        alpha: (veilOpacity + 0.25).clamp(0.75, 0.98),
                      ),
                      scheme.surface.withValues(
                        alpha: (veilOpacity + 0.14).clamp(0.62, 0.92),
                      ),
                      scheme.surface.withValues(alpha: veilOpacity * 0.36),
                      scheme.surface.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          )
        else
          Positioned.fill(
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: sigma,
                  sigmaY: sigma,
                  tileMode: TileMode.clamp,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(
                      alpha: appearance.barSurfaceOpacity(isDark: isDark),
                    ),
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
                if (titleLeading != null) ...[
                  titleLeading!,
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

/// Softly dissolves scrolling body content into [GlassAppBar] when `Soft Blur` edge is active.
class SoftHeaderScrollBlend extends StatelessWidget {
  const SoftHeaderScrollBlend({
    super.key,
    required this.topBarBottomPx,
    required this.child,
  });

  final double topBarBottomPx;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final appearance = AppAppearanceExtension.of(context);
    if (!appearance.useSoftBlurEdge || appearance.glassBlurLevel <= 0.01) {
      return child;
    }

    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        if (bounds.height <= 0) {
          return const LinearGradient(
            colors: [Colors.white, Colors.white],
          ).createShader(bounds);
        }
        final fadeSpan = 18.0 + appearance.glassBlurLevel * 12.0;
        final fadeEnd = (topBarBottomPx + 12).clamp(1.0, bounds.height);
        final fadeStart = (fadeEnd - fadeSpan).clamp(0.0, fadeEnd - 1.0);
        final s0 = (fadeStart / bounds.height).clamp(0.0, 1.0);
        final s1 =
            ((fadeStart + (fadeEnd - fadeStart) * 0.38) / bounds.height)
                .clamp(s0, 1.0);
        final s2 =
            ((fadeStart + (fadeEnd - fadeStart) * 0.72) / bounds.height)
                .clamp(s1, 1.0);
        final s3 = (fadeEnd / bounds.height).clamp(s2, 1.0);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, s0, s1, s2, s3, 1.0],
          colors: const [
            Colors.transparent,
            Colors.transparent,
            Color(0x38FFFFFF),
            Color(0x9EFFFFFF),
            Colors.white,
            Colors.white,
          ],
        ).createShader(bounds);
      },
      child: child,
    );
  }
}
