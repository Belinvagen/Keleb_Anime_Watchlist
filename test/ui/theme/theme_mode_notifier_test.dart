import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:anime_watchlist/data/repository/settings_repository.dart';
import 'package:anime_watchlist/di/providers.dart';
import 'package:anime_watchlist/ui/theme/theme_mode_notifier.dart';

Future<ProviderContainer> _container(Map<String, Object> initial) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('defaults to the system theme when nothing is saved', () async {
    final container = await _container({});

    expect(container.read(themeModeProvider), ThemeMode.system);
  });

  test('restores a saved theme mode', () async {
    final container = await _container({themeModeKey: 'dark'});

    expect(container.read(themeModeProvider), ThemeMode.dark);
  });

  test('setMode updates the state and saves the choice', () async {
    final container = await _container({});

    await container.read(themeModeProvider.notifier).setMode(ThemeMode.light);

    expect(container.read(themeModeProvider), ThemeMode.light);
    expect(
      container.read(sharedPreferencesProvider).getString(themeModeKey),
      'light',
    );
  });
}
