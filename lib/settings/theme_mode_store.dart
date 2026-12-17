import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'prefs_theme_mode_store.dart';

/// Remembers the light/dark choice on this phone.
///
/// It's a device setting, not tied to the signed-in collector, so it stays
/// when they sign out. It isn't sensitive, so plain preferences are fine
/// (unlike the session tokens, which use secure storage).
abstract interface class ThemeModeStore {
  /// The saved choice, or null if none has been made.
  Future<ThemeMode?> read();
  Future<void> save(ThemeMode mode);
}

/// Stored as the enum's name (`system`, `light`, `dark`). Anything else,
/// such as a value from a future version, is ignored.
ThemeMode? themeModeFromName(String? name) {
  for (final mode in ThemeMode.values) {
    if (mode.name == name) {
      return mode;
    }
  }
  return null;
}
