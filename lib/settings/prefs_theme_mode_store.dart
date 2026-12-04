part of 'theme_mode_store.dart';

class PrefsThemeModeStore implements ThemeModeStore {
  PrefsThemeModeStore([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  static const _key = 'theme_mode';

  final SharedPreferencesAsync _prefs;

  @override
  Future<ThemeMode?> read() async =>
      themeModeFromName(await _prefs.getString(_key));

  @override
  Future<void> save(ThemeMode mode) => _prefs.setString(_key, mode.name);
}
