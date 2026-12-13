import 'package:anime_watchlist/app.dart';
import 'package:anime_watchlist/data/local/app_database.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/di/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/helpers/fake_background_work.dart';
import '../test/helpers/fake_jikan_api.dart';
import '../test/helpers/test_database.dart';

/// End-to-end flow through the real app: real repositories, real drift
/// queries (on an in-memory database), real router and screens. Only the
/// network (Jikan) and the two background plugins are replaced, so the
/// test is fast and works offline.
///
/// Run on a device or emulator:
///   flutter test integration_test/app_test.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  Future<void> startApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final api = FakeJikanApi()
      ..seasonNow = [
        dto(52991, title: 'Frieren', episodes: 28),
        dto(57334, title: 'Dandadan', episodes: 12),
      ];
    api.byId = {for (final a in api.seasonNow) a.malId: a};

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          jikanApiProvider.overrideWithValue(api),
          episodeCheckSchedulerProvider
              .overrideWithValue(FakeEpisodeCheckScheduler()),
          episodeNotificationsProvider
              .overrideWithValue(FakeEpisodeNotifications()),
        ],
        child: const AnimeWatchlistApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
      'Discover → Detail → add to list with the form → entry on My List',
      (tester) async {
    await startApp(tester);

    // 1. Discover: the feed came from the (fake) API through the database.
    expect(find.text('Frieren'), findsOneWidget);
    expect(find.text('Dandadan'), findsOneWidget);

    // 2. Detail. On a phone this pushes the detail page; on a wide screen
    //    it fills the right-hand pane. Both show the "Add to list" button.
    await tester.tap(find.text('Frieren'));
    await tester.pumpAndSettle();
    expect(find.text('28 episodes', findRichText: true), findsWidgets);
    await tester.tap(find.widgetWithText(FilledButton, 'Add to list'));
    await tester.pumpAndSettle();

    // 3. The form: status, episodes, rating, notes, then save.
    expect(find.byKey(const Key('episodes-field')), findsOneWidget);
    await tester.tap(find.text('Watching'));
    await tester.enterText(find.byKey(const Key('episodes-field')), '5');
    await tester.pump();

    await tester.ensureVisible(find.byKey(const Key('rating-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rating-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9 / 10').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('notes-field')),
      'Rewatching the Aura fight',
    );
    await tester.pump();

    final save = find.widgetWithText(FilledButton, 'Add to list');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Added to Watching'), findsOneWidget);
    expect(find.byKey(const Key('episodes-field')), findsNothing);

    // The detail now knows about the entry (reactive database query).
    expect(
      find.textContaining('On your list: Watching · 5 / 28 episodes'),
      findsOneWidget,
    );

    // 4. Back to the tabs (the phone layout has a detail page on top).
    if (find.byType(BackButton).evaluate().isNotEmpty) {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('My List'),
      ),
    );
    await tester.pumpAndSettle();

    // 5. My List → Watching shows the new entry.
    final row = find.widgetWithText(ListTile, 'Frieren');
    expect(row, findsOneWidget);
    expect(
      find.descendant(
        of: row,
        matching: find.text('5 / 28 episodes · rated 9/10'),
      ),
      findsOneWidget,
    );

    // And it really is in the database.
    final saved = await db.entriesDao.getByStatus(WatchStatus.watching);
    expect(saved.single.animeId, 52991);
    expect(saved.single.episodesWatched, 5);
    expect(saved.single.rating, 9);
    expect(saved.single.notes, 'Rewatching the Aura fight');
  });
}
