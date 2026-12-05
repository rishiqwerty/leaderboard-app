import 'package:drift/drift.dart';

import '../../../domain/models/app_settings.dart';
import '../../../domain/repositories/settings_repository.dart';
import '../app_database.dart';

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  static const _themeKey = 'theme_mode';
  static const _accentKey = 'accent_preset';
  static const _darkSurfaceKey = 'dark_surface_style';
  static const _glassBlurKey = 'glass_blur_level';
  static const _glassEdgeKey = 'glass_edge_style';
  static const _confettiKey = 'confetti_style';
  static const _winnerDesignKey = 'winner_design';
  static const _lastCompetitionKey = 'last_selected_competition_id';

  final AppDatabase _db;

  @override
  Stream<AppSettings> watchSettings() {
    return _db.select(_db.appSettingsTable).watch().map(_mapRows);
  }

  @override
  Future<AppSettings> loadSettings() async {
    final rows = await _db.select(_db.appSettingsTable).get();
    return _mapRows(rows);
  }

  @override
  Future<void> setThemeMode(AppThemeMode mode) async {
    await _upsert(_themeKey, mode.value);
  }

  @override
  Future<void> setAccentPreset(AppAccentPreset preset) async {
    await _upsert(_accentKey, preset.value);
  }

  @override
  Future<void> setDarkSurfaceStyle(AppDarkSurfaceStyle style) async {
    await _upsert(_darkSurfaceKey, style.value);
  }

  @override
  Future<void> setGlassBlurLevel(double level) async {
    await _upsert(_glassBlurKey, level.clamp(0.0, 1.0).toStringAsFixed(2));
  }

  @override
  Future<void> setGlassEdgeStyle(AppBarEdgeStyle style) async {
    await _upsert(_glassEdgeKey, style.value);
  }

  @override
  Future<void> setConfettiStyle(AppConfettiStyle style) async {
    await _upsert(_confettiKey, style.value);
  }

  @override
  Future<void> setWinnerDesign(AppWinnerDesign design) async {
    await _upsert(_winnerDesignKey, design.value);
  }

  @override
  Future<void> setLastSelectedCompetitionId(String? competitionId) async {
    if (competitionId == null) {
      await (_db.delete(_db.appSettingsTable)
            ..where((t) => t.key.equals(_lastCompetitionKey)))
          .go();
      return;
    }
    await _upsert(_lastCompetitionKey, competitionId);
  }

  Future<void> _upsert(String key, String value) async {
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
          AppSettingsTableCompanion(
            key: Value(key),
            value: Value(value),
            updatedAt: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
          ),
        );
  }

  AppSettings _mapRows(List<AppSettingRow> rows) {
    final map = {for (final r in rows) r.key: r.value};
    final blurParsed = double.tryParse(map[_glassBlurKey] ?? '');
    return AppSettings(
      themeMode: map.containsKey(_themeKey)
          ? AppThemeMode.fromValue(map[_themeKey]!)
          : AppThemeMode.light,
      accentPreset: AppAccentPreset.fromValue(map[_accentKey]),
      darkSurfaceStyle: AppDarkSurfaceStyle.fromValue(map[_darkSurfaceKey]),
      glassBlurLevel: (blurParsed ?? 0.75).clamp(0.0, 1.0),
      glassEdgeStyle: AppBarEdgeStyle.fromValue(map[_glassEdgeKey]),
      confettiStyle: AppConfettiStyle.fromValue(map[_confettiKey]),
      winnerDesign: AppWinnerDesign.fromValue(map[_winnerDesignKey]),
      lastSelectedCompetitionId: map[_lastCompetitionKey],
    );
  }
}
