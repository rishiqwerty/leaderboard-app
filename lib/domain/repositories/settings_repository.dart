import '../models/app_settings.dart';

abstract interface class SettingsRepository {
  Stream<AppSettings> watchSettings();

  Future<AppSettings> loadSettings();

  Future<void> setThemeMode(AppThemeMode mode);

  Future<void> setAccentPreset(AppAccentPreset preset);

  Future<void> setDarkSurfaceStyle(AppDarkSurfaceStyle style);

  Future<void> setGlassBlurLevel(double level);

  Future<void> setGlassEdgeStyle(AppBarEdgeStyle style);

  Future<void> setConfettiStyle(AppConfettiStyle style);

  Future<void> setWinnerDesign(AppWinnerDesign design);

  Future<void> setLastSelectedCompetitionId(String? competitionId);
}
