import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/data/repository/settings_repository.dart';
import 'package:anime_watchlist/di/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/fake_background_work.dart';
import '../../helpers/fake_entries_repository.dart';
import '../../helpers/pump_app.dart';

Future<ProviderContainer> _openSettings(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  FakeEpisodeCheckScheduler? scheduler,
  FakeEpisodeNotifications? notifications,
  FakeAnimeRepository? animeRepository,
  FakeEntriesRepository? entriesRepository,
}) async {
  final container = await pumpApp(
    tester,
    prefs: prefs,
    scheduler: scheduler,
    notifications: notifications,
    animeRepository: animeRepository,
    entriesRepository: entriesRepository,
  );
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Settings'),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

SwitchListTile _switch(WidgetTester tester, String title) =>
    tester.widget(find.widgetWithText(SwitchListTile, title));

void main() {
  testWidgets('toggling a switch saves the value', (tester) async {
    final container = await _openSettings(tester);
    final prefs = container.read(sharedPreferencesProvider);

    expect(_switch(tester, 'Episode notifications').value, isFalse);

    await tester.tap(find.text('Episode notifications'));
    await tester.pumpAndSettle();

    expect(_switch(tester, 'Episode notifications').value, isTrue);
    expect(prefs.getBool(notificationsEnabledKey), isTrue);

    await tester.tap(find.text('Sync on Wi-Fi only'));
    await tester.pumpAndSettle();

    expect(_switch(tester, 'Sync on Wi-Fi only').value, isTrue);
    expect(prefs.getBool(wifiOnlySyncKey), isTrue);
  });

  testWidgets('Wi-Fi only is disabled while notifications are off',
      (tester) async {
    await _openSettings(tester);

    expect(_switch(tester, 'Sync on Wi-Fi only').onChanged, isNull);
  });

  testWidgets('shows saved values on start', (tester) async {
    await _openSettings(
      tester,
      prefs: {notificationsEnabledKey: true, wifiOnlySyncKey: true},
    );

    expect(_switch(tester, 'Episode notifications').value, isTrue);
    expect(_switch(tester, 'Sync on Wi-Fi only').value, isTrue);
  });

  testWidgets('choosing Dark saves it and switches the app theme',
      (tester) async {
    final container = await _openSettings(tester);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(
      container.read(sharedPreferencesProvider).getString(themeModeKey),
      'dark',
    );
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  group('background check', () {
    testWidgets('switches register, update and cancel the periodic task',
        (tester) async {
      final scheduler = FakeEpisodeCheckScheduler();
      final notifications = FakeEpisodeNotifications();
      await _openSettings(
        tester,
        scheduler: scheduler,
        notifications: notifications,
      );

      await tester.tap(find.text('Episode notifications'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sync on Wi-Fi only'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Episode notifications'));
      await tester.pumpAndSettle();

      expect(notifications.permissionRequests, 1);
      expect(scheduler.calls, [
        'apply(on, any)',
        'apply(on, wifi)',
        'apply(off)',
      ]);
    });

    testWidgets('denied permission keeps the switch off and explains why',
        (tester) async {
      final scheduler = FakeEpisodeCheckScheduler();
      final container = await _openSettings(
        tester,
        scheduler: scheduler,
        notifications: FakeEpisodeNotifications(permissionGranted: false),
      );

      await tester.tap(find.text('Episode notifications'));
      await tester.pumpAndSettle();

      expect(_switch(tester, 'Episode notifications').value, isFalse);
      expect(
        container.read(sharedPreferencesProvider).getBool(
              notificationsEnabledKey,
            ),
        isNull,
      );
      expect(find.textContaining('Notifications are blocked'), findsOneWidget);
      expect(scheduler.calls, isEmpty);
    });

    testWidgets('Check now runs a one-off task', (tester) async {
      final scheduler = FakeEpisodeCheckScheduler();
      await _openSettings(
        tester,
        prefs: {notificationsEnabledKey: true, wifiOnlySyncKey: true},
        scheduler: scheduler,
      );

      await tester.tap(find.text('Check now'));
      await tester.pumpAndSettle();

      expect(scheduler.calls, ['checkNow(wifi)']);
      expect(find.text('Checking for new episodes…'), findsOneWidget);
    });

    testWidgets('Check now is disabled while notifications are off',
        (tester) async {
      await _openSettings(tester);

      final tile = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'Check now'),
      );
      expect(tile.enabled, isFalse);
    });

    testWidgets('debug action lowers the first Watching anime',
        (tester) async {
      final animeRepository = FakeAnimeRepository(
        cached: [anime(7, title: 'Frieren')],
      );
      await _openSettings(
        tester,
        animeRepository: animeRepository,
        entriesRepository: FakeEntriesRepository(
          entries: [
            const ListEntry(animeId: 7, status: WatchStatus.watching),
          ],
        ),
      );

      final action = find.text('Debug: pretend an episode is missing');
      await tester.scrollUntilVisible(action, 100);
      await tester.tap(action);
      await tester.pumpAndSettle();

      expect(animeRepository.rewound, [7]);
      expect(find.textContaining('Lowered the episode count of Frieren'),
          findsOneWidget);
    });
  });
}
