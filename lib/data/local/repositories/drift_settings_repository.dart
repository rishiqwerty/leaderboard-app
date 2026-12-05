import 'package:drift/drift.dart';

import '../../../domain/models/app_settings.dart';
import '../../../domain/repositories/settings_repository.dart';
import '../app_database.dart';

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  static const _themeKey = 'theme_mode';
  static const _accentKey = 'accent_preset';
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
    return AppSettings(
      themeMode: map.containsKey(_themeKey)
          ? AppThemeMode.fromValue(map[_themeKey]!)
          : AppThemeMode.light,
      accentPreset: AppAccentPreset.fromValue(map[_accentKey]),
      lastSelectedCompetitionId: map[_lastCompetitionKey],
    );
  }
}
