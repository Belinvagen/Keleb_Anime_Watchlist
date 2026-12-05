import 'package:anime_watchlist/data/repository/settings_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SettingsRepository> _repository(Map<String, Object> initial) async {
  SharedPreferences.setMockInitialValues(initial);
  return SettingsRepository(await SharedPreferences.getInstance());
}

void main() {
  test('defaults: system theme, notifications off, sync on any network',
      () async {
    final settings = await _repository({});

    expect(settings.themeMode, ThemeMode.system);
    expect(settings.notificationsEnabled, isFalse);
    expect(settings.wifiOnlySync, isFalse);
  });

  test('reads saved values', () async {
    final settings = await _repository({
      themeModeKey: 'dark',
      notificationsEnabledKey: true,
      wifiOnlySyncKey: true,
    });

    expect(settings.themeMode, ThemeMode.dark);
    expect(settings.notificationsEnabled, isTrue);
    expect(settings.wifiOnlySync, isTrue);
  });

  test('setters save under the documented keys', () async {
    final settings = await _repository({});

    await settings.setThemeMode(ThemeMode.light);
    await settings.setNotificationsEnabled(true);
    await settings.setWifiOnlySync(true);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(themeModeKey), 'light');
    expect(prefs.getBool(notificationsEnabledKey), isTrue);
    expect(prefs.getBool(wifiOnlySyncKey), isTrue);
  });
}
