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

/// Non-sensitive local application preferences.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.light,
    this.lastSelectedCompetitionId,
  });

  final AppThemeMode themeMode;
  final String? lastSelectedCompetitionId;
}
