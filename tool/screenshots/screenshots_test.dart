import 'package:anime_watchlist/app.dart';
import 'package:anime_watchlist/data/local/app_database.dart';
import 'package:anime_watchlist/data/repository/settings_repository.dart';
import 'package:anime_watchlist/di/providers.dart';
import 'package:anime_watchlist/ui/common/anime_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/helpers/fake_background_work.dart';
import '../../test/helpers/test_database.dart';

/// Takes the README screenshots on a real phone, with live Kitsu data.
/// The list and settings live in memory, so the phone's own data is
/// untouched. Run from the project folder with the phone connected:
///
///   flutter drive --driver=tool/screenshots/driver.dart \
///     --target=tool/screenshots/screenshots_test.dart
///
/// Not part of `flutter test`: it needs the internet and a device.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final theme in ['light', 'dark']) {
    testWidgets('screenshots ($theme)', (tester) async {
      // In-memory settings, so the phone's real settings are untouched.
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({themeModeKey: theme});
      final prefs = await SharedPreferences.getInstance();
      final AppDatabase db = createTestDatabase();
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            episodeCheckSchedulerProvider
                .overrideWithValue(FakeEpisodeCheckScheduler()),
            episodeNotificationsProvider
                .overrideWithValue(FakeEpisodeNotifications()),
          ],
          child: const AnimeWatchlistApp(),
        ),
      );
      await binding.convertFlutterSurfaceToImage();

      Future<void> shot(String name) async {
        await _settle(tester);
        await binding.takeScreenshot('${name}_$theme');
      }

      // Discover: this season from Kitsu.
      await _waitFor(tester, find.byType(AnimeCard));
      await _settle(tester); // extra time for the posters to download
      await shot('discover');

      // Search.
      await tester.enterText(find.byType(TextField), 'frieren');
      await _waitFor(tester, find.textContaining('Frieren'));
      FocusManager.instance.primaryFocus?.unfocus(); // hide the keyboard
      await shot('search');

      // Detail.
      await tester.tap(find.textContaining('Frieren').first);
      await _waitFor(tester, find.widgetWithText(FilledButton, 'Add to list'));
      await shot('detail');

      // Add-to-list form.
      await tester.tap(find.widgetWithText(FilledButton, 'Add to list'));
      await _settle(tester);
      await tester.tap(find.text('Watching'));
      await tester.enterText(find.byKey(const Key('episodes-field')), '12');
      FocusManager.instance.primaryFocus?.unfocus();
      await _settle(tester);
      final rating = find.byKey(const Key('rating-field'));
      await tester.ensureVisible(rating);
      await _settle(tester);
      await tester.tap(rating);
      await _settle(tester);
      await tester.tap(find.text('9 / 10').last);
      await shot('form');
      final submit = find.widgetWithText(FilledButton, 'Add to list').last;
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await _settle(tester);

      // Back to Discover, then the other two tabs.
      await tester.pageBack();
      await _settle(tester);
      await tester.tap(_tab('My List'));
      await shot('my_list');
      await tester.tap(_tab('Settings'));
      await shot('settings');
    });
  }
}

Finder _tab(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );

/// Pumps real frames until [finder] shows up (network calls take a while).
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  expect(finder, findsWidgets);
}

/// Gives animations and poster downloads a few real seconds to finish.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}
