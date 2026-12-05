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
  pitchEmerald('pitch_emerald', 'Pitch Emerald'),
  crimsonDerby('crimson_derby', 'Crimson Derby'),
  floodlightAmber('floodlight_amber', 'Floodlight Amber');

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

/// Non-sensitive local application preferences.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.light,
    this.accentPreset = AppAccentPreset.varsityCobalt,
    this.lastSelectedCompetitionId,
  });

  final AppThemeMode themeMode;
  final AppAccentPreset accentPreset;
  final String? lastSelectedCompetitionId;
}
