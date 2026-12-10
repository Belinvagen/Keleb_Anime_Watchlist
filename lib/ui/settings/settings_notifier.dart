import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/providers.dart';
import '../theme/theme_mode_notifier.dart';

/// Everything the Settings screen draws.
class SettingsState {
  const SettingsState({
    required this.themeMode,
    required this.notificationsEnabled,
    required this.wifiOnlySync,
  });

  final ThemeMode themeMode;

  /// Background check for new episodes of shows you are watching.
  final bool notificationsEnabled;

  /// Only run the background check on an unmetered (Wi-Fi) network.
  final bool wifiOnlySync;

  SettingsState copyWith({
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    bool? wifiOnlySync,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      wifiOnlySync: wifiOnlySync ?? this.wifiOnlySync,
    );
  }
}

/// State holder for the Settings screen. Values are saved through
/// `SettingsRepository`. The theme itself lives in [themeModeProvider]
/// (the whole app watches it), so this notifier reads and forwards it.
///
/// The two switches only store their values for now; part 12 uses them to
/// schedule the background episode check.
class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    final settings = ref.watch(settingsRepositoryProvider);
    return SettingsState(
      themeMode: ref.watch(themeModeProvider),
      notificationsEnabled: settings.notificationsEnabled,
      wifiOnlySync: settings.wifiOnlySync,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      ref.read(themeModeProvider.notifier).setMode(mode);

  Future<void> setNotificationsEnabled(bool value) async {
    state = state.copyWith(notificationsEnabled: value);
    await ref.read(settingsRepositoryProvider).setNotificationsEnabled(value);
  }

  Future<void> setWifiOnlySync(bool value) async {
    state = state.copyWith(wifiOnlySync: value);
    await ref.read(settingsRepositoryProvider).setWifiOnlySync(value);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);
