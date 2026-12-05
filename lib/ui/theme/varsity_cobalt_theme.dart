import 'package:flutter/material.dart';

import '../../domain/models/app_settings.dart';
import 'varsity_cobalt_tokens.dart';

abstract final class VarsityCobaltTheme {
  static Color accentPreviewColor(AppAccentPreset preset, {bool isDark = false}) {
    return switch (preset) {
      AppAccentPreset.varsityCobalt =>
        isDark ? VarsityCobaltColors.darkPrimary : VarsityCobaltColors.lightPrimary,
      AppAccentPreset.pitchEmerald =>
        isDark ? const Color(0xFF72E8B5) : const Color(0xFF006C4A),
      AppAccentPreset.crimsonDerby =>
        isDark ? const Color(0xFFFFB3B4) : const Color(0xFF9E1C28),
      AppAccentPreset.floodlightAmber =>
        isDark ? const Color(0xFFFFC178) : const Color(0xFF9A4200),
    };
  }

  static ThemeData light({
    AppAccentPreset accent = AppAccentPreset.varsityCobalt,
  }) {
    final (primary, primaryContainer, onPrimaryContainer) = switch (accent) {
      AppAccentPreset.varsityCobalt => (
          VarsityCobaltColors.lightPrimary,
          VarsityCobaltColors.lightPrimaryContainer,
          VarsityCobaltColors.lightOnPrimaryContainer,
        ),
      AppAccentPreset.pitchEmerald => (
          const Color(0xFF006C4A),
          const Color(0xFF00875D),
          const Color(0xFFD6FFE9),
        ),
      AppAccentPreset.crimsonDerby => (
          const Color(0xFF9E1C28),
          const Color(0xFFC62839),
          const Color(0xFFFFDADE),
        ),
      AppAccentPreset.floodlightAmber => (
          const Color(0xFF9A4200),
          const Color(0xFFC55700),
          const Color(0xFFFFE1C8),
        ),
    };

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: primary,
      onPrimary: VarsityCobaltColors.lightOnPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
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

  static ThemeData dark({
    AppAccentPreset accent = AppAccentPreset.varsityCobalt,
  }) {
    final (primary, onPrimary, primaryContainer, onPrimaryContainer) = switch (accent) {
      AppAccentPreset.varsityCobalt => (
          VarsityCobaltColors.darkPrimary,
          VarsityCobaltColors.darkOnPrimary,
          VarsityCobaltColors.darkPrimaryContainer,
          VarsityCobaltColors.darkOnPrimaryContainer,
        ),
      AppAccentPreset.pitchEmerald => (
          const Color(0xFF72E8B5),
          const Color(0xFF003825),
          const Color(0xFF0D6B4A),
          const Color(0xFFD8FFF0),
        ),
      AppAccentPreset.crimsonDerby => (
          const Color(0xFFFFB3B4),
          const Color(0xFF5F0812),
          const Color(0xFF8C1924),
          const Color(0xFFFFE0E2),
        ),
      AppAccentPreset.floodlightAmber => (
          const Color(0xFFFFC178),
          const Color(0xFF4F1F00),
          const Color(0xFF8A3A00),
          const Color(0xFFFFE8D6),
        ),
    };

    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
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
    final baseTextTheme = TextTheme(
      displayLarge: VarsityCobaltTypography.displayLgMobile,
      headlineLarge: VarsityCobaltTypography.headlineLg,
      headlineMedium: VarsityCobaltTypography.headlineMd,
      titleMedium: VarsityCobaltTypography.titleMd,
      bodyLarge: VarsityCobaltTypography.bodyMd,
      bodyMedium: VarsityCobaltTypography.bodyMd,
      bodySmall: VarsityCobaltTypography.bodySm,
      labelLarge: VarsityCobaltTypography.labelLg,
      labelSmall: VarsityCobaltTypography.labelSm,
    ).apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      canvasColor: colorScheme.surfaceContainerLowest,
      cardColor: colorScheme.surfaceContainerLowest,
      fontFamily: VarsityCobaltTypography.bodyFont,
      textTheme: baseTextTheme,
      listTileTheme: ListTileThemeData(
        textColor: colorScheme.onSurface,
        iconColor: colorScheme.onSurfaceVariant,
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        hintStyle: TextStyle(color: colorScheme.outline),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerLowest,
        titleTextStyle: VarsityCobaltTypography.headlineMd.copyWith(
          color: colorScheme.onSurface,
        ),
        contentTextStyle: VarsityCobaltTypography.bodyMd.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colorScheme.surfaceContainerLowest,
        textStyle: VarsityCobaltTypography.bodyMd.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.onPrimary;
            }
            return colorScheme.onSurface;
          }),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.primary;
            }
            return colorScheme.surfaceContainerLowest;
          }),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedColor: colorScheme.secondaryContainer,
        labelStyle: VarsityCobaltTypography.labelSm.copyWith(
          color: colorScheme.onSurface,
        ),
        secondaryLabelStyle: VarsityCobaltTypography.labelSm.copyWith(
          color: colorScheme.onSecondaryContainer,
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
        checkmarkColor: colorScheme.onSecondaryContainer,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.onSurfaceVariant;
        }),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.surfaceContainer,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
