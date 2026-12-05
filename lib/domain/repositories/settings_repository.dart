import '../models/app_settings.dart';

abstract interface class SettingsRepository {
  Stream<AppSettings> watchSettings();

  Future<AppSettings> loadSettings();

  Future<void> setThemeMode(AppThemeMode mode);

  Future<void> setAccentPreset(AppAccentPreset preset);

  Future<void> setLastSelectedCompetitionId(String? competitionId);
}
