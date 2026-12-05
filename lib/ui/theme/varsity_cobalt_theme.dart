import 'package:flutter/material.dart';

import 'varsity_cobalt_tokens.dart';

abstract final class VarsityCobaltTheme {
  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: VarsityCobaltColors.lightPrimary,
      onPrimary: VarsityCobaltColors.lightOnPrimary,
      primaryContainer: VarsityCobaltColors.lightPrimaryContainer,
      onPrimaryContainer: VarsityCobaltColors.lightOnPrimaryContainer,
      secondary: VarsityCobaltColors.lightSecondary,
      onSecondary: VarsityCobaltColors.lightOnSecondary,
      secondaryContainer: VarsityCobaltColors.lightSecondaryContainer,
      onSecondaryContainer: VarsityCobaltColors.lightOnSecondaryContainer,
      tertiary: VarsityCobaltColors.lightTertiary,
      onTertiary: VarsityCobaltColors.lightOnTertiary,
      tertiaryContainer: VarsityCobaltColors.lightTertiaryContainer,
      onTertiaryContainer: VarsityCobaltColors.lightOnTertiaryContainer,
      error: VarsityCobaltColors.lightError,
      onError: VarsityCobaltColors.lightOnError,
      errorContainer: VarsityCobaltColors.lightErrorContainer,
      onErrorContainer: VarsityCobaltColors.lightOnErrorContainer,
      surface: VarsityCobaltColors.lightSurface,
      onSurface: VarsityCobaltColors.lightOnSurface,
      surfaceDim: VarsityCobaltColors.lightSurfaceDim,
      surfaceBright: VarsityCobaltColors.lightSurfaceBright,
      surfaceContainerLowest: VarsityCobaltColors.lightSurfaceContainerLowest,
      surfaceContainerLow: VarsityCobaltColors.lightSurfaceContainerLow,
      surfaceContainer: VarsityCobaltColors.lightSurfaceContainer,
      surfaceContainerHigh: VarsityCobaltColors.lightSurfaceContainerHigh,
      surfaceContainerHighest: VarsityCobaltColors.lightSurfaceContainerHighest,
      onSurfaceVariant: VarsityCobaltColors.lightOnSurfaceVariant,
      outline: VarsityCobaltColors.lightOutline,
      outlineVariant: VarsityCobaltColors.lightOutlineVariant,
      inverseSurface: VarsityCobaltColors.lightInverseSurface,
      onInverseSurface: VarsityCobaltColors.lightInverseOnSurface,
      inversePrimary: VarsityCobaltColors.lightInversePrimary,
    );

    return _buildTheme(colorScheme);
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: VarsityCobaltColors.darkPrimary,
      onPrimary: VarsityCobaltColors.darkOnPrimary,
      primaryContainer: VarsityCobaltColors.darkPrimaryContainer,
      onPrimaryContainer: VarsityCobaltColors.darkOnPrimaryContainer,
      secondary: VarsityCobaltColors.darkSecondary,
      onSecondary: VarsityCobaltColors.darkOnSecondary,
      secondaryContainer: VarsityCobaltColors.darkSecondaryContainer,
      onSecondaryContainer: VarsityCobaltColors.darkOnSecondaryContainer,
      tertiary: VarsityCobaltColors.darkTertiary,
      onTertiary: VarsityCobaltColors.darkOnTertiary,
      tertiaryContainer: VarsityCobaltColors.darkTertiaryContainer,
      onTertiaryContainer: VarsityCobaltColors.darkOnTertiaryContainer,
      error: VarsityCobaltColors.darkError,
      onError: VarsityCobaltColors.darkOnError,
      errorContainer: VarsityCobaltColors.darkErrorContainer,
      onErrorContainer: VarsityCobaltColors.darkOnErrorContainer,
      surface: VarsityCobaltColors.darkSurface,
      onSurface: VarsityCobaltColors.darkOnSurface,
      surfaceDim: VarsityCobaltColors.darkSurfaceDim,
      surfaceBright: VarsityCobaltColors.darkSurfaceBright,
      surfaceContainerLowest: VarsityCobaltColors.darkSurfaceContainerLowest,
      surfaceContainerLow: VarsityCobaltColors.darkSurfaceContainerLow,
      surfaceContainer: VarsityCobaltColors.darkSurfaceContainer,
      surfaceContainerHigh: VarsityCobaltColors.darkSurfaceContainerHigh,
      surfaceContainerHighest: VarsityCobaltColors.darkSurfaceContainerHighest,
      onSurfaceVariant: VarsityCobaltColors.darkOnSurfaceVariant,
      outline: VarsityCobaltColors.darkOutline,
      outlineVariant: VarsityCobaltColors.darkOutlineVariant,
      inverseSurface: VarsityCobaltColors.darkInverseSurface,
      onInverseSurface: VarsityCobaltColors.darkInverseOnSurface,
      inversePrimary: VarsityCobaltColors.darkInversePrimary,
    );

    return _buildTheme(colorScheme);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      fontFamily: VarsityCobaltTypography.bodyFont,
      textTheme: TextTheme(
        displayLarge: VarsityCobaltTypography.displayLgMobile,
        headlineLarge: VarsityCobaltTypography.headlineLg,
        headlineMedium: VarsityCobaltTypography.headlineMd,
        titleMedium: VarsityCobaltTypography.titleMd,
        bodyMedium: VarsityCobaltTypography.bodyMd,
        bodySmall: VarsityCobaltTypography.bodySm,
        labelLarge: VarsityCobaltTypography.labelLg,
        labelSmall: VarsityCobaltTypography.labelSm,
      ).apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.surfaceContainer,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
