import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

const String themeModeKey = 'theme_mode';
const String notificationsEnabledKey = 'notifications_enabled';
const String wifiOnlySyncKey = 'wifi_only_sync';

/// Small user settings, saved as key-value pairs in `shared_preferences`.
/// The only class that knows the keys.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  /// Defaults to following the system setting.
  ThemeMode get themeMode {
    final saved = _prefs.getString(themeModeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(themeModeKey, mode.name);

  /// Background episode checks (part 12). Off until the user opts in.
  bool get notificationsEnabled =>
      _prefs.getBool(notificationsEnabledKey) ?? false;

  Future<void> setNotificationsEnabled(bool value) =>
      _prefs.setBool(notificationsEnabledKey, value);

  /// Only sync in the background on an unmetered (Wi-Fi) network.
  bool get wifiOnlySync => _prefs.getBool(wifiOnlySyncKey) ?? false;

  Future<void> setWifiOnlySync(bool value) =>
      _prefs.setBool(wifiOnlySyncKey, value);
}
