import 'package:anime_watchlist/data/repository/settings_repository.dart';
import 'package:anime_watchlist/di/providers.dart';
import 'package:anime_watchlist/ui/settings/settings_notifier.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_background_work.dart';
import '../../helpers/test_container.dart';

void main() {
  test('starts from the saved values', () async {
    final container = await createContainer(prefs: {
      themeModeKey: 'dark',
      notificationsEnabledKey: true,
      wifiOnlySyncKey: true,
    });

    final state = container.read(settingsProvider);

    expect(state.themeMode, ThemeMode.dark);
    expect(state.notificationsEnabled, isTrue);
    expect(state.wifiOnlySync, isTrue);
  });

  test('denied permission: stays off, nothing saved or scheduled', () async {
    final scheduler = FakeEpisodeCheckScheduler();
    final container = await createContainer(
      scheduler: scheduler,
      notifications: FakeEpisodeNotifications(permissionGranted: false),
    );

    final ok = await container
        .read(settingsProvider.notifier)
        .setNotificationsEnabled(true);

    expect(ok, isFalse);
    expect(container.read(settingsProvider).notificationsEnabled, isFalse);
    expect(
      container
          .read(sharedPreferencesProvider)
          .getBool(notificationsEnabledKey),
      isNull,
    );
    expect(scheduler.calls, isEmpty);
  });

  test('turning off never asks for permission', () async {
    final notifications = FakeEpisodeNotifications();
    final scheduler = FakeEpisodeCheckScheduler();
    final container = await createContainer(
      prefs: {notificationsEnabledKey: true},
      notifications: notifications,
      scheduler: scheduler,
    );

    await container
        .read(settingsProvider.notifier)
        .setNotificationsEnabled(false);

    expect(notifications.permissionRequests, 0);
    expect(scheduler.calls, ['apply(off)']);
  });
}
