import 'package:flutter/material.dart';

/// Exact design tokens from `docs/design/points_table_design_system.md`.
abstract final class VarsityCobaltColors {
  // Light Palette
  static const lightPrimary = Color(0xFF0037B0);
  static const lightOnPrimary = Color(0xFFFFFFFF);
  static const lightPrimaryContainer = Color(0xFF1D4ED8);
  static const lightOnPrimaryContainer = Color(0xFFCAD3FF);
  static const lightSecondary = Color(0xFF006C4A);
  static const lightOnSecondary = Color(0xFFFFFFFF);
  static const lightSecondaryContainer = Color(0xFF82F5C1);
  static const lightOnSecondaryContainer = Color(0xFF00714E);
  static const lightTertiary = Color(0xFF7F2500);
  static const lightOnTertiary = Color(0xFFFFFFFF);
  static const lightTertiaryContainer = Color(0xFFA73400);
  static const lightOnTertiaryContainer = Color(0xFFFFC9B7);
  static const lightError = Color(0xFFBA1A1A);
  static const lightOnError = Color(0xFFFFFFFF);
  static const lightErrorContainer = Color(0xFFFFDAD6);
  static const lightOnErrorContainer = Color(0xFF93000A);
  static const lightBackground = Color(0xFFF7F9FC);
  static const lightOnBackground = Color(0xFF191C1E);
  static const lightSurface = Color(0xFFF7F9FC);
  static const lightSurfaceDim = Color(0xFFD8DADD);
  static const lightSurfaceBright = Color(0xFFF7F9FC);
  static const lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const lightSurfaceContainerLow = Color(0xFFF2F4F7);
  static const lightSurfaceContainer = Color(0xFFECEEF1);
  static const lightSurfaceContainerHigh = Color(0xFFE6E8EB);
  static const lightSurfaceContainerHighest = Color(0xFFE0E3E6);
  static const lightOnSurface = Color(0xFF191C1E);
  static const lightSurfaceVariant = Color(0xFFE0E1F4);
  static const lightOnSurfaceVariant = Color(0xFF434655);
  static const lightOutline = Color(0xFF747686);
  static const lightOutlineVariant = Color(0xFFC4C5D7);
  static const lightInverseSurface = Color(0xFF2D3133);
  static const lightInverseOnSurface = Color(0xFFEFF1F4);
  static const lightInversePrimary = Color(0xFFB7C4FF);

  // Dark Palette (high-contrast pitch-side legibility)
  static const darkPrimary = Color(0xFFB7C4FF);
  static const darkOnPrimary = Color(0xFF002682);
  static const darkPrimaryContainer = Color(0xFF2859E8);
  static const darkOnPrimaryContainer = Color(0xFFE4EAFF);
  static const darkSecondary = Color(0xFF72E8B5);
  static const darkOnSecondary = Color(0xFF003825);
  static const darkSecondaryContainer = Color(0xFF1E8F64);
  static const darkOnSecondaryContainer = Color(0xFFE8FFF4);
  static const darkTertiary = Color(0xFFFFC1AB);
  static const darkOnTertiary = Color(0xFF5C1900);
  static const darkTertiaryContainer = Color(0xFFB43B00);
  static const darkOnTertiaryContainer = Color(0xFFFFE5DC);
  static const darkError = Color(0xFFFFB4AB);
  static const darkOnError = Color(0xFF690005);
  static const darkErrorContainer = Color(0xFF93000A);
  static const darkOnErrorContainer = Color(0xFFFFDAD6);
  static const darkBackground = Color(0xFF0E1215);
  static const darkOnBackground = Color(0xFFF4F6FA);
  static const darkSurface = Color(0xFF0E1215);
  static const darkSurfaceDim = Color(0xFF0B0E11);
  static const darkSurfaceBright = Color(0xFF363A3C);
  static const darkSurfaceContainerLowest = Color(0xFF151A1F);
  static const darkSurfaceContainerLow = Color(0xFF1B2026);
  static const darkSurfaceContainer = Color(0xFF222830);
  static const darkSurfaceContainerHigh = Color(0xFF2A3038);
  static const darkSurfaceContainerHighest = Color(0xFF343B45);
  static const darkOnSurface = Color(0xFFF4F6FA);
  static const darkSurfaceVariant = Color(0xFF434859);
  static const darkOnSurfaceVariant = Color(0xFFD5DAE8);
  static const darkOutline = Color(0xFFA0A5B8);
  static const darkOutlineVariant = Color(0xFF495062);
  static const darkInverseSurface = Color(0xFFF4F6FA);
  static const darkInverseOnSurface = Color(0xFF1E2226);
  static const darkInversePrimary = Color(0xFF2151DA);
}

abstract final class VarsityCobaltSpacing {
  static const double gutterXs = 4;
  static const double gutterSm = 8;
  static const double gutterMd = 12;
  static const double gutterLg = 16;
  static const double gutterXl = 24;
  static const double section = 24;
  static const double pageMargin = 16;
}

abstract final class VarsityCobaltRadii {
  static const double sm = 4;
  static const double standard = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double full = 9999;
}

abstract final class VarsityCobaltMotion {
  static const Duration stateChange = Duration(milliseconds: 100);
  static const Duration surfaceEnter = Duration(milliseconds: 180);
  static const Duration surfaceExit = Duration(milliseconds: 120);
}

abstract final class VarsityCobaltTypography {
  static const String displayFont = 'Plus Jakarta Sans';
  static const String bodyFont = 'Inter';
  static const String monoFont = 'JetBrains Mono';

  static const TextStyle displayLgMobile = TextStyle(
    fontFamily: displayFont,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 36 / 30,
    letterSpacing: -0.5,
  );

  static const TextStyle headlineLg = TextStyle(
    fontFamily: displayFont,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 34 / 28,
    letterSpacing: -0.4,
  );

  static const TextStyle headlineMd = TextStyle(
    fontFamily: displayFont,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 26 / 20,
    letterSpacing: -0.2,
  );

  static const TextStyle titleMd = TextStyle(
    fontFamily: displayFont,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 22 / 16,
    letterSpacing: -0.1,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    letterSpacing: 0,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    letterSpacing: 0.1,
  );

  static const TextStyle labelLg = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 18 / 14,
    letterSpacing: 0,
  );

  static const TextStyle labelSm = TextStyle(
    fontFamily: bodyFont,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 14 / 11,
    letterSpacing: 0.4,
  );

  static const TextStyle scoreLgMobile = TextStyle(
    fontFamily: monoFont,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 34 / 30,
    letterSpacing: -0.5,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle monoMd = TextStyle(
    fontFamily: monoFont,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 18 / 14,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle monoSm = TextStyle(
    fontFamily: monoFont,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
