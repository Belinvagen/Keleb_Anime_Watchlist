import 'package:anime_watchlist/app.dart';
import 'package:anime_watchlist/data/repository/anime_repository.dart';
import 'package:anime_watchlist/data/repository/entries_repository.dart';
import 'package:anime_watchlist/di/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_anime_repository.dart';
import 'fake_entries_repository.dart';

/// Pumps the whole app with fakes instead of the network and database.
/// Returns the provider container so tests can reach the router.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  AnimeRepository? animeRepository,
  EntriesRepository? entriesRepository,
  Map<String, Object> prefs = const {},
  DateTime Function()? clock,
  bool settle = true,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sharedPrefs = await SharedPreferences.getInstance();

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      animeRepositoryProvider
          .overrideWithValue(animeRepository ?? FakeAnimeRepository()),
      if (clock != null) clockProvider.overrideWithValue(clock),
      entriesRepositoryProvider
          .overrideWithValue(entriesRepository ?? FakeEntriesRepository()),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const AnimeWatchlistApp(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return container;
}
