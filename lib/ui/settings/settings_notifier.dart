import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model/watch_status.dart';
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
/// The two switches also drive the background episode check: every change
/// is passed to `EpisodeCheckScheduler`, which registers or cancels the
/// WorkManager job.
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

  /// Turning notifications on first asks for the Android 13+ permission.
  /// Returns false when the user denied it; the switch then stays off and
  /// the screen explains why.
  Future<bool> setNotificationsEnabled(bool value) async {
    if (value) {
      final granted =
          await ref.read(episodeNotificationsProvider).requestPermission();
      if (!granted) return false;
    }
    state = state.copyWith(notificationsEnabled: value);
    await ref.read(settingsRepositoryProvider).setNotificationsEnabled(value);
    await _reschedule();
    return true;
  }

  Future<void> setWifiOnlySync(bool value) async {
    state = state.copyWith(wifiOnlySync: value);
    await ref.read(settingsRepositoryProvider).setWifiOnlySync(value);
    await _reschedule();
  }

  /// "Check now": runs the background task once, as soon as the network
  /// constraint allows.
  Future<void> checkNow() => ref
      .read(episodeCheckSchedulerProvider)
      .checkNow(wifiOnly: state.wifiOnlySync);

  /// Debug only: makes the first Watching anime look one episode behind,
  /// so the next check finds a change and posts a notification.
  /// Returns its title, or null when nothing is on the Watching shelf.
  Future<String?> debugRewindEpisode() async {
    final watching = await ref
        .read(entriesRepositoryProvider)
        .getByStatus(WatchStatus.watching);
    if (watching.isEmpty) return null;

    final anime = ref.read(animeRepositoryProvider);
    final id = watching.first.animeId;
    if (!await anime.debugRewind(id)) return null;
    return (await anime.getAnime(id))?.displayTitle;
  }

  Future<void> _reschedule() =>
      ref.read(episodeCheckSchedulerProvider).apply(
            notificationsEnabled: state.notificationsEnabled,
            wifiOnly: state.wifiOnlySync,
          );
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);
