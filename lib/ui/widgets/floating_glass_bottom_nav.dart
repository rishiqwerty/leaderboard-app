import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/varsity_cobalt_theme.dart';
import '../theme/varsity_cobalt_tokens.dart';

/// Descriptor for a single item rendered inside [FloatingGlassBottomNav].
class FloatingGlassBottomNavItem {
  const FloatingGlassBottomNavItem({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}

/// Floating frosted-glass bottom navigation bar shared across tabbed screens.
class FloatingGlassBottomNav extends StatelessWidget {
  const FloatingGlassBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<FloatingGlassBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appearance = AppAppearanceExtension.of(context);
    final sigma = appearance.blurSigma;
    final glassAlpha = appearance.floatingGlassOpacity(isDark: isDark);
    final softEdge = appearance.useSoftBlurEdge;
    final glassBase =
        isDark ? scheme.surfaceContainerHigh : scheme.surfaceContainerLowest;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.18)
        : scheme.outlineVariant.withValues(alpha: 0.82);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          VarsityCobaltSpacing.pageMargin,
          0,
          VarsityCobaltSpacing.pageMargin,
          VarsityCobaltSpacing.gutterMd,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: softEdge
                      ? (isDark ? 0.45 : 0.14)
                      : (isDark ? 0.30 : 0.08),
                ),
                blurRadius: softEdge ? 26 : 16,
                spreadRadius: softEdge ? 1 : 0,
                offset: const Offset(0, 8),
              ),
              if (softEdge)
                BoxShadow(
                  color: scheme.primary.withValues(alpha: isDark ? 0.14 : 0.08),
                  blurRadius: 20,
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: VarsityCobaltSpacing.gutterSm,
                  vertical: VarsityCobaltSpacing.gutterXs,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      (Color.lerp(
                                glassBase,
                                Colors.white,
                                isDark ? 0.14 : 0.45,
                              ) ??
                              glassBase)
                          .withValues(
                            alpha: (glassAlpha + 0.08).clamp(0.22, 0.98),
                          ),
                      glassBase.withValues(
                        alpha: (glassAlpha * 0.88).clamp(0.18, 0.96),
                      ),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: softEdge
                      ? null
                      : Border.all(color: borderColor, width: 1.0),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: Row(
                    children: List.generate(items.length, (idx) {
                      final item = items[idx];
                      final selected = idx == currentIndex;
                      final color = selected
                          ? scheme.primary
                          : scheme.onSurfaceVariant;
                      final pillColor = selected
                          ? scheme.primary.withValues(
                              alpha: isDark ? 0.24 : 0.12,
                            )
                          : Colors.transparent;
                      return Expanded(
                        child: InkWell(
                          onTap: () => onSelect(idx),
                          borderRadius: BorderRadius.circular(22),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: VarsityCobaltSpacing.gutterXs,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedContainer(
                                  duration: VarsityCobaltMotion.surfaceEnter,
                                  curve: Curves.easeOutCubic,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: VarsityCobaltSpacing.gutterMd,
                                    vertical: VarsityCobaltSpacing.gutterXs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: pillColor,
                                    borderRadius: BorderRadius.circular(
                                      VarsityCobaltRadii.full,
                                    ),
                                  ),
                                  child: Icon(
                                    item.icon,
                                    size: 20,
                                    fill: selected ? 1 : 0,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                AnimatedDefaultTextStyle(
                                  duration: VarsityCobaltMotion.surfaceEnter,
                                  style: VarsityCobaltTypography.labelSm
                                      .copyWith(
                                        color: color,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
