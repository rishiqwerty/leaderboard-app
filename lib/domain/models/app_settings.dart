/// Supported local theme preference.
enum AppThemeMode {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemeMode(this.value);
  final String value;

  static AppThemeMode fromValue(String value) {
    return AppThemeMode.values.firstWhere(
      (e) => e.value == value,
      orElse: () => AppThemeMode.light,
    );
  }
}

/// User-selectable color accent preset in Settings.
enum AppAccentPreset {
  varsityCobalt('varsity_cobalt', 'Varsity Cobalt'),
  monet('monet', 'Dynamic (Monet)'),
  pitchEmerald('pitch_emerald', 'Pitch Emerald'),
  crimsonDerby('crimson_derby', 'Crimson Derby'),
  floodlightAmber('floodlight_amber', 'Floodlight Amber'),
  royalViolet('royal_violet', 'Royal Violet'),
  electricCyan('electric_cyan', 'Electric Cyan'),
  magentaStrike('magenta_strike', 'Magenta Strike');

  const AppAccentPreset(this.value, this.label);
  final String value;
  final String label;

  static AppAccentPreset fromValue(String? value) {
    return AppAccentPreset.values.firstWhere(
      (e) => e.value == value,
      orElse: () => AppAccentPreset.varsityCobalt,
    );
  }
}

/// Dark mode canvas background style.
enum AppDarkSurfaceStyle {
  slate('slate', 'Varsity Slate'),
  pitchBlack('pitch_black', 'Pitch Black'),
  midnightTurf('midnight_turf', 'Midnight Turf');

  const AppDarkSurfaceStyle(this.value, this.label);
  final String value;
  final String label;

  static AppDarkSurfaceStyle fromValue(String? value) {
    return AppDarkSurfaceStyle.values.firstWhere(
      (e) => e.value == value,
      orElse: () => AppDarkSurfaceStyle.slate,
    );
  }
}

/// Edge styling on floating bottom nav and top bar.
enum AppBarEdgeStyle {
  softBlur('soft_blur', 'Soft Blur'),
  lineBorder('line_border', 'Line Border');

  const AppBarEdgeStyle(this.value, this.label);
  final String value;
  final String label;

  static AppBarEdgeStyle fromValue(String? value) {
    return AppBarEdgeStyle.values.firstWhere(
      (e) => e.value == value,
      orElse: () => AppBarEdgeStyle.softBlur,
    );
  }
}

/// Celebratory confetti animation style shown upon tournament completion.
enum AppConfettiStyle {
  classicShower('classic_shower', 'Classic Shower'),
  trophyCannon('trophy_cannon', 'Trophy Cannon'),
  goldShimmer('gold_shimmer', 'Gold Shimmer'),
  none('none', 'Off');

  const AppConfettiStyle(this.value, this.label);
  final String value;
  final String label;

  static AppConfettiStyle fromValue(String? value) {
    return AppConfettiStyle.values.firstWhere(
      (e) => e.value == value,
      orElse: () => AppConfettiStyle.classicShower,
    );
  }
}

/// Overview winner announcement card visual layout.
enum AppWinnerDesign {
  trophyHero('trophy_hero', 'Trophy Hero'),
  championPodium('champion_podium', 'Champion Podium'),
  minimalTicket('minimal_ticket', 'Minimal Ticket');

  const AppWinnerDesign(this.value, this.label);
  final String value;
  final String label;

  static AppWinnerDesign fromValue(String? value) {
    return AppWinnerDesign.values.firstWhere(
      (e) => e.value == value,
      orElse: () => AppWinnerDesign.trophyHero,
    );
  }
}

/// Non-sensitive local application preferences.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.light,
    this.accentPreset = AppAccentPreset.varsityCobalt,
    this.darkSurfaceStyle = AppDarkSurfaceStyle.slate,
    this.glassBlurLevel = 0.75,
    this.glassEdgeStyle = AppBarEdgeStyle.softBlur,
    this.confettiStyle = AppConfettiStyle.classicShower,
    this.winnerDesign = AppWinnerDesign.trophyHero,
    this.lastSelectedCompetitionId,
  });

  final AppThemeMode themeMode;
  final AppAccentPreset accentPreset;
  final AppDarkSurfaceStyle darkSurfaceStyle;
  final double glassBlurLevel;
  final AppBarEdgeStyle glassEdgeStyle;
  final AppConfettiStyle confettiStyle;
  final AppWinnerDesign winnerDesign;
  final String? lastSelectedCompetitionId;
}
