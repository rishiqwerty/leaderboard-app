import 'package:flutter/material.dart';

import '../../domain/models/app_settings.dart';
import 'varsity_cobalt_tokens.dart';

/// Runtime visual customization extension read by bars, confetti, and winner cards.
class AppAppearanceExtension extends ThemeExtension<AppAppearanceExtension> {
  const AppAppearanceExtension({
    this.glassBlurLevel = 0.75,
    this.glassEdgeStyle = AppBarEdgeStyle.softBlur,
    this.confettiStyle = AppConfettiStyle.classicShower,
    this.winnerDesign = AppWinnerDesign.trophyHero,
  });

  final double glassBlurLevel;
  final AppBarEdgeStyle glassEdgeStyle;
  final AppConfettiStyle confettiStyle;
  final AppWinnerDesign winnerDesign;

  static AppAppearanceExtension of(BuildContext context) =>
      Theme.of(context).extension<AppAppearanceExtension>() ??
      const AppAppearanceExtension();

  double get blurSigma =>
      glassBlurLevel <= 0.01 ? 0.0 : 6.0 + glassBlurLevel * 22.0;

  bool get useSoftBlurEdge => glassEdgeStyle == AppBarEdgeStyle.softBlur;

  double barSurfaceOpacity({required bool isDark}) {
    final base = 0.98;
    final minOpacity = isDark ? 0.44 : 0.52;
    return base - (base - minOpacity) * glassBlurLevel.clamp(0.0, 1.0);
  }

  double floatingGlassOpacity({required bool isDark}) {
    final base = 0.98;
    final minOpacity = isDark ? 0.24 : 0.34;
    return base - (base - minOpacity) * glassBlurLevel.clamp(0.0, 1.0);
  }

  @override
  AppAppearanceExtension copyWith({
    double? glassBlurLevel,
    AppBarEdgeStyle? glassEdgeStyle,
    AppConfettiStyle? confettiStyle,
    AppWinnerDesign? winnerDesign,
  }) {
    return AppAppearanceExtension(
      glassBlurLevel: glassBlurLevel ?? this.glassBlurLevel,
      glassEdgeStyle: glassEdgeStyle ?? this.glassEdgeStyle,
      confettiStyle: confettiStyle ?? this.confettiStyle,
      winnerDesign: winnerDesign ?? this.winnerDesign,
    );
  }

  @override
  AppAppearanceExtension lerp(
    covariant ThemeExtension<AppAppearanceExtension>? other,
    double t,
  ) {
    if (other is! AppAppearanceExtension) return this;
    return AppAppearanceExtension(
      glassBlurLevel:
          glassBlurLevel + (other.glassBlurLevel - glassBlurLevel) * t,
      glassEdgeStyle: t < 0.5 ? glassEdgeStyle : other.glassEdgeStyle,
      confettiStyle: t < 0.5 ? confettiStyle : other.confettiStyle,
      winnerDesign: t < 0.5 ? winnerDesign : other.winnerDesign,
    );
  }
}

abstract final class VarsityCobaltTheme {
  static Color accentPreviewColor(
    AppAccentPreset preset, {
    bool isDark = false,
    Color? dynamicColor,
  }) {
    return switch (preset) {
      AppAccentPreset.varsityCobalt =>
        isDark
            ? VarsityCobaltColors.darkPrimary
            : VarsityCobaltColors.lightPrimary,
      AppAccentPreset.monet =>
        dynamicColor ??
            (isDark
                ? VarsityCobaltColors.darkPrimary
                : VarsityCobaltColors.lightPrimary),
      AppAccentPreset.pitchEmerald =>
        isDark ? const Color(0xFF72E8B5) : const Color(0xFF006C4A),
      AppAccentPreset.crimsonDerby =>
        isDark ? const Color(0xFFFFB3B4) : const Color(0xFF9E1C28),
      AppAccentPreset.floodlightAmber =>
        isDark ? const Color(0xFFFFC178) : const Color(0xFF9A4200),
      AppAccentPreset.royalViolet =>
        isDark ? const Color(0xFFD0BCFF) : const Color(0xFF673AB7),
      AppAccentPreset.electricCyan =>
        isDark ? const Color(0xFF7AD7F0) : const Color(0xFF0277BD),
      AppAccentPreset.magentaStrike =>
        isDark ? const Color(0xFFFFB1E8) : const Color(0xFFA81475),
    };
  }

  static ThemeData light({
    AppAccentPreset accent = AppAccentPreset.monet,
    AppAppearanceExtension appearance = const AppAppearanceExtension(),
    ColorScheme? dynamicScheme,
  }) {
    if (accent == AppAccentPreset.monet && dynamicScheme != null) {
      final monetScheme = ColorScheme(
        brightness: Brightness.light,
        primary: dynamicScheme.primary,
        onPrimary: dynamicScheme.onPrimary,
        primaryContainer: dynamicScheme.primaryContainer,
        onPrimaryContainer: dynamicScheme.onPrimaryContainer,
        secondary: VarsityCobaltColors.lightSecondary,
        onSecondary: VarsityCobaltColors.lightOnSecondary,
        secondaryContainer: VarsityCobaltColors.lightSecondaryContainer,
        onSecondaryContainer: VarsityCobaltColors.lightOnSecondaryContainer,
        tertiary: dynamicScheme.tertiary,
        onTertiary: dynamicScheme.onTertiary,
        tertiaryContainer: dynamicScheme.tertiaryContainer,
        onTertiaryContainer: dynamicScheme.onTertiaryContainer,
        error: VarsityCobaltColors.lightError,
        onError: VarsityCobaltColors.lightOnError,
        errorContainer: VarsityCobaltColors.lightErrorContainer,
        onErrorContainer: VarsityCobaltColors.lightOnErrorContainer,
        surface: dynamicScheme.surface,
        onSurface: dynamicScheme.onSurface,
        surfaceDim: dynamicScheme.surfaceDim,
        surfaceBright: dynamicScheme.surfaceBright,
        surfaceContainerLowest: dynamicScheme.surfaceContainerLowest,
        surfaceContainerLow: dynamicScheme.surfaceContainerLow,
        surfaceContainer: dynamicScheme.surfaceContainer,
        surfaceContainerHigh: dynamicScheme.surfaceContainerHigh,
        surfaceContainerHighest: dynamicScheme.surfaceContainerHighest,
        onSurfaceVariant: dynamicScheme.onSurfaceVariant,
        outline: dynamicScheme.outline,
        outlineVariant: dynamicScheme.outlineVariant,
        inverseSurface: dynamicScheme.inverseSurface,
        onInverseSurface: dynamicScheme.onInverseSurface,
        inversePrimary: dynamicScheme.inversePrimary,
      );
      return _buildTheme(monetScheme, appearance);
    }

    final (primary, primaryContainer, onPrimaryContainer) = switch (accent) {
      AppAccentPreset.varsityCobalt || AppAccentPreset.monet => (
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
      AppAccentPreset.royalViolet => (
        const Color(0xFF673AB7),
        const Color(0xFF7E57C2),
        const Color(0xFFEDE7F6),
      ),
      AppAccentPreset.electricCyan => (
        const Color(0xFF0277BD),
        const Color(0xFF039BE5),
        const Color(0xFFE1F5FE),
      ),
      AppAccentPreset.magentaStrike => (
        const Color(0xFFA81475),
        const Color(0xFFC2185B),
        const Color(0xFFFCE4EC),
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

    return _buildTheme(colorScheme, appearance);
  }

  static ThemeData dark({
    AppAccentPreset accent = AppAccentPreset.monet,
    AppDarkSurfaceStyle darkSurface = AppDarkSurfaceStyle.slate,
    AppAppearanceExtension appearance = const AppAppearanceExtension(),
    ColorScheme? dynamicScheme,
  }) {
    final useMonet = accent == AppAccentPreset.monet && dynamicScheme != null;
    final (
      primary,
      onPrimary,
      primaryContainer,
      onPrimaryContainer,
    ) = useMonet
        ? (
            dynamicScheme.primary,
            dynamicScheme.onPrimary,
            dynamicScheme.primaryContainer,
            dynamicScheme.onPrimaryContainer,
          )
        : switch (accent) {
            AppAccentPreset.varsityCobalt || AppAccentPreset.monet => (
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
            AppAccentPreset.royalViolet => (
              const Color(0xFFD0BCFF),
              const Color(0xFF381E72),
              const Color(0xFF5B39AC),
              const Color(0xFFEDE7F6),
            ),
            AppAccentPreset.electricCyan => (
              const Color(0xFF7AD7F0),
              const Color(0xFF003544),
              const Color(0xFF00648C),
              const Color(0xFFE0F7FA),
            ),
            AppAccentPreset.magentaStrike => (
              const Color(0xFFFFB1E8),
              const Color(0xFF57003A),
              const Color(0xFF961168),
              const Color(0xFFFFE4F4),
            ),
          };

    final useMonetSurface = useMonet && darkSurface == AppDarkSurfaceStyle.slate;
    final (
      surface,
      surfaceDim,
      containerLowest,
      containerLow,
      container,
      containerHigh,
      containerHighest,
    ) = useMonetSurface
        ? (
            dynamicScheme.surface,
            dynamicScheme.surfaceDim,
            dynamicScheme.surfaceContainerLowest,
            dynamicScheme.surfaceContainerLow,
            dynamicScheme.surfaceContainer,
            dynamicScheme.surfaceContainerHigh,
            dynamicScheme.surfaceContainerHighest,
          )
        : switch (darkSurface) {
            AppDarkSurfaceStyle.slate => (
              VarsityCobaltColors.darkSurface,
              VarsityCobaltColors.darkSurfaceDim,
              VarsityCobaltColors.darkSurfaceContainerLowest,
              VarsityCobaltColors.darkSurfaceContainerLow,
              VarsityCobaltColors.darkSurfaceContainer,
              VarsityCobaltColors.darkSurfaceContainerHigh,
              VarsityCobaltColors.darkSurfaceContainerHighest,
            ),
            AppDarkSurfaceStyle.pitchBlack => (
              const Color(0xFF000000),
              const Color(0xFF000000),
              const Color(0xFF0B0D12),
              const Color(0xFF10131A),
              const Color(0xFF161A24),
              const Color(0xFF1D222E),
              const Color(0xFF262C3B),
            ),
            AppDarkSurfaceStyle.midnightTurf => (
              const Color(0xFF06110D),
              const Color(0xFF040B08),
              const Color(0xFF0D1B16),
              const Color(0xFF12231D),
              const Color(0xFF182C25),
              const Color(0xFF20372F),
              const Color(0xFF28433A),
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
      tertiary: useMonet ? dynamicScheme.tertiary : VarsityCobaltColors.darkTertiary,
      onTertiary: useMonet ? dynamicScheme.onTertiary : VarsityCobaltColors.darkOnTertiary,
      tertiaryContainer: useMonet
          ? dynamicScheme.tertiaryContainer
          : VarsityCobaltColors.darkTertiaryContainer,
      onTertiaryContainer: useMonet
          ? dynamicScheme.onTertiaryContainer
          : VarsityCobaltColors.darkOnTertiaryContainer,
      error: VarsityCobaltColors.darkError,
      onError: VarsityCobaltColors.darkOnError,
      errorContainer: VarsityCobaltColors.darkErrorContainer,
      onErrorContainer: VarsityCobaltColors.darkOnErrorContainer,
      surface: surface,
      onSurface: useMonetSurface ? dynamicScheme.onSurface : VarsityCobaltColors.darkOnSurface,
      surfaceDim: surfaceDim,
      surfaceBright: useMonetSurface ? dynamicScheme.surfaceBright : VarsityCobaltColors.darkSurfaceBright,
      surfaceContainerLowest: containerLowest,
      surfaceContainerLow: containerLow,
      surfaceContainer: container,
      surfaceContainerHigh: containerHigh,
      surfaceContainerHighest: containerHighest,
      onSurfaceVariant: useMonetSurface
          ? dynamicScheme.onSurfaceVariant
          : VarsityCobaltColors.darkOnSurfaceVariant,
      outline: useMonetSurface ? dynamicScheme.outline : VarsityCobaltColors.darkOutline,
      outlineVariant: useMonetSurface
          ? dynamicScheme.outlineVariant
          : VarsityCobaltColors.darkOutlineVariant,
      inverseSurface: useMonetSurface
          ? dynamicScheme.inverseSurface
          : VarsityCobaltColors.darkInverseSurface,
      onInverseSurface: useMonetSurface
          ? dynamicScheme.onInverseSurface
          : VarsityCobaltColors.darkInverseOnSurface,
      inversePrimary: useMonet
          ? dynamicScheme.inversePrimary
          : VarsityCobaltColors.darkInversePrimary,
    );

    return _buildTheme(colorScheme, appearance);
  }

  static ThemeData _buildTheme(
    ColorScheme colorScheme,
    AppAppearanceExtension appearance,
  ) {
    final baseTextTheme =
        TextTheme(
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
      extensions: [appearance],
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
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
            ),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.65),
            ),
          ),
          textStyle: WidgetStatePropertyAll(
            VarsityCobaltTypography.labelLg.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
        ),
        labelStyle: VarsityCobaltTypography.labelSm.copyWith(
          color: colorScheme.onSurface,
        ),
        secondaryLabelStyle: VarsityCobaltTypography.labelSm.copyWith(
          color: colorScheme.onSecondaryContainer,
        ),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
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
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
          ),
          textStyle: VarsityCobaltTypography.labelLg.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          backgroundColor: colorScheme.surfaceContainerLowest,
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.55),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
          ),
          textStyle: VarsityCobaltTypography.labelLg.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.standard),
          ),
          textStyle: VarsityCobaltTypography.labelLg.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VarsityCobaltRadii.md),
          ),
          textStyle: VarsityCobaltTypography.labelLg.copyWith(
            fontWeight: FontWeight.w600,
          ),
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
