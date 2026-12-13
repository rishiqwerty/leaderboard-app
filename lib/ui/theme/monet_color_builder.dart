import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';

/// Bridges [DynamicColorBuilder] (whose `ColorScheme` comes from `material_ui`)
/// to Flutter's `material.dart` [ColorScheme] without exposing package conflicts.
class MonetColorBuilder extends StatelessWidget {
  const MonetColorBuilder({
    super.key,
    required this.builder,
  });

  final Widget Function(
    BuildContext context,
    ColorScheme? lightDynamic,
    ColorScheme? darkDynamic,
  ) builder;

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        return builder(
          context,
          _convertScheme(lightDynamic, Brightness.light),
          _convertScheme(darkDynamic, Brightness.dark),
        );
      },
    );
  }

  static ColorScheme? _convertScheme(
    dynamic scheme,
    Brightness brightness,
  ) {
    if (scheme == null) return null;
    return ColorScheme(
      brightness: brightness,
      primary: scheme.primary as Color,
      onPrimary: scheme.onPrimary as Color,
      primaryContainer: scheme.primaryContainer as Color,
      onPrimaryContainer: scheme.onPrimaryContainer as Color,
      secondary: scheme.secondary as Color,
      onSecondary: scheme.onSecondary as Color,
      secondaryContainer: scheme.secondaryContainer as Color,
      onSecondaryContainer: scheme.onSecondaryContainer as Color,
      tertiary: scheme.tertiary as Color,
      onTertiary: scheme.onTertiary as Color,
      tertiaryContainer: scheme.tertiaryContainer as Color,
      onTertiaryContainer: scheme.onTertiaryContainer as Color,
      error: scheme.error as Color,
      onError: scheme.onError as Color,
      errorContainer: scheme.errorContainer as Color,
      onErrorContainer: scheme.onErrorContainer as Color,
      surface: scheme.surface as Color,
      onSurface: scheme.onSurface as Color,
      surfaceDim: scheme.surfaceDim as Color,
      surfaceBright: scheme.surfaceBright as Color,
      surfaceContainerLowest: scheme.surfaceContainerLowest as Color,
      surfaceContainerLow: scheme.surfaceContainerLow as Color,
      surfaceContainer: scheme.surfaceContainer as Color,
      surfaceContainerHigh: scheme.surfaceContainerHigh as Color,
      surfaceContainerHighest: scheme.surfaceContainerHighest as Color,
      onSurfaceVariant: scheme.onSurfaceVariant as Color,
      outline: scheme.outline as Color,
      outlineVariant: scheme.outlineVariant as Color,
      inverseSurface: scheme.inverseSurface as Color,
      onInverseSurface: scheme.onInverseSurface as Color,
      inversePrimary: scheme.inversePrimary as Color,
    );
  }
}
